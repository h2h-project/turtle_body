import * as THREE from "three";
import { OrbitControls } from "./vendor/OrbitControls.js";
const $ = (id) => document.getElementById(id);
const state = {
  config: null,
  geometry: null,
  result: null,
  revision: 0,
  busy: false,
  incomplete: new Set(),
  thumbs: {},
};
const number = (v) => (v === "" ? null : Number(v));
// Form sections. Bottles and flatpack slats get their own panels.
const GROUPS = {
  bottles: "group-bottles",
  slats: "group-slats",
  head: "group-head",
};
const SLATS = [
  "frame",
  "front_fin",
  "front_support",
  "rear_fin",
  "rear_support",
  "ballast_frame",
];
const UNIFORM = ["front_fin", "rear_fin", "front_support"];
const VESSELS = /^(bottle_|control_housing$)/;
const shortLabel = (v) => v.replace(/ bottle and closure/g, " bottle");
const groupLabel = (id) =>
  shortLabel(state.geometry?.components?.find((m) => m.id === id)?.label ?? id);
const text = (tag, value) => {
  const e = document.createElement(tag);
  e.textContent = value;
  return e;
};
async function api(path, method = "GET", body) {
  const r = await fetch("/api/" + path, {
    method,
    headers: body ? { "Content-Type": "application/json" } : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  const d = await r.json();
  if (!r.ok)
    throw new Error(
      typeof d.detail === "string" ? d.detail : JSON.stringify(d.detail),
    );
  return d;
}
// mode "working": fuchsia spinner (an export, solve or run is going);
// mode "done": a check mark (it finished successfully).
function status(message, error = false, mode = "") {
  const el = $("status");
  const msg = text("span", message);
  if (mode === "working" || mode === "done") {
    const icon = document.createElement("span");
    icon.className = mode === "working" ? "spinner" : "donemark";
    icon.setAttribute("aria-hidden", "true");
    if (mode === "done")
      icon.innerHTML =
        '<svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="8"/><path d="M4.4 8.3l2.3 2.3 4.9-5"/></svg>';
    el.replaceChildren(icon, msg);
  } else el.replaceChildren(msg);
  el.classList.toggle("error", error);
  el.classList.toggle("working", mode === "working" && !error);
}
// hopeturtles.org ASCII turtle (public/turtles-ascii-logo*.txt on the site).
// Hover/focus animation copied from the site's views/partials/nav.ejs: cycle
// the two alternate frames every 400 ms, back to the base frame on leave.
const LOGO_BASE =
  "  _______    ___\n/         \\ |  0|\n|         |/ __\\|\n|___________/\n |__| |__|";
const LOGO_FRAMES = [
  "  _______   ___\n/         \\|  0|\n|         || __-\n|__________/\n  |__| |__|",
  "  _______    ___\n/         \\ |  0|\n|         |/ ___-\n|___________/\n |__| |__|",
];
{
  const logo = $("logo"),
    link = logo.closest("a");
  let frame = 0,
    timer = null;
  logo.textContent = LOGO_BASE;
  const start = () => {
    if (timer !== null) return;
    frame = 0;
    logo.textContent = LOGO_FRAMES[frame];
    timer = window.setInterval(() => {
      frame = (frame + 1) % LOGO_FRAMES.length;
      logo.textContent = LOGO_FRAMES[frame];
    }, 400);
  };
  const stop = () => {
    if (timer === null) return;
    window.clearInterval(timer);
    timer = null;
    logo.textContent = LOGO_BASE;
  };
  link.addEventListener("mouseenter", start);
  link.addEventListener("mouseleave", stop);
  link.addEventListener("focus", start, true);
  link.addEventListener("blur", stop, true);
  // The turtle spans from the top of the brand text to the title's baseline,
  // so its feet stand on the same line as "Turtle Sim". A zero-height
  // inline-block marker in the h1 gives the baseline position.
  const h1 = $("brand_text").querySelector("h1");
  const mark = document.createElement("span");
  mark.style.cssText = "display:inline-block;width:0;height:0";
  mark.setAttribute("aria-hidden", "true");
  h1.append(mark);
  const fit = () => {
    const top = $("brand_text").getBoundingClientRect().top;
    const h = mark.getBoundingClientRect().top - top;
    if (h > 0) logo.style.fontSize = `${(h / (5 * 1.1)).toFixed(2)}px`;
  };
  new ResizeObserver(fit).observe($("brand_text"));
  fit();
}
function field(parent, title, value, change, type = "text") {
  const l = text("label", title),
    i = document.createElement("input");
  i.type = type;
  i.value = value ?? "";
  if (type === "number") i.step = "any";
  i.onchange = () => {
    change(type === "number" ? number(i.value) : i.value);
    changed();
  };
  l.append(i);
  parent.append(l);
  return i;
}
function select(parent, title, value, options, change) {
  const l = text("label", title),
    s = document.createElement("select");
  for (const [v, label] of options) {
    const o = text("option", label);
    o.value = v;
    s.append(o);
  }
  s.value = value;
  s.onchange = () => {
    change(s.value);
    changed();
  };
  l.append(s);
  parent.append(l);
  return s;
}
function check(parent, title, value, change) {
  const l = text("label", ""),
    i = document.createElement("input");
  l.className = "check";
  i.type = "checkbox";
  i.checked = value;
  i.onchange = () => {
    change(i.checked);
    changed();
  };
  l.append(i, document.createTextNode(title));
  parent.append(l);
  return i;
}
// Three-number row. A row only counts once all three boxes hold a number, so a
// half-filled row is marked as an error instead of looking complete.
function vector(parent, title, value, change, onState) {
  const l = text("label", title),
    row = document.createElement("div"),
    warn = text("span", "");
  row.className = "vector";
  warn.className = "rowerror";
  warn.setAttribute("role", "alert");
  const v = value ? [...value] : [null, null, null],
    inputs = [];
  const mark = () => {
    const filled = v.filter((x) => x !== null).length,
      partial = filled > 0 && filled < 3;
    inputs.forEach((i, j) =>
      i.classList.toggle("invalid", partial && v[j] === null),
    );
    warn.textContent = partial
      ? "Incomplete: fill in " +
        ["X", "Y", "Z"].filter((_, j) => v[j] === null).join(" and ") +
        ". Type 0 where the value is zero. Nothing in this row is used until all three are filled."
      : "";
    onState?.(partial ? "partial" : filled ? "complete" : "empty");
  };
  for (let j = 0; j < 3; j++) {
    const i = document.createElement("input");
    i.type = "number";
    i.step = "any";
    i.placeholder = ["X", "Y", "Z"][j];
    i.setAttribute("aria-label", title + " " + ["X", "Y", "Z"][j]);
    i.value = v[j] ?? "";
    i.onchange = () => {
      v[j] = number(i.value);
      change(v.every((x) => x !== null) ? [...v] : null);
      mark();
      changed();
    };
    inputs.push(i);
    row.append(i);
  }
  l.append(row, warn);
  parent.append(l);
  mark();
}
// Unsaved edits make the header Save button flash until they are saved.
function setDirty(dirty) {
  const b = $("save");
  b.classList.toggle("unsaved", dirty);
  b.title = dirty ? "You have unsaved changes" : "";
  state.dirty = dirty;
  gearAttention();
}
// ---- Tabs: Buoyancy Workbench and Journey Sim, each a full-width page.
// The gear in the control header row opens the active tab's drawer.
const TABS = {
  buoyancy: {
    panel: "tab-buoyancy",
    button: "tab-buoyancy-btn",
    drawer: "drawer",
    close: "drawerclose",
    title: "Components and measurements",
  },
  journey: {
    panel: "tab-journey",
    button: "tab-journey-btn",
    drawer: "journeydrawer",
    close: "journeyclose",
    title: "Journey timing",
  },
};
const ui = { tab: "buoyancy" };
// The gear shows a dot when something inside the closed components drawer
// needs you: unsaved edits, or measurements still missing. Only on the
// Buoyancy tab, where that drawer lives.
function gearAttention() {
  const g = $("drawertoggle");
  const reasons =
    ui.tab === "buoyancy"
      ? [
          state.dirty && "unsaved changes",
          state.notReady && "measurements missing",
        ].filter(Boolean)
      : [];
  g.classList.toggle("attention", reasons.length > 0);
  g.title =
    TABS[ui.tab].title + (reasons.length ? ` (${reasons.join(", ")})` : "");
  g.querySelector(".sr-only").textContent = TABS[ui.tab].title;
}
const activeDrawer = () => $(TABS[ui.tab].drawer);
function placeDrawers() {
  const top = `${Math.max(0, $("control-header_row").getBoundingClientRect().bottom)}px`;
  for (const t of Object.values(TABS))
    $(t.drawer).style.setProperty("--drawer-top", top);
}
function setDrawerOpen(open) {
  placeDrawers();
  for (const t of Object.values(TABS))
    $(t.drawer).classList.toggle("open", open && t === TABS[ui.tab]);
  const gear = $("drawertoggle");
  gear.setAttribute("aria-expanded", String(open));
  if (open) activeDrawer().focus({ preventScroll: true });
}
function setTab(name, { focus = false, remember = true } = {}) {
  if (!TABS[name]) name = "buoyancy";
  setDrawerOpen(false);
  ui.tab = name;
  for (const [key, t] of Object.entries(TABS)) {
    const on = key === name;
    $(t.panel).hidden = !on;
    const b = $(t.button);
    b.setAttribute("aria-selected", String(on));
    b.tabIndex = on ? 0 : -1;
    if (on && focus) b.focus();
  }
  $("drawertoggle").setAttribute("aria-controls", TABS[name].drawer);
  if (remember) {
    try {
      localStorage.setItem("turtle_sim_tab", name);
    } catch {
      /* private mode: the tab is just not remembered */
    }
    history.replaceState(null, "", name === "journey" ? "#journey" : "#");
  }
  gearAttention();
  updateActions();
}
{
  const gear = $("drawertoggle");
  for (const t of Object.values(TABS)) {
    $(t.drawer).tabIndex = -1;
    $(t.close).onclick = () => {
      setDrawerOpen(false);
      gear.focus();
    };
  }
  gear.onclick = () => setDrawerOpen(!activeDrawer().classList.contains("open"));
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && activeDrawer().classList.contains("open")) {
      setDrawerOpen(false);
      gear.focus();
    }
  });
  addEventListener("scroll", placeDrawers, { passive: true });
  addEventListener("resize", placeDrawers);
  // Tablist: click, or arrow keys / Home / End between the tabs.
  const names = Object.keys(TABS);
  for (const [key, t] of Object.entries(TABS)) {
    $(t.button).onclick = () => setTab(key);
    $(t.button).addEventListener("keydown", (e) => {
      const i = names.indexOf(key);
      const to =
        e.key === "ArrowRight"
          ? names[(i + 1) % names.length]
          : e.key === "ArrowLeft"
            ? names[(i - 1 + names.length) % names.length]
            : e.key === "Home"
              ? names[0]
              : e.key === "End"
                ? names[names.length - 1]
                : null;
      if (to) {
        e.preventDefault();
        setTab(to, { focus: true });
      }
    });
  }
  $("gotobuoyancy").onclick = () => setTab("buoyancy");
  $("gotojourney").onclick = () => setTab("journey");
}
function changed() {
  setDirty(true);
  state.revision++;
  clearResult();
  void readiness();
}
let validationSeq = 0;
async function readiness() {
  const seq = ++validationSeq;
  try {
    const { missing } = await api("validate", "POST", state.config);
    if (seq !== validationSeq) return;
    const all = [
      ...[...state.incomplete].map(
        (id) =>
          groupLabel(id) +
          ": centre row is incomplete (fill X, Y and Z; type 0 for zero)",
      ),
      ...missing.map(shortLabel),
    ];
    $("missing").replaceChildren(
      ...(all.length ? all : ["Ready to calculate."]).map((v) => text("li", v)),
    );
    state.notReady = all.length > 0;
    gearAttention();
  } catch (e) {
    state.notReady = true;
    $("missing").replaceChildren(text("li", e.message));
  }
  updateActions();
}
// The header shows one next step at a time:
//   no current CAD model           -> Generate Model
//   model ready, no flotation yet  -> Calculate Flotation (needs measurements)
//   flotation found an equilibrium -> Run Scenario
// A scenario sails from the calculated float pose, so it is gated on a
// successful calculation. Any measurement change clears the result
// (clearResult) and the header falls back to Calculate Flotation.
const floated = () => state.result?.status === "equilibrium";
function updateActions() {
  // Buoyancy: Generate Model -> Calculate Flotation -> Open Journey Sim.
  // Journey: Run Scenario once floated, else a way back to the Buoyancy tab.
  const step =
    ui.tab === "journey"
      ? floated()
        ? "sailrun"
        : "gotobuoyancy"
      : !state.geometry?.ready
        ? "export"
        : floated()
          ? "gotojourney"
          : "solve";
  for (const id of ["export", "solve", "gotojourney", "sailrun", "gotobuoyancy"])
    $(id).hidden = id !== step;
  $("gotobuoyancy").textContent = !state.geometry?.ready
    ? "Generate the model first"
    : "Calculate flotation first";
  $("comparerun").disabled = !floated();
  if (!floated()) {
    delete $("comparenote").dataset.shown;
    $("comparenote").textContent = "Calculate flotation first.";
  } else if ($("comparenote").dataset.shown !== "1")
    $("comparenote").textContent = "Ready to compare.";
  $("export").disabled = state.busy || state.geometry === null;
  // notReady is undefined until the first readiness check has run: keep the
  // button off until then (clicking during page start-up hit uninitialised code).
  $("solve").disabled = state.busy || state.notReady !== false;
  $("sailrun").disabled = state.busy;
  $("rightrun").disabled = state.busy || !floated();
  $("rightinghint").classList.toggle("ready", floated());
  const ds = $("destsummary");
  if (ds.classList.contains("idle") && !ds.classList.contains("hasrun"))
    ds.textContent = idleSummary();
}
const idleSummary = () =>
  !state.geometry?.ready
    ? "Generate the model and calculate flotation on the Buoyancy Workbench tab, then set the pins and dials here and run."
    : floated()
      ? "Set the launch and destination pins and the dials, then press Run Scenario."
      : "Calculate flotation on the Buoyancy Workbench tab first, then set the pins and dials here and run.";
// Open on the tab named in the URL (#journey), else the last one used.
{
  let saved = null;
  try {
    saved = localStorage.getItem("turtle_sim_tab");
  } catch {
    /* no storage */
  }
  setTab(location.hash === "#journey" ? "journey" : (saved ?? "buoyancy"), {
    remember: false,
  });
}
// Compare Real World Flotation: a placeholder until roadmap stage 2.5. The
// readings stay in the page; nothing is saved or sent.
$("comparerun").onclick = () => {
  const ids = ["cmp_bow", "cmp_stern", "cmp_port", "cmp_starboard"];
  const filled = ids.filter((id) => $(id).value !== "").length;
  $("comparenote").dataset.shown = "1";
  $("comparenote").textContent =
    `Comparison is not built yet: see roadmap stage 2.5 (docs/sim_roadmap.md). ${filled} of 4 readings entered.`;
};
// After a failed job, check whether the CAD model went stale on disk, so the
// header can offer Generate Model again.
async function recheckModel() {
  try {
    const g = await api("geometry");
    if (state.geometry && !g.ready) state.geometry.ready = false;
  } catch {
    /* keep the current state; the error is already in the status bar */
  }
}
function clearResult() {
  state.result = null;
  dropRighting();
  updateActions();
  for (const m of meshGroup.children) {
    const c = state.config?.components.find((c) => c.id === m.userData.id);
    if (c) {
      m.visible = c.installed;
      m.position.fromArray(c.offset_m);
    }
  }
  updatePayloadView();
  bodyGroup.position.z = 0;
  bodyGroup.rotation.set(0, 0, 0);
  water.visible = false;
  waterline.visible = false;
  cg.visible = false;
  cb.visible = false;
  $("legend").hidden = true;
  for (const id of ["front", "rear", "roll", "pitch"]) $(id).textContent = "—";
  for (const id of ["front", "rear", "roll", "pitch"])
    setWaterGauge($(id).parentElement, null);
  $("results").textContent =
    "Measurements changed or no calculation yet. Calculate to show the current equilibrium.";
  dropSailRun();
  $("graphs").replaceChildren();
  $("eqchoice").replaceChildren();
  $("comparisons").replaceChildren();
}
function renderForm() {
  const c = state.config;
  $("name").value = c.name;
  $("density").value = c.density_kg_m3 ?? "";
  $("density_source").value = c.density_kg_m3 === null ? "" : c.density_source;
  $("assembled").value = c.assembled_mass_kg ?? "";
  $("bottle_d").value = c.bottle_dimensions_mm.diameter ?? "";
  $("bottle_h").value = c.bottle_dimensions_mm.length ?? "";
  $("verified").checked = c.dimensions_checked;
  $("notes").value = c.notes;
  for (const g of Object.values(GROUPS)) $(g).replaceChildren();
  state.incomplete.clear();
  for (const p of c.components) {
    const meta = state.geometry?.components?.find((m) => m.id === p.id);
    const uniform = UNIFORM.includes(p.id) || meta?.kind === "uniform",
      vessel = ["bottle", "housing"].includes(meta?.kind) || VESSELS.test(p.id);
    // The centre-of-mass source is no longer a form choice: plain boards use
    // their CAD centre unless a measured centre is entered; every other
    // group needs a measured centre.
    if (!uniform) p.com_source = "measured";
    else if (p.com_source === "cad_uniform") p.com_m = null;
    else if (!p.com_m) p.com_source = "cad_uniform";
    const d = document.createElement("details"),
      s = document.createElement("summary");
    const title = text("span", groupLabel(p.id));
    title.className = "title";
    s.append(title);
    const flag = text("span", "centre incomplete");
    flag.className = "flag";
    s.append(flag);
    if (state.thumbs[p.id]) {
      const img = document.createElement("img");
      img.className = "thumb";
      const { wide, square } = state.thumbs[p.id];
      img.src = wide;
      img.alt = groupLabel(p.id) + " highlighted on the turtle";
      s.append(img);
      // Square picture while open, short strip while closed.
      d.addEventListener("toggle", () => (img.src = d.open ? square : wide));
    }
    d.append(s);
    const b = document.createElement("div");
    d.append(b);
    const mass = text("span", "");
    mass.className = "mass";
    const foot = document.createElement("div");
    foot.className = "groupfoot";
    foot.append(mass);
    const badge = () => {
      flag.hidden = !state.incomplete.has(p.id);
      mass.textContent = !p.installed
        ? "Absent from this build"
        : p.mass_kg === null
          ? "Mass needed"
          : "Mass " + p.mass_kg + " kg";
      mass.classList.toggle("muted", !p.installed || p.mass_kg === null);
    };
    check(b, "Installed in this build", p.installed, (v) => {
      p.installed = v;
      badge();
    });
    const grid = document.createElement("div");
    grid.className = "grid2";
    b.append(grid);
    field(
      grid,
      "Measured mass · kg",
      p.mass_kg,
      (v) => {
        p.mass_kg = v;
        badge();
      },
      "number",
    );
    const treatments = [
      ["unknown", "Choose treatment"],
      ...(vessel
        ? [["sealed", "Sealed and watertight"]]
        : [["solid", "Exposed solid"]]),
      ["contained", "Inside another sealed part"],
    ];
    const legacy = {
      solid: "Exposed solid",
      sealed: "Sealed and watertight",
      flooded: "Flooded hollow vessel",
    };
    if (!treatments.some(([v]) => v === p.displacement))
      treatments.push([
        p.displacement,
        legacy[p.displacement] ?? p.displacement,
      ]);
    select(
      grid,
      "Displacement",
      p.displacement,
      treatments,
      (v) => (p.displacement = v),
    );
    vector(
      b,
      uniform
        ? "Balance point · m (optional: leave all three blank to use the board's CAD centre)"
        : "Measured balance point · m",
      p.com_m,
      (v) => {
        p.com_m = v;
        if (uniform) p.com_source = v ? "measured" : "cad_uniform";
      },
      (rowState) => {
        if (rowState === "partial") state.incomplete.add(p.id);
        else state.incomplete.delete(p.id);
        badge();
      },
    );
    const frame = text(
      "p",
      "X forward · Y port · Z up, in metres from the bottle-axis centre." +
        (meta
          ? " CAD centre of this shape: " +
            meta.centroid_m.map((n) => n.toFixed(3)).join(", ") +
            "."
          : ""),
    );
    frame.className = "hint";
    b.append(frame);
    field(b, "Notes", p.notes, (v) => (p.notes = v));
    check(
      b,
      vessel
        ? "I confirm the real part matches the CAD shape and is sealed as chosen."
        : "I confirm the real part matches the CAD shape.",
      p.geometry_confirmed,
      (v) => (p.geometry_confirmed = v),
    );
    // Settings this form no longer edits can still arrive in a loaded file.
    // They keep affecting the result, so show them and offer to clear them.
    const hidden = [
      p.offset_m.some((n) => n !== 0) &&
        "moved from CAD by " + p.offset_m.join(", ") + " m",
      p.displacement_mesh && "replacement shape " + p.displacement_mesh,
      p.uniform_shell_mm !== null &&
        "shell thickness " + p.uniform_shell_mm + " mm",
    ].filter(Boolean);
    if (hidden.length) {
      const note = text(
        "p",
        "Loaded file settings still in effect: " + hidden.join("; ") + ". ",
      );
      note.className = "rowerror";
      const clear = text("button", "Remove these settings");
      clear.onclick = () => {
        p.offset_m = [0, 0, 0];
        p.displacement_mesh = null;
        p.uniform_shell_mm = null;
        renderForm();
        changed();
      };
      note.append(clear);
      b.append(note);
    }
    b.append(foot);
    badge();
    $(
      GROUPS[
        p.id.startsWith("bottle_")
          ? "bottles"
          : SLATS.includes(p.id)
            ? "slats"
            : "head"
      ],
    ).append(d);
  }
  renderSandBallast();
  renderPayloads();
  renderTrials();
  void readiness();
}
// Printed sand ballast container under the bottom bottle (section 05).
// Mass model lives in turtle_sim/config.py (sand_ballast_loads); this readout
// repeats its arithmetic only to label the slider.
const SAND_DEFAULTS = {
  state: "none",
  fill_percent: 100,
  full_sand_mass_kg: 0.75,
  cement_density_kg_m3: 2300,
  box_mass_kg: null,
  floods: false,
};
const PLA_DENSITY_KG_M3 = 1240;
function sandBoxEstimateKg() {
  const g = state.geometry?.sand_ballast;
  return g
    ? (g.envelope_volume_m3 - g.fill_volume_m3) * PLA_DENSITY_KG_M3
    : null;
}
function renderSandBallast() {
  const sb = (state.config.sand_ballast = {
    ...SAND_DEFAULTS,
    ...(state.config.sand_ballast ?? {}),
  });
  const b = $("sandballast");
  b.replaceChildren();
  const head = text("h3", "Sand ballast container");
  head.className = "subhead";
  b.append(head);
  select(
    b,
    "Container",
    sb.state,
    [
      ["none", "Not attached"],
      ["empty", "Attached, empty"],
      ["sand", "Attached, filled with sand"],
      ["cement", "Attached, filled with cement"],
    ],
    (v) => {
      sb.state = v;
      renderSandBallast();
      updatePayloadView();
    },
  );
  if (sb.state === "none") {
    const h = text(
      "p",
      "The printed U-shaped box that slides under the bottom bottle, either side of the ballast fin.",
    );
    h.className = "hint";
    b.append(h);
    return;
  }
  const readout = text("span", "");
  readout.className = "readout";
  const filled = sb.state === "sand" || sb.state === "cement";
  const fillVol = state.geometry?.sand_ballast?.fill_volume_m3 ?? null;
  // Full load: sand is a fixed kg; cement is the CAD fill volume x density.
  const fullKg = () =>
    sb.state === "cement"
      ? fillVol === null
        ? null
        : fillVol * sb.cement_density_kg_m3
      : sb.full_sand_mass_kg;
  const show = () => {
    const full = fullKg();
    const fill = filled && full !== null ? (sb.fill_percent / 100) * full : 0;
    const box = sb.box_mass_kg ?? sandBoxEstimateKg();
    readout.textContent =
      (filled
        ? `${Math.round(sb.fill_percent)}% · ${fill.toFixed(3)} kg ${sb.state}`
        : "Empty") +
      (box === null
        ? ""
        : ` · box ${box.toFixed(3)} kg${sb.box_mass_kg === null ? " (estimated)" : ""}` +
          ` · ${(fill + box).toFixed(3)} kg total`);
  };
  if (sb.state === "cement") {
    field(
      b,
      "Cement density · kg/m³ (2300 typical concrete; weigh a test cast)",
      sb.cement_density_kg_m3,
      (v) => {
        sb.cement_density_kg_m3 = v ?? 2300;
        renderSandBallast();
      },
      "number",
    );
  }
  if (filled) {
    const full = fullKg();
    const l = text(
      "label",
      sb.state === "cement"
        ? "How full · cast cement, 100% = " +
            (full === null
              ? "box volume × density"
              : `${(fillVol * 1e6).toFixed(0)} cm³ = ${full.toFixed(3)} kg`)
        : "How full · saturated sand, 100% = " + sb.full_sand_mass_kg + " kg",
    );
    l.className = "sandfill";
    const r = document.createElement("input");
    r.type = "range";
    r.min = "0";
    r.max = "100";
    r.step = "1";
    r.value = sb.fill_percent;
    r.setAttribute("aria-label", "Ballast box fill percentage");
    r.oninput = () => {
      sb.fill_percent = Number(r.value);
      show();
    };
    r.onchange = () => {
      sb.fill_percent = Number(r.value);
      changed();
    };
    l.append(r, readout);
    b.append(l);
  } else b.append(readout);
  field(
    b,
    "Measured empty box mass · kg (tray + lid; blank = CAD estimate)",
    sb.box_mass_kg,
    (v) => {
      sb.box_mass_kg = v;
      show();
    },
    "number",
  );
  check(
    b,
    sb.state === "cement"
      ? "The lid leaks: water fills the box above the cement."
      : "The lid leaks: water fills the box around the sand.",
    sb.floods,
    (v) => (sb.floods = v),
  );
  const h = text(
    "p",
    (sb.state === "cement"
      ? "Cement is cast level from the floor up and cures solid. Sealed, the whole box displaces water and any space above the cement holds air. "
      : "Sand settles to the floor as a level layer. Sealed, the whole box displaces water and the space above the sand holds air. ") +
      (state.geometry?.sand_ballast
        ? ""
        : "Generate the model again to add the box shape."),
  );
  h.className = "hint";
  b.append(h);
  show();
}
function renderPayloads() {
  $("payloads").replaceChildren();
  state.config.payloads.forEach((p, index) => {
    const b = document.createElement("div");
    b.className = "payload";
    field(b, "Unique load ID", p.id, (v) => (p.id = v));
    field(b, "Measured mass · kg", p.mass_kg, (v) => (p.mass_kg = v), "number");
    vector(b, "Centre · m", p.com_m, (v) => (p.com_m = v));
    select(
      b,
      "Displacement",
      p.displacement,
      [
        ["contained", "Contained within an existing envelope"],
        ["box", "Exposed measured box"],
      ],
      (v) => (p.displacement = v),
    );
    vector(
      b,
      "Box dimensions · m (if exposed)",
      p.size_m,
      (v) => (p.size_m = v),
    );
    field(b, "Enclosure / measurement notes", p.notes, (v) => (p.notes = v));
    const remove = text("button", "Remove load");
    remove.onclick = () => {
      state.config.payloads.splice(index, 1);
      renderPayloads();
      changed();
    };
    b.append(remove);
    $("payloads").append(b);
  });
}
function renderTrials() {
  $("trials").replaceChildren();
  state.config.observations.forEach((o, index) => {
    const b = document.createElement("div");
    b.className = "trial";
    field(b, "Trial ID", o.id, (v) => (o.id = v));
    field(
      b,
      "Exact configuration name",
      o.configuration,
      (v) => (o.configuration = v),
    );
    field(b, "Date / time", o.timestamp, (v) => (o.timestamp = v));
    select(
      b,
      "Trial purpose",
      o.purpose,
      [
        ["calibration", "Calibration"],
        ["validation", "Independent validation"],
      ],
      (v) => (o.purpose = v),
    );
    field(
      b,
      "Water density · kg/m³",
      o.water_density_kg_m3,
      (v) => (o.water_density_kg_m3 = v),
      "number",
    );
    const grid = document.createElement("div");
    grid.className = "grid2";
    b.append(grid);
    for (const fin of ["front", "rear"])
      for (const face of ["port", "starboard"]) {
        const key = fin + "_" + face;
        field(
          grid,
          fin + " / " + face + " · signed mm",
          o.readings_mm[key],
          (v) => (o.readings_mm[key] = v),
          "number",
        );
      }
    field(
      grid,
      "Reading uncertainty · mm",
      o.uncertainty_mm,
      (v) => (o.uncertainty_mm = v),
      "number",
    );
    field(
      grid,
      "Measured roll · degrees (optional)",
      o.roll_deg,
      (v) => (o.roll_deg = v),
      "number",
    );
    field(
      b,
      "Added trial mass · kg (optional)",
      o.added_mass_kg,
      (v) => (o.added_mass_kg = v),
      "number",
    );
    vector(
      b,
      "Added mass position · m (optional)",
      o.added_mass_position_m,
      (v) => (o.added_mass_position_m = v),
    );
    field(
      b,
      "Conditions, waterline range, tilt outcome & photo references",
      o.notes,
      (v) => (o.notes = v),
    );
    const remove = text("button", "Remove trial");
    remove.onclick = () => {
      state.config.observations.splice(index, 1);
      renderTrials();
      changed();
    };
    b.append(remove);
    $("trials").append(b);
  });
}
for (const [id, key] of [
  ["name", "name"],
  ["density", "density_kg_m3"],
  ["assembled", "assembled_mass_kg"],
  ["notes", "notes"],
])
  $(id).onchange = () => {
    state.config[key] = ["density", "assembled"].includes(id)
      ? number($(id).value)
      : $(id).value;
    if (id === "density") {
      state.config.density_source = "measured";
      $("density_source").value = "measured";
    }
    changed();
  };
$("density_source").onchange = () => {
  state.config.density_source = $("density_source").value;
  if ($("density_source").value !== "measured") {
    state.config.density_kg_m3 =
      $("density_source").value === "freshwater_reference" ? 1000 : 1025;
    $("density").value = state.config.density_kg_m3;
  }
  changed();
};
$("verified").onchange = () => {
  state.config.dimensions_checked = $("verified").checked;
  changed();
};
for (const [id, key] of [
  ["bottle_d", "diameter"],
  ["bottle_h", "length"],
])
  $(id).onchange = () => {
    state.config.bottle_dimensions_mm[key] = number($(id).value);
    changed();
  };
$("addpayload").onclick = () => {
  state.config.payloads.push({
    id: "load_" + (state.config.payloads.length + 1),
    mass_kg: null,
    com_m: null,
    displacement: "contained",
    size_m: null,
    notes: "",
  });
  renderPayloads();
  changed();
};
$("addtrial").onclick = () => {
  state.config.observations.push({
    id: "trial_" + (state.config.observations.length + 1),
    purpose: "validation",
    configuration: state.config.name,
    timestamp: new Date().toISOString(),
    water_density_kg_m3: state.config.density_kg_m3,
    readings_mm: {},
    uncertainty_mm: 1,
    roll_deg: null,
    added_mass_kg: null,
    added_mass_position_m: null,
    notes: "",
  });
  renderTrials();
  changed();
};
$("save").onclick = async () => {
  try {
    const rev = state.revision;
    await api("config", "PUT", state.config);
    if (rev === state.revision) setDirty(false);
    status(
      "Measurements saved locally. Use Download YAML for a portable copy.",
    );
  } catch (e) {
    status(e.message, true);
  }
};
$("download").onclick = async () => {
  try {
    const rev = state.revision;
    await api("config", "PUT", state.config);
    if (rev === state.revision) setDirty(false);
    location.href = "/api/config.yaml";
  } catch (e) {
    status(e.message, true);
  }
};
$("load").onchange = async () => {
  try {
    const f = $("load").files[0];
    if (!f) return;
    const r = await fetch("/api/import", {
      method: "POST",
      headers: { "Content-Type": "text/plain" },
      body: await f.text(),
    });
    const d = await r.json();
    if (!r.ok) throw new Error(JSON.stringify(d.detail));
    state.config = d;
    renderForm();
    changed();
    status(
      "Configuration loaded. Save measurements to keep it on this laptop.",
    );
  } catch (e) {
    status(e.message, true);
  }
};
async function job(kind) {
  state.busy = true;
  updateActions();
  const rev = state.revision;
  try {
    if (kind === "solve") {
      clearResult();
      await api("config", "PUT", state.config);
      setDirty(false); // the solve saves the measurements it uses
    }
    const { job_id } = await api(
      kind,
      "POST",
      kind === "solve" ? state.config : undefined,
    );
    status(
      kind === "export"
        ? "Generating the model from the CAD. This can take several minutes…"
        : "Solving equilibrium and local stability…",
      false,
      "working",
    );
    let j;
    do {
      await new Promise((r) => setTimeout(r, 1000));
      j = await api("jobs/" + job_id);
    } while (j.status === "running");
    if (j.status === "failed") throw new Error(j.message);
    if (kind === "export") {
      clearResult(); // a new model invalidates any earlier flotation result
      await loadGeometry();
      renderForm();
      status(
        "Model generated. Enter the physical measurements to unlock calculation.",
        false,
        "done",
      );
    } else if (rev !== state.revision) {
      status("Measurements changed during calculation. Old result discarded.");
    } else {
      showResult(j.result);
      const ok = j.result.status === "equilibrium";
      status(
        ok
          ? "Calculation complete. Open the Journey Sim tab to sail it; compare with independent water trials."
          : (j.result.message ?? j.result.status),
        false,
        ok ? "done" : "",
      );
    }
  } catch (e) {
    status(e.message, true);
    await recheckModel();
  } finally {
    state.busy = false;
    updateActions();
    void readiness();
  }
}
$("export").onclick = () => job("export");
$("solve").onclick = () => job("solve");
// Z-up scene, metres throughout. No waterline is drawn until a calculation succeeds.
const viewport = $("viewport"),
  scene = new THREE.Scene();
scene.background = new THREE.Color("#dce8e4");
const camera = new THREE.PerspectiveCamera(40, 1, 0.001, 50);
camera.up.set(0, 0, 1);
camera.position.set(1.3, -1.6, 1.1);
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
viewport.append(renderer.domElement);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
scene.add(new THREE.HemisphereLight(0xffffff, 0x68786c, 2));
const sun = new THREE.DirectionalLight(0xffffff, 3);
sun.position.set(-2, -3, 5);
scene.add(sun);
const bodyGroup = new THREE.Group();
scene.add(bodyGroup);
const meshGroup = new THREE.Group();
bodyGroup.add(meshGroup);
const DETAIL_COLOURS = { sail: 0xf4f4ef, solar_panel: 0x3a3e43 };
// Bottle-centre reference plane (body Z = 0, the fin rulers' zero). It tilts
// with the turtle; the water surface is the separate lighter plane.
const centre = new THREE.Mesh(
  new THREE.PlaneGeometry(1.3, 0.8),
  new THREE.MeshBasicMaterial({
    color: 0x1d5a78,
    transparent: true,
    opacity: 0.22,
    side: THREE.DoubleSide,
    depthWrite: false,
  }),
);
centre.visible = false; // optional: the "Centre plane" button shows it
bodyGroup.add(centre);
const axes = new THREE.AxesHelper(0.15);
bodyGroup.add(axes);
const water = new THREE.Mesh(
  new THREE.PlaneGeometry(3, 3),
  new THREE.MeshPhongMaterial({
    color: 0x3f86a3,
    transparent: true,
    opacity: 0.45,
    side: THREE.DoubleSide,
    depthWrite: false,
  }),
);
water.visible = false;
scene.add(water);
// The waterline: a fuchsia band (±3 mm) where the water surface cuts every
// visible part, rebuilt after each solve. Drawn over the translucent water so
// it reads from above and below.
const WATERLINE_HALF = 0.003;
const waterline = new THREE.Mesh(
  new THREE.BufferGeometry(),
  new THREE.MeshBasicMaterial({
    color: 0xff00ff,
    side: THREE.DoubleSide,
    polygonOffset: true,
    polygonOffsetFactor: -2,
    polygonOffsetUnits: -2,
  }),
);
waterline.visible = false;
waterline.renderOrder = 5;
scene.add(waterline);
function buildWaterline() {
  scene.updateMatrixWorld(true);
  const out = [],
    a = new THREE.Vector3(),
    b = new THREE.Vector3(),
    c = new THREE.Vector3();
  const h = WATERLINE_HALF;
  for (const part of meshGroup.children) {
    if (!part.visible) continue;
    const pos = part.geometry.attributes.position,
      idx = part.geometry.index.array,
      mw = part.matrixWorld;
    for (let i = 0; i < idx.length; i += 3) {
      a.fromBufferAttribute(pos, idx[i]).applyMatrix4(mw);
      b.fromBufferAttribute(pos, idx[i + 1]).applyMatrix4(mw);
      c.fromBufferAttribute(pos, idx[i + 2]).applyMatrix4(mw);
      // Points where this triangle's edges cross world Z = 0 (the water).
      const hits = [];
      for (const [p, q] of [
        [a, b],
        [b, c],
        [c, a],
      ])
        if (p.z > 0 !== q.z > 0) {
          const t = p.z / (p.z - q.z);
          hits.push([p.x + (q.x - p.x) * t, p.y + (q.y - p.y) * t]);
        }
      if (hits.length !== 2) continue;
      const [[x1, y1], [x2, y2]] = hits;
      // A vertical quad on the hull from -h to +h along the cut segment.
      out.push(
        x1,
        y1,
        -h,
        x2,
        y2,
        -h,
        x2,
        y2,
        h,
        x1,
        y1,
        -h,
        x2,
        y2,
        h,
        x1,
        y1,
        h,
      );
    }
  }
  waterline.geometry.dispose();
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(out, 3));
  waterline.geometry = g;
  waterline.visible = out.length > 0;
}
function marker(color) {
  const m = new THREE.Mesh(
    new THREE.SphereGeometry(0.013, 16, 12),
    new THREE.MeshBasicMaterial({ color, depthTest: false }),
  );
  m.visible = false;
  m.renderOrder = 10;
  scene.add(m);
  return m;
}
const cg = marker(0xc9473a),
  cb = marker(0x2252ba);
const payloadGroup = new THREE.Group();
bodyGroup.add(payloadGroup);
let sandMesh = null;
function updatePayloadView() {
  if (sandMesh)
    sandMesh.visible = (state.config?.sand_ballast?.state ?? "none") !== "none";
  for (const m of [...payloadGroup.children]) {
    payloadGroup.remove(m);
    m.geometry.dispose();
    m.material.dispose();
  }
  for (const p of state.config?.payloads ?? []) {
    if (!p.com_m) continue;
    const g =
      p.displacement === "box" && p.size_m && p.size_m.every((n) => n > 0)
        ? new THREE.BoxGeometry(...p.size_m)
        : new THREE.SphereGeometry(0.008, 12, 8);
    const m = new THREE.Mesh(
      g,
      new THREE.MeshPhongMaterial({
        color: 0xa25c4b,
        transparent: true,
        opacity: 0.7,
      }),
    );
    m.position.fromArray(p.com_m);
    payloadGroup.add(m);
  }
}
function axisLabel(label, position) {
  const canvas = document.createElement("canvas");
  canvas.width = 256;
  canvas.height = 64;
  const ctx = canvas.getContext("2d");
  ctx.font = '600 24px Mulish, "Helvetica Neue", Arial, sans-serif';
  ctx.fillStyle = "#244c43";
  ctx.fillText(label, 4, 40);
  const sprite = new THREE.Sprite(
    new THREE.SpriteMaterial({
      map: new THREE.CanvasTexture(canvas),
      depthTest: false,
    }),
  );
  sprite.position.fromArray(position);
  sprite.scale.set(0.18, 0.045, 1);
  bodyGroup.add(sprite);
}
axisLabel("0 · bottle centre", [0, 0, 0.025]);
axisLabel("+X front", [0.22, 0, 0]);
axisLabel("+Y port", [0, 0.22, 0]);
axisLabel("+Z up", [0, 0, 0.22]);
function reset() {
  camera.position.set(1.3, -1.6, 1.1);
  controls.target.set(0, 0, 0);
  controls.update();
}
$("reset").onclick = reset;
$("centre").onclick = () => {
  centre.visible = !centre.visible;
  $("centre").setAttribute("aria-pressed", String(centre.visible));
};
new ResizeObserver(() => {
  const w = viewport.clientWidth,
    h = viewport.clientHeight;
  if (!w || !h) return; // Buoyancy tab hidden: resize when it shows again
  renderer.setSize(w, h);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}).observe(viewport);
renderer.setAnimationLoop(() => {
  if (ui.tab !== "buoyancy") return; // nothing to draw behind another tab
  controls.update();
  renderer.render(scene, camera);
});
renderer.domElement.addEventListener("click", (e) => {
  const rect = renderer.domElement.getBoundingClientRect(),
    p = new THREE.Vector2(
      ((e.clientX - rect.left) / rect.width) * 2 - 1,
      (-(e.clientY - rect.top) / rect.height) * 2 + 1,
    ),
    ray = new THREE.Raycaster();
  ray.setFromCamera(p, camera);
  const hit = ray.intersectObjects(meshGroup.children)[0];
  if (hit) {
    $("selection").textContent =
      shortLabel(hit.object.userData.label) + " · double click to focus";
  }
});
renderer.domElement.addEventListener("dblclick", (e) => {
  const rect = renderer.domElement.getBoundingClientRect(),
    ray = new THREE.Raycaster();
  ray.setFromCamera(
    new THREE.Vector2(
      ((e.clientX - rect.left) / rect.width) * 2 - 1,
      (-(e.clientY - rect.top) / rect.height) * 2 + 1,
    ),
    camera,
  );
  const hit = ray.intersectObjects(meshGroup.children)[0];
  if (hit) {
    controls.target.copy(hit.point);
    const d = camera.position.clone().sub(hit.point).normalize();
    camera.position.copy(hit.point).addScaledVector(d, 0.4);
  }
});
async function loadGeometry() {
  state.geometry = await api("geometry");
  updateActions();
  if (!state.geometry.ready) {
    status(state.geometry.message + " Press Generate Model.");
    return;
  }
  for (const m of [...meshGroup.children]) {
    meshGroup.remove(m);
    m.geometry.dispose();
    [m.material].flat().forEach((x) => x.dispose());
  }
  for (const part of state.geometry.components) {
    const data = await api("mesh/" + part.id),
      g = new THREE.BufferGeometry();
    g.setAttribute(
      "position",
      new THREE.Float32BufferAttribute(data.vertices.flat(), 3),
    );
    const bottle = part.kind === "bottle" || part.kind === "housing";
    const base = new THREE.MeshPhongMaterial({
      color: bottle ? 0x86bfbe : part.id.includes("fin") ? 0x9b9c62 : 0xb79363,
      transparent: bottle,
      opacity: bottle ? 0.4 : 1,
      side: THREE.DoubleSide,
      flatShading: true,
    });
    // The export tags display-only details (sails, solar panel) by face, so
    // they can be drawn in their own colour inside one physics component.
    const tagged = Object.entries(data.highlights ?? {}).filter(
      ([name, faces]) => DETAIL_COLOURS[name] && faces.length,
    );
    let material = base;
    if (tagged.length) {
      const owner = new Int32Array(data.faces.length);
      tagged.forEach(([, faces], k) =>
        faces.forEach((f) => (owner[f] = k + 1)),
      );
      const order = [],
        materials = [base];
      for (let k = 0; k <= tagged.length; k++) {
        const start = order.length;
        data.faces.forEach((f, i) => owner[i] === k && order.push(...f));
        g.addGroup(start, order.length - start, k);
        if (k)
          materials.push(
            new THREE.MeshPhongMaterial({
              color: DETAIL_COLOURS[tagged[k - 1][0]],
              // Sails are thin sheets often lit from behind; a little
              // self-light keeps them reading white from any angle.
              emissive: tagged[k - 1][0] === "sail" ? 0x8c8c88 : 0x000000,
              side: THREE.DoubleSide,
              flatShading: true,
            }),
          );
      }
      g.setIndex(order);
      material = materials;
    } else g.setIndex(data.faces.flat());
    g.computeVertexNormals();
    const m = new THREE.Mesh(g, material);
    m.userData = part;
    meshGroup.add(m);
  }
  if (sandMesh) {
    bodyGroup.remove(sandMesh);
    sandMesh.geometry.dispose();
    sandMesh.material.dispose();
    sandMesh = null;
  }
  if (state.geometry.sand_ballast) {
    const data = await api("mesh/sand_ballast"),
      g = new THREE.BufferGeometry();
    g.setAttribute(
      "position",
      new THREE.Float32BufferAttribute(data.vertices.flat(), 3),
    );
    g.setIndex(data.faces.flat());
    g.computeVertexNormals();
    sandMesh = new THREE.Mesh(
      g,
      new THREE.MeshPhongMaterial({
        color: 0xdcbd7a,
        side: THREE.DoubleSide,
        flatShading: true,
      }),
    );
    sandMesh.userData = { id: "sand_ballast" };
    bodyGroup.add(sandMesh);
    updatePayloadView();
  }
  if (state.config) renderSandBallast(); // box estimate needs the geometry
  renderThumbnails();
  status("CAD ready. Complete the measurement survey to calculate flotation.");
}
// One small picture per group: the whole turtle in pale grey with that group
// highlighted, from the same angle as the main view, so front/rear/port bottles
// are told apart by position rather than shape.
function renderThumbnails() {
  state.thumbs = {};
  // Wide and short, framed on the highlighted part (the rest of the turtle
  // stays faint behind it for context).
  const W = 150,
    H = 60,
    SQ = 150; // square version, shown while a panel is open
  let r;
  try {
    r = new THREE.WebGLRenderer({ antialias: true, alpha: true });
  } catch {
    return; // no WebGL: groups simply show no picture
  }
  r.setPixelRatio(2);
  r.setSize(W, H);
  const sc = new THREE.Scene();
  sc.add(new THREE.HemisphereLight(0xffffff, 0x68786c, 2.2));
  const light = new THREE.DirectionalLight(0xffffff, 2.4);
  light.position.set(1, -1.5, 2);
  sc.add(light);
  const ghost = new THREE.MeshLambertMaterial({
      color: 0xb9c6bf,
      transparent: true,
      opacity: 0.35,
      depthWrite: false,
    }),
    hot = new THREE.MeshLambertMaterial({ color: 0xd9822b }),
    copies = meshGroup.children.map((m) => {
      const c = new THREE.Mesh(m.geometry, ghost);
      c.userData = m.userData;
      sc.add(c);
      return c;
    });
  const whole = new THREE.Box3();
  copies.forEach((c) => whole.expandByObject(c));
  const wholeR = whole.getBoundingSphere(new THREE.Sphere()).radius;
  const cam = new THREE.PerspectiveCamera(30, W / H, 0.01, 20);
  cam.up.set(0, 0, 1);
  const dir = new THREE.Vector3(1.3, -1.6, 1.1).normalize();
  // Fit a sphere of radius rad into the (short) vertical field of view.
  const frame = (centre, rad) => {
    const dist = (rad / Math.sin(THREE.MathUtils.degToRad(15))) * 1.05;
    cam.position.copy(centre).addScaledVector(dir, dist);
    cam.lookAt(centre);
  };
  for (const target of copies) {
    const s = new THREE.Box3()
      .setFromObject(target)
      .getBoundingSphere(new THREE.Sphere());
    // Small parts keep a little surrounding context: never zoom past ~1/6
    // of the whole turtle.
    frame(s.center, Math.max(s.radius, wholeR / 6));
    for (const c of copies) {
      c.material = c === target ? hot : ghost;
      c.renderOrder = c === target ? 1 : 0;
    }
    r.setSize(W, H);
    cam.aspect = W / H;
    cam.updateProjectionMatrix();
    r.render(sc, cam);
    const wide = r.domElement.toDataURL("image/png");
    r.setSize(SQ, SQ);
    cam.aspect = 1;
    cam.updateProjectionMatrix();
    r.render(sc, cam);
    state.thumbs[target.userData.id] = {
      wide,
      square: r.domElement.toDataURL("image/png"),
    };
  }
  ghost.dispose();
  hot.dispose();
  r.dispose();
  r.forceContextLoss();
}
// One stability graph. x = extra tilt away from the resting pose, y = the
// twist (moment) the water puts on the turtle there. Sim conventions: roll +
// raises port, pitch + lowers the bow; a positive moment turns the same way.
function stabilityFigure(curve, pose) {
  const roll = curve.axis === "roll";
  const words = roll
    ? { plus: "port side up", minus: "port side down", verb: "rolls" }
    : { plus: "bow down", minus: "bow up", verb: "pitches" };
  const rest = roll ? pose.roll_deg : pose.pitch_deg;
  const vals = curve.samples;
  const limit = Math.max(...vals.map((s) => Math.abs(s.moment_nm)), 1e-6);
  // Plot box inside a 340 x 230 viewBox.
  const L = 64,
    R = 326,
    T = 24,
    B = 176,
    X0 = (L + R) / 2,
    Y0 = (T + B) / 2;
  const sx = (deg) => X0 + (deg / 5) * ((R - L) / 2);
  const sy = (m) => Y0 - (m / (limit * 1.15)) * ((B - T) / 2);
  const fmt = (m) => (Math.abs(m) >= 10 ? m.toFixed(0) : m.toPrecision(2));
  const pts = vals.map((v) => `${sx(v.offset_deg)},${sy(v.moment_nm)}`);
  const dots = vals
    .map(
      (v) =>
        `<circle cx="${sx(v.offset_deg)}" cy="${sy(v.moment_nm)}" r="${v.offset_deg === 0 ? 4.5 : 2.6}" fill="${v.offset_deg === 0 ? "#c000c0" : "#315d4c"}"/>`,
    )
    .join("");
  const t = (x, y, str, extra = "") =>
    `<text x="${x}" y="${y}" font-size="10" fill="#456555" ${extra}>${str}</text>`;
  const svg =
    `<svg viewBox="0 0 340 230" role="img" aria-label="${curve.axis}: twist from the water versus extra tilt">` +
    // push-back (green) and tip-over (red) quadrants
    `<rect x="${L}" y="${T}" width="${X0 - L}" height="${Y0 - T}" fill="#dcefe0"/>` +
    `<rect x="${X0}" y="${Y0}" width="${R - X0}" height="${B - Y0}" fill="#dcefe0"/>` +
    `<rect x="${X0}" y="${T}" width="${R - X0}" height="${Y0 - T}" fill="#f6e4df"/>` +
    `<rect x="${L}" y="${Y0}" width="${X0 - L}" height="${B - Y0}" fill="#f6e4df"/>` +
    t(L + 5, Y0 - 6, "twists it back", 'fill="#2e7a4a" font-weight="600"') +
    t(
      R - 5,
      Y0 + 14,
      "twists it back",
      'fill="#2e7a4a" font-weight="600" text-anchor="end"',
    ) +
    t(R - 5, T + 13, "tips it further", 'fill="#a0473a" text-anchor="end"') +
    t(L + 5, B - 6, "tips it further", 'fill="#a0473a"') +
    // axes
    `<path d="M${L} ${Y0}H${R}M${X0} ${T}V${B}" stroke="#7f9a86" stroke-width="1"/>` +
    `<rect x="${L}" y="${T}" width="${R - L}" height="${B - T}" fill="none" stroke="#b8c9bb"/>` +
    // x ticks + title
    [-5, 0, 5]
      .map((d) =>
        t(
          sx(d),
          B + 13,
          d === 0 ? "0" : `${d > 0 ? "+" : "−"}5°`,
          'text-anchor="middle"',
        ),
      )
      .join("") +
    t(L, B + 28, `◀ more ${words.minus}`) +
    t(R, B + 28, `more ${words.plus} ▶`, 'text-anchor="end"') +
    t(
      X0,
      B + 44,
      `Extra ${curve.axis} away from the resting pose`,
      'text-anchor="middle" font-weight="600"',
    ) +
    // y ticks + title
    t(L - 5, sy(limit) + 3, `+${fmt(limit)}`, 'text-anchor="end"') +
    t(L - 5, Y0 + 3, "0", 'text-anchor="end"') +
    t(L - 5, sy(-limit) + 3, `−${fmt(limit)}`, 'text-anchor="end"') +
    `<path d="M${L - 3} ${sy(limit)}h3M${L - 3} ${sy(-limit)}h3" stroke="#7f9a86"/>` +
    t(L - 5, T - 8, "N·m", 'text-anchor="end"') +
    t(
      14,
      Y0,
      `Twist from the water`,
      `text-anchor="middle" font-weight="600" transform="rotate(-90 14 ${Y0})"`,
    ) +
    t(
      28,
      (T + Y0) / 2,
      `▲ ${words.plus}`,
      `text-anchor="middle" transform="rotate(-90 28 ${(T + Y0) / 2})"`,
    ) +
    t(
      28,
      (Y0 + B) / 2,
      `${words.minus} ▼`,
      `text-anchor="middle" transform="rotate(-90 28 ${(Y0 + B) / 2})"`,
    ) +
    // the curve
    `<polyline points="${pts.join(" ")}" stroke="#315d4c" fill="none" stroke-width="2"/>` +
    dots +
    `</svg>`;
  const f = document.createElement("figure");
  const verdict =
    curve.classification === "restoring"
      ? "self-righting"
      : curve.classification === "overturning"
        ? "tips over"
        : "neutral";
  f.append(
    text(
      "figcaption",
      `${roll ? "Roll" : "Pitch"} (${roll ? "side to side" : "bow to stern"}) · ${verdict}`,
    ),
  );
  f.insertAdjacentHTML("beforeend", svg);
  // A worked example from the +5° sample, in everyday units:
  // 1 N·m is about the twist of a 1 kg weight hung 10 cm off-centre.
  const m5 = vals.find((v) => v.offset_deg === 5)?.moment_nm ?? 0;
  const grams = Math.round(Math.abs(m5) / (9.81 * 0.1) / 0.01) * 10;
  const turnsBack = m5 < 0;
  const restTxt = `${rest > 0 ? "+" : ""}${rest.toFixed(1)}°`;
  f.append(
    text(
      "p",
      `The magenta dot is the resting pose (${curve.axis} ${restTxt}). Example: if a wave ${words.verb} it 5° more ${words.plus}, the water twists it ${turnsBack ? words.minus : words.plus} with ${Math.abs(m5).toPrecision(2)} N·m, about the twist of a ${grams} g weight hung 10 cm out from the centre. ${turnsBack ? `Let go and it ${words.verb} back to ${restTxt}.` : "Let go and it keeps going over."}`,
    ),
  );
  return f;
}
// Waterline gauge behind a fin card. The card is three bottle diameters
// tall: the grey lines at 1/3 and 2/3 are the bottle's bottom and top, the
// dotted line the bottle centre (ruler zero). The light blue water rises from
// the bottom to the predicted level. `diameters` = reading / bottle diameter
// (null = no prediction, no water).
// Roll/pitch cards also tilt the three lines by the angle (tiltDeg, CSS
// clockwise); the water always stays level.
function setWaterGauge(card, diameters, tiltDeg = 0) {
  const water = card.querySelector(".wlgauge .water");
  if (!water) return;
  const tilt = card.querySelector(".wlgauge .tilt");
  if (tilt)
    tilt.style.transform = `rotate(${diameters == null ? 0 : tiltDeg}deg)`;
  const pct =
    diameters == null
      ? 0
      : Math.min(100, Math.max(0, 50 + (diameters / 3) * 100));
  water.style.height = pct + "%";
  water.classList.toggle("dry", diameters == null);
}
function showResult(result) {
  state.result = result;
  updateActions();
  if (result.status !== "equilibrium") {
    $("graphs").replaceChildren();
    $("eqchoice").replaceChildren();
    $("results").textContent =
      result.message ??
      "Status: " +
        result.status +
        (result.capacity_kg
          ? " · maximum displacement " + result.capacity_kg.toFixed(3) + " kg"
          : "");
    return;
  }
  const e = result.equilibria[result.selected];
  bodyGroup.rotation.setFromRotationMatrix(
    new THREE.Matrix4().set(
      ...e.rotation[0],
      0,
      ...e.rotation[1],
      0,
      ...e.rotation[2],
      0,
      0,
      0,
      0,
      1,
    ),
  );
  bodyGroup.position.z = e.heave_m;
  water.visible = true;
  cg.position.fromArray(e.centre_mass_m);
  cb.position.fromArray(e.centre_buoyancy_m);
  cg.visible = cb.visible = true;
  $("legend").hidden = false;
  for (const part of meshGroup.children) {
    const config = state.config.components.find(
      (c) => c.id === part.userData.id,
    );
    part.visible = config.installed;
    part.position.fromArray(config.offset_m);
  }
  buildWaterline();
  // Waterline per fin: one number at the middle of the fin (the
  // mean of its port and starboard face rulers, which is exact because the
  // water plane is flat). Red when the water is beyond the bottle radius
  // there (bottle under water, or clear of it).
  const radiusMm = (state.geometry?.bottle_diameter_m ?? 0) * 500;
  const finMm = {};
  for (const fin of ["front", "rear"]) {
    const rr = e.rulers.filter(
      (r) => r.id.startsWith(fin) && r.reading_mm != null,
    );
    const card = $(fin).parentElement,
      note = card.querySelector("span");
    if (!rr.length) {
      $(fin).textContent = "—";
      setWaterGauge(card, null);
      card.classList.remove("submerged");
      note.textContent = "no ruler on this fin";
      continue;
    }
    const mm = rr.reduce((a, r) => a + r.reading_mm, 0) / rr.length;
    finMm[fin] = mm;
    // Shown in centimetres to one decimal, e.g. "+2.9cm".
    const cm = Math.round(mm) / 10;
    $(fin).textContent = `${cm > 0 ? "+" : ""}${cm.toFixed(1)}cm`;
    setWaterGauge(card, radiusMm > 0 ? mm / (2 * radiusMm) : null);
    const over = radiusMm > 0 && Math.abs(mm) > radiusMm;
    card.classList.toggle("submerged", over);
    note.textContent = over
      ? mm > 0
        ? `above the bottle top (radius ${(radiusMm / 10).toFixed(1)}cm): bottle under water`
        : `below the bottle bottom (radius ${(radiusMm / 10).toFixed(1)}cm): bottle clear of the water`
      : "from the bottle centre, middle of the fin";
    const [lo, hi] = state.geometry?.rulers?.find((g) => g.id === rr[0].id)
      ?.range_mm ?? [-Infinity, Infinity];
    if (mm < lo || mm > hi) note.textContent += " · beyond the engraved scale";
  }
  // Roll/pitch gauges: the bottle lines tilt by the angle about the panel
  // centre (the turtle's middle); the level water sits at the midpoint of the
  // front and rear readings. Roll is seen from astern (port on the left), so
  // + roll (port up) is a clockwise turn; pitch is seen from starboard (bow
  // on the right), so + pitch (bow down) is clockwise too.
  const mids = Object.values(finMm);
  const midMm = mids.length
    ? mids.reduce((a, v) => a + v, 0) / mids.length
    : null;
  const midDiameters =
    midMm != null && radiusMm > 0 ? midMm / (2 * radiusMm) : null;
  setWaterGauge($("roll").parentElement, midDiameters, e.roll_deg);
  setWaterGauge($("pitch").parentElement, midDiameters, e.pitch_deg);
  // Roll + raises port; pitch + lowers the bow (the sim's conventions).
  const deg1 = (v) => `${v > 0 ? "+" : ""}${v.toFixed(1)}°`;
  $("roll").textContent = deg1(e.roll_deg);
  $("pitch").textContent = deg1(e.pitch_deg);
  const level = (v) => Math.abs(v) < 0.05;
  $("roll").parentElement.querySelector("span").textContent = level(e.roll_deg)
    ? "level"
    : e.roll_deg > 0
      ? "port side up"
      : "port side down";
  $("pitch").parentElement.querySelector("span").textContent = level(
    e.pitch_deg,
  )
    ? "level"
    : e.pitch_deg > 0
      ? "bow down, stern up"
      : "bow up, stern down";
  $("results").replaceChildren(
    text(
      "p",
      `Mass ${result.mass_kg.toFixed(3)} kg · displacement ${(e.volume_m3 * 1000).toFixed(3)} litres · ${e.stable ? "restoring about both local axes" : "check stability below"}. Red = centre of mass; blue = centre of buoyancy.`,
    ),
    text("p", result.search_note),
  );
  // Middle: which balanced pose to inspect (stable ones are where the
  // turtle settles; unstable ones are balance points it falls away from).
  $("eqchoice").replaceChildren();
  if (result.equilibria.length > 1) {
    const chooser = select(
      $("eqchoice"),
      "Inspect equilibrium",
      String(result.selected),
      result.equilibria.map((pose, i) => [
        String(i),
        `${i + 1}: roll ${pose.roll_deg.toFixed(1)}°, pitch ${pose.pitch_deg.toFixed(1)}° · ${pose.stable ? "stable: it settles here" : "unstable: it tips away"}`,
      ]),
      () => {},
    );
    chooser.onchange = () => {
      result.selected = Number(chooser.value);
      showResult(result);
    };
    $("results").append(
      text(
        "p",
        `${result.equilibria.length} balanced poses found. Only a stable one (restoring in both roll and pitch) is a place the turtle comes to rest; an unstable one balances only in theory and tips off at the slightest nudge. All poses are kept in the saved result.`,
      ),
    );
  }
  for (const w of result.warnings) $("results").append(text("p", w));
  $("graphs").replaceChildren();
  $("graphs").append(
    text(
      "p",
      "If a wave tips the turtle a little away from its resting pose, how hard does the water twist it, and which way? Green zones: the water twists it back (good). Red zones: the water tips it further over.",
    ),
  );
  for (const curve of e.stability) {
    $("graphs").append(stabilityFigure(curve, e));
  }
  $("comparisons").replaceChildren();
  for (const comp of result.configuration.observations
    .filter(
      (o) =>
        o.configuration === result.configuration.name &&
        o.water_density_kg_m3 === result.density_kg_m3,
    )
    .map((o) => ({
      ...o,
      residuals_mm: Object.fromEntries(
        e.rulers
          .filter((r) => r.in_range && o.readings_mm[r.id] != null)
          .map((r) => [r.id, r.reading_mm - o.readings_mm[r.id]]),
      ),
    }))) {
    $("comparisons").append(
      text(
        "p",
        comp.id +
          " / " +
          comp.purpose +
          " · predicted − measured: " +
          Object.entries(comp.residuals_mm)
            .map(([id, v]) => id + " " + v.toFixed(1) + " mm")
            .join(", "),
      ),
    );
  }
}
try {
  state.config = await api("config");
  await loadGeometry();
  renderForm();
} catch (e) {
  status(e.message, true);
}

// ---------------------------------------------------------------- Stage 3: sailing
// Overhead track is north-up, world x east / y north in metres, starting at 0,0.
// Voyage set-up. `start` is the launch pin; `dest` the destination:
//   mode "gaza_coast" (reached = landfall on the Gaza segment), "point"
//   (lat/lon, reached within the arrival radius) or "none". `id` is the menu
//   entry: a named site/destination, or "pin" for one dropped on the map.
const sail = {
  scenarios: [],
  run: null,
  start: { lat: null, lon: null },
  dest: { mode: "gaza_coast", id: "gaza_coast", lat: null, lon: null, name: "Gaza coast", stop: true },
};
// ---- Map (eastern Mediterranean). /api/geography returns land polygons,
// place names, launch sites, destinations, the Gaza segment and the largest
// view, already projected to metres about the start, in the same frame as
// the track (x east, y north, start at 0,0).
const geo = { data: null };
// JS port of core/geography.py: spherical azimuthal-equidistant projection
// about (lat0, lon0), great-circle distance, bearing and destination point.
const EARTH_R = 6371008.8;
const rad = (d) => (d * Math.PI) / 180;
const degOf = (r) => (r * 180) / Math.PI;
function toLocal(lat0, lon0, lat, lon) {
  const p0 = rad(lat0),
    p = rad(lat),
    dl = rad(lon - lon0);
  const cosc =
    Math.sin(p0) * Math.sin(p) + Math.cos(p0) * Math.cos(p) * Math.cos(dl);
  const c = Math.acos(Math.max(-1, Math.min(1, cosc)));
  const k = c < 1e-12 ? 1 : c / Math.sin(c);
  return [
    EARTH_R * k * Math.cos(p) * Math.sin(dl),
    EARTH_R * k * (Math.cos(p0) * Math.sin(p) - Math.sin(p0) * Math.cos(p) * Math.cos(dl)),
  ];
}
function toLatLon(lat0, lon0, x, y) {
  const rho = Math.hypot(x, y);
  if (rho < 1e-9) return [lat0, lon0];
  const p0 = rad(lat0),
    c = rho / EARTH_R;
  const p = Math.asin(
    Math.cos(c) * Math.sin(p0) + (y * Math.sin(c) * Math.cos(p0)) / rho,
  );
  const l =
    rad(lon0) +
    Math.atan2(
      x * Math.sin(c),
      rho * Math.cos(p0) * Math.cos(c) - y * Math.sin(p0) * Math.sin(c),
    );
  return [degOf(p), ((degOf(l) + 540) % 360) - 180];
}
function greatCircle(lat1, lon1, lat2, lon2) {
  const dp = rad(lat2 - lat1),
    dl = rad(lon2 - lon1);
  const a =
    Math.sin(dp / 2) ** 2 +
    Math.cos(rad(lat1)) * Math.cos(rad(lat2)) * Math.sin(dl / 2) ** 2;
  return 2 * EARTH_R * Math.asin(Math.min(1, Math.sqrt(a)));
}
function bearingTo(lat1, lon1, lat2, lon2) {
  const p1 = rad(lat1),
    p2 = rad(lat2),
    dl = rad(lon2 - lon1);
  const y = Math.sin(dl) * Math.cos(p2),
    x = Math.cos(p1) * Math.sin(p2) - Math.sin(p1) * Math.cos(p2) * Math.cos(dl);
  return (degOf(Math.atan2(y, x)) + 360) % 360;
}
function destinationPoint(lat, lon, bearing, distance) {
  const p1 = rad(lat),
    l1 = rad(lon),
    b = rad(bearing),
    d = distance / EARTH_R;
  const p2 = Math.asin(
    Math.sin(p1) * Math.cos(d) + Math.cos(p1) * Math.sin(d) * Math.cos(b),
  );
  const l2 =
    l1 +
    Math.atan2(
      Math.sin(b) * Math.sin(d) * Math.cos(p1),
      Math.cos(d) - Math.sin(p1) * Math.sin(p2),
    );
  return [degOf(p2), ((degOf(l2) + 540) % 360) - 180];
}
// A lat/lon in the current map frame (metres about the launch pin).
const here = (lat, lon) => toLocal(sail.start.lat, sail.start.lon, lat, lon);
// Load the map projected about (lat, lon). Resolves false (keeping the old
// launch) when the point is on land.
async function loadGeography(lat, lon) {
  const q = lat == null ? "" : `?lat=${lat}&lon=${lon}`;
  // Keep the view where it is while the map re-projects about a new start.
  const keep =
    geo.data && view.user
      ? toLatLon(geo.data.start.lat, geo.data.start.lon, view.mx, view.my)
      : null;
  try {
    const d = await api("geography" + q);
    if (d.start_on_land && geo.data) {
      status(
        `The launch point ${latlon(lat, lon)} is on land. Pick a point at sea.`,
        true,
      );
      return false;
    }
    geo.data = d;
    sail.start = { lat: d.start.lat, lon: d.start.lon };
    if (keep) [view.mx, view.my] = toLocal(d.start.lat, d.start.lon, ...keep);
  } catch (e) {
    status("Map: " + e.message, true);
    return false;
  }
  fillMapMenus();
  refreshTrack();
  return true;
}
async function setStart(lat, lon) {
  if (geo.data && lat === sail.start.lat && lon === sail.start.lon) return true;
  return loadGeography(lat, lon);
}
// ---- Launch and destination menus above the map.
const PICK = "pick";
const sameSpot = (a, b) =>
  Math.abs(a.lat - b.lat) < 1e-6 && Math.abs(a.lon - b.lon) < 1e-6;
function launchName() {
  const site = geo.data?.launch_sites.find((s) => sameSpot(s, sail.start));
  return site ? site.name : "Map pin";
}
function fillMapMenus() {
  const d = geo.data;
  if (!d) return;
  const option = (value, label) => {
    const o = text("option", label);
    o.value = value;
    return o;
  };
  const site = d.launch_sites.find((s) => sameSpot(s, sail.start));
  $("launchsite").replaceChildren(
    ...d.launch_sites.map((s) => option(s.id, s.name)),
    ...(site ? [] : [option("pin", `Map pin · ${latlon(sail.start.lat, sail.start.lon)}`)]),
    option(PICK, "Pick on map…"),
  );
  $("launchsite").value = site ? site.id : "pin";
  const dest = sail.dest;
  $("destsite").replaceChildren(
    option("gaza_coast", "Gaza coast (Beit Lahia → Rafah)"),
    ...d.destinations.map((p) => option(p.id, p.name)),
    ...(dest.id === "pin"
      ? [option("pin", `${dest.name} · ${latlon(dest.lat, dest.lon)}`)]
      : []),
    option(PICK, "Pick on map…"),
    option("none", "None"),
  );
  $("destsite").value = dest.id;
  $("destradiuslabel").hidden = dest.mode !== "point";
  // Distance and bearing from the launch to Gaza City.
  const gaza = d.places.find((p) => p.name === "Gaza");
  $("launchinfo").textContent = gaza
    ? `Launch → Gaza: ${dist(greatCircle(sail.start.lat, sail.start.lon, gaza.lat, gaza.lon))}, ` +
      `bearing ${fmt(bearingTo(sail.start.lat, sail.start.lon, gaza.lat, gaza.lon), 0)}°`
    : "";
}
function setDest(dest) {
  sail.dest = { stop: true, ...dest };
  fillMapMenus();
}
// A change to the voyage set-up makes the scenario Custom and drops the run.
function voyageChanged() {
  markCustom();
  dropSailRun();
}
$("launchsite").onchange = async () => {
  const v = $("launchsite").value;
  if (v === PICK) return startPick("launch");
  const site = geo.data.launch_sites.find((s) => s.id === v);
  if (site && (await setStart(site.lat, site.lon))) voyageChanged();
};
$("destsite").onchange = () => {
  const v = $("destsite").value;
  if (v === PICK) return startPick("dest");
  if (v === "pin") return;
  if (v === "gaza_coast")
    setDest({ mode: "gaza_coast", id: v, name: "Gaza coast", lat: null, lon: null });
  else if (v === "none")
    setDest({ mode: "none", id: v, name: "", lat: null, lon: null });
  else {
    const p = geo.data.destinations.find((p) => p.id === v);
    setDest({ mode: "point", id: v, name: p.name, lat: p.lat, lon: p.lon });
  }
  voyageChanged();
};
$("destradius").onchange = () => voyageChanged();
// ---- Picking a pin on the map: the next click (not a drag) places it.
const pick = { kind: null };
function startPick(kind) {
  pick.kind = kind;
  $("track").classList.add("picking");
  $("pickhint").hidden = false;
  $("pickhint").textContent =
    kind === "launch"
      ? "Click the sea to set the launch point · Esc cancels"
      : "Click the map to set the destination · Esc cancels";
}
function endPick() {
  pick.kind = null;
  $("track").classList.remove("picking");
  $("pickhint").hidden = true;
  fillMapMenus(); // put the menus back on the current pins
}
document.addEventListener("keydown", (e) => {
  if (e.key === "Escape" && pick.kind) endPick();
});
async function pickAt(px, py) {
  const kind = pick.kind;
  if (!view.last || !geo.data) return;
  const [x, y] = view.last.unP(px, py);
  const [lat, lon] = toLatLon(sail.start.lat, sail.start.lon, x, y);
  const r5 = (v) => Math.round(v * 1e5) / 1e5;
  endPick();
  if (kind === "launch") {
    if (await setStart(r5(lat), r5(lon))) voyageChanged();
  } else {
    setDest({ mode: "point", id: "pin", name: "Map pin", lat: r5(lat), lon: r5(lon) });
    voyageChanged();
  }
}
// ---- View: auto (whole sea before a run, fitted to the track after one)
// until the user pans or zooms; then an explicit centre (mx, my metres) and
// scale (px/m). "Follow turtle" centres on the turtle at the slider's time.
const view = { user: false, mx: 0, my: 0, scale: 0, current: 0, follow: false, last: null };
const MIN_VIEW_M = 50; // most zoomed in: about 50 m across
function seaView(W, H) {
  const e = geo.data?.view_extent_m;
  if (!e) return null;
  return {
    scale: Math.min(W / (e[2] - e[0]), H / (e[3] - e[1])),
    mx: (e[0] + e[2]) / 2,
    my: (e[1] + e[3]) / 2,
  };
}
// Scale and centre for this frame. `fit` is the auto view, `focus` the
// turtle's position (x, y metres).
function mapView(W, H, fit, focus) {
  const sea = seaView(W, H);
  let v;
  if (view.follow && focus)
    v = {
      scale: view.user ? view.scale : view.current || sea?.scale || 1,
      mx: focus[0],
      my: focus[1],
    };
  else if (view.user) v = { scale: view.scale, mx: view.mx, my: view.my };
  else v = { ...(fit ?? sea ?? { scale: 1, mx: 0, my: 0 }) };
  v.P = (x, y) => [W / 2 + (x - v.mx) * v.scale, H / 2 - (y - v.my) * v.scale];
  v.unP = (px, py) => [v.mx + (px - W / 2) / v.scale, v.my - (py - H / 2) / v.scale];
  view.current = v.scale;
  view.last = v;
  return v;
}
// From auto to explicit, starting from what is on screen now.
function takeControl() {
  if (view.user || !view.last) return;
  view.user = true;
  view.scale = view.last.scale;
  view.mx = view.last.mx;
  view.my = view.last.my;
}
function zoomLimits(W, H) {
  const sea = seaView(W, H);
  return [(sea?.scale ?? 1e-6) * 0.5, Math.min(W, H) / MIN_VIEW_M];
}
// Zoom by `factor`, about the canvas point (px, py) when given.
function zoomMap(factor, px, py) {
  const c = $("track"),
    W = c.clientWidth,
    H = c.clientHeight;
  if (!view.last) return;
  takeControl();
  const [lo, hi] = zoomLimits(W, H);
  const s = Math.min(hi, Math.max(lo, view.scale * factor));
  if (px != null && !view.follow) {
    const [wx, wy] = view.last.unP(px, py);
    view.mx = wx - (px - W / 2) / s;
    view.my = wy + (py - H / 2) / s;
  }
  view.scale = s;
  refreshTrack();
}
function setFollow(on) {
  view.follow = on;
  $("followturtle").checked = on;
}
$("zoomin").onclick = () => zoomMap(2);
$("zoomout").onclick = () => zoomMap(0.5);
$("zoomsea").onclick = () => {
  const c = $("track"),
    sea = seaView(c.clientWidth, c.clientHeight);
  if (!sea) return;
  setFollow(false);
  Object.assign(view, { user: true, scale: sea.scale, mx: sea.mx, my: sea.my });
  refreshTrack();
};
$("followturtle").onchange = () => {
  setFollow($("followturtle").checked);
  if (!view.follow && view.last) {
    // Stay where the turtle was when following stops.
    takeControl();
    view.mx = view.last.mx;
    view.my = view.last.my;
  }
  refreshTrack();
};
function syncZoomButtons(W, H) {
  const sea = seaView(W, H);
  const [lo, hi] = zoomLimits(W, H);
  $("zoomin").disabled = view.current >= hi - 1e-9;
  $("zoomout").disabled = !sea || view.current <= lo * 1.0001;
  $("zoomsea").disabled = !sea;
}
// Drag to pan, wheel to zoom about the pointer. A press that moves less than
// 4 px is a click: it drops a pin while picking.
{
  const c = $("track");
  let down = null;
  c.addEventListener("pointerdown", (e) => {
    if (e.button !== 0) return;
    down = { x: e.clientX, y: e.clientY, moved: false, mx: 0, my: 0 };
    c.setPointerCapture(e.pointerId);
  });
  c.addEventListener("pointermove", (e) => {
    if (!down) return;
    const dx = e.clientX - down.x,
      dy = e.clientY - down.y;
    if (!down.moved) {
      if (Math.hypot(dx, dy) < 4) return;
      takeControl();
      setFollow(false);
      down.moved = true;
      down.mx = view.mx;
      down.my = view.my;
      c.classList.add("dragging");
    }
    view.mx = down.mx - dx / view.scale;
    view.my = down.my + dy / view.scale;
    refreshTrack();
  });
  c.addEventListener("pointerup", (e) => {
    if (!down) return;
    const was = down;
    down = null;
    c.classList.remove("dragging");
    if (!was.moved && pick.kind) {
      const r = c.getBoundingClientRect();
      void pickAt(e.clientX - r.left, e.clientY - r.top);
    }
  });
  c.addEventListener("pointercancel", () => {
    down = null;
    c.classList.remove("dragging");
  });
  c.addEventListener(
    "wheel",
    (e) => {
      e.preventDefault();
      const r = c.getBoundingClientRect();
      const dy = e.deltaY * (e.deltaMode === 1 ? 16 : e.deltaMode === 2 ? 400 : 1);
      zoomMap(
        Math.exp(Math.max(-1, Math.min(1, -dy * 0.002))),
        e.clientX - r.left,
        e.clientY - r.top,
      );
    },
    { passive: false },
  );
}
// The Gaza segment: a soft amber area, stronger when it is the destination.
function drawGaza(g, v, strong) {
  const ring = geo.data?.gaza?.[0];
  if (!ring) return;
  g.beginPath();
  ring.forEach(([x, y], i) => {
    const [px, py] = v.P(x, y);
    if (i) g.lineTo(px, py);
    else g.moveTo(px, py);
  });
  g.closePath();
  g.fillStyle = strong ? "rgba(176,122,18,0.28)" : "rgba(176,122,18,0.10)";
  g.strokeStyle = strong ? "#b07a12" : "rgba(176,122,18,0.5)";
  g.lineWidth = strong ? 2 : 1;
  g.fill();
  g.stroke();
}
// A map pin: teardrop with its point on (px, py), optional label.
function drawPin(g, px, py, colour, label) {
  g.fillStyle = colour;
  g.strokeStyle = "#ffffff";
  g.lineWidth = 1.5;
  g.beginPath();
  g.moveTo(px, py);
  g.arc(px, py - 13, 7, Math.PI * 0.8, Math.PI * 2.2);
  g.closePath();
  g.fill();
  g.stroke();
  g.fillStyle = "#ffffff";
  g.beginPath();
  g.arc(px, py - 13, 2.5, 0, 2 * Math.PI);
  g.fill();
  if (label) {
    g.font = "600 11px Mulish, sans-serif";
    const w = g.measureText(label).width;
    g.fillStyle = "rgba(251,252,247,0.88)";
    g.fillRect(px + 10, py - 25, w + 6, 16);
    g.fillStyle = colour;
    g.fillText(label, px + 13, py - 13);
  }
}
// The destination pin (and arrival circle) for a point destination.
function drawDestPin(g, v, radius_m) {
  if (sail.dest.mode !== "point" || sail.start.lat == null) return null;
  const [dx, dy] = v.P(...here(sail.dest.lat, sail.dest.lon));
  const r = radius_m * v.scale;
  if (r > 4) {
    g.strokeStyle = "#b07a12";
    g.fillStyle = "rgba(176,122,18,0.12)";
    g.lineWidth = 1.5;
    g.setLineDash([5, 4]);
    g.beginPath();
    g.arc(dx, dy, r, 0, 2 * Math.PI);
    g.fill();
    g.stroke();
    g.setLineDash([]);
  }
  drawPin(g, dx, dy, "#b07a12", sail.dest.name);
  return [dx, dy];
}
const radiusM = () => {
  const v = Number($("destradius").value);
  return Number.isFinite(v) && v > 0 ? Math.min(50, v) * 1000 : 2000;
};
// Land, coast and place names under the track.
function drawMap(g, v, W, H) {
  const d = geo.data;
  if (!d) return;
  g.fillStyle = "#ece6d3";
  g.strokeStyle = "#a89d7c";
  g.lineWidth = 1;
  g.beginPath();
  for (const poly of d.land)
    for (const ring of poly) {
      ring.forEach(([x, y], i) => {
        const [px, py] = v.P(x, y);
        if (i) g.lineTo(px, py);
        else g.moveTo(px, py);
      });
      g.closePath();
    }
  g.fill("evenodd");
  g.stroke();
  // Place names; skip any that would overlap one already drawn.
  g.font = "10px Mulish, sans-serif";
  const taken = [];
  for (const pl of d.places) {
    const [px, py] = v.P(pl.x_m, pl.y_m);
    // Off screen, or on the caption/key row along the bottom: skip.
    if (px < -40 || px > W + 40 || py < -10 || py > H - 26) continue;
    const w = g.measureText(pl.name).width;
    const box = [px + 5, py - 11, px + 9 + w, py + 3];
    if (taken.some((b) => box[0] < b[2] && box[2] > b[0] && box[1] < b[3] && box[3] > b[1]))
      continue;
    taken.push(box);
    g.fillStyle = "#6b5f45";
    g.beginPath();
    g.arc(px, py, 2.2, 0, 2 * Math.PI);
    g.fill();
    g.fillText(pl.name, px + 6, py - 1);
  }
}
// North-up grid with its spacing in the bottom-left caption.
function drawGrid(g, v, W, H) {
  const step = niceStep(Math.min(W, H) / v.scale);
  g.strokeStyle = "rgba(120,160,170,0.35)";
  g.lineWidth = 1;
  const x0 = v.mx - W / v.scale / 2,
    y0 = v.my - H / v.scale / 2;
  for (let gx = Math.floor(x0 / step) * step; gx < x0 + W / v.scale; gx += step) {
    const [px] = v.P(gx, 0);
    g.beginPath();
    g.moveTo(px, 0);
    g.lineTo(px, H);
    g.stroke();
  }
  for (let gy = Math.floor(y0 / step) * step; gy < y0 + H / v.scale; gy += step) {
    const [, py] = v.P(0, gy);
    g.beginPath();
    g.moveTo(0, py);
    g.lineTo(W, py);
    g.stroke();
  }
  return step;
}
const deg = Math.PI / 180;
const fmt = (v, d = 1) => (v == null ? "—" : Number(v).toFixed(d));
// ---- Dials.
// Compass kinds (value = compass degrees, 0 north, clockwise):
//   heading: turtle facing the value; from: flow arrow coming FROM the value;
//   target: destination in the value's direction (no dial uses it since the
//   map pins replaced the destination dial).
// sail: sail angle to the hull, 0 = square across, + = counter-clockwise seen
//   from above; the bow points up and the servo's unreachable arc is greyed.
// minutes: a 60-minute clock face.
const COMPASS = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
const CUSTOM = "__custom";
// Speed caps for the dials (m/s). The preview arrows scale to these
// (square root), so an arrow at full length means the cap. The engine accepts more
// (sailing_setup.py), but the panel keeps to a range the arrows can show.
const SPEED_MAX = { sc_wind_speed: 30, sc_cur_speed: 3 };
// Named conditions above the speed fields: [name, m/s, tooltip detail].
// Picking one fills in the m/s;
// typing a speed that matches none shows "Your own". Wind speeds are
// mid-range Beaufort values; current speeds are rounded typical values.
const SPEED_PRESETS = {
  sc_wind_speed: {
    menu: "sc_wind_preset",
    items: [
      ["No wind", 0, "Beaufort 0"],
      ["Light breeze", 2.5, "Beaufort 2"],
      ["Moderate breeze", 7, "Beaufort 4"],
      ["Windy day", 9.5, "Beaufort 5, fresh breeze"],
      ["Strong breeze", 12, "Beaufort 6"],
      ["Minor gale", 15.5, "Beaufort 7, near gale"],
      ["Gale", 19, "Beaufort 8"],
      ["Strong gale", 22.5, "Beaufort 9"],
      ["Storm", 26.5, "Beaufort 10"],
    ],
  },
  sc_cur_speed: {
    menu: "sc_cur_preset",
    items: [
      ["Still water", 0, "no current"],
      ["Barely drifting", 0.05, "~0.1 knot"],
      ["Slow current", 0.2, "~0.4 knot"],
      ["Moderate current", 0.5, "~1 knot"],
      ["Strong current", 1, "~2 knots"],
      ["Tidal stream", 1.5, "~3 knots"],
      ["Fast tidal race", 2.5, "~5 knots"],
    ],
  },
};
// Show the preset matching a speed field's value, or "Your own".
function syncPreset(id) {
  const p = SPEED_PRESETS[id];
  const menu = $(p.menu),
    v = Number($(id).value);
  const hit = p.items.findIndex(
    ([, s]) => $(id).value !== "" && Math.abs(s - v) < 1e-9,
  );
  menu.value = hit < 0 ? "" : String(hit);
}
for (const [id, p] of Object.entries(SPEED_PRESETS)) {
  const menu = $(p.menu);
  menu.replaceChildren(
    ...p.items.map(([name, v, detail], i) => {
      const o = text("option", name);
      o.value = String(i);
      o.title = `${v} m/s · ${detail}`;
      return o;
    }),
  );
  const own = text("option", "Your own");
  own.value = "";
  own.disabled = true;
  menu.append(own);
  menu.addEventListener("change", () => {
    if (menu.value === "") return;
    $(id).value = p.items[Number(menu.value)][1];
  });
  $(id).addEventListener("input", () => syncPreset(id));
}
// What Custom starts with: a 5 m/s breeze and a weak 0.05 m/s current, both
// from the south, bow north, sail square (change timer at 15 min, also
// square), 30-minute trip, heading for the Gaza coast.
const CUSTOM_DEFAULT = {
  description:
    "Your own settings. Every dial and field is used as set. Starts as a 5 m/s breeze and a weak 0.05 m/s current, both from the south.",
  duration_s: 1800,
  heading_deg: 0,
  wind_from_deg: 180,
  wind_speed_mps: 5,
  current_from_deg: 180,
  current_speed_mps: 0.05,
  destination: "gaza_coast",
  // Sail square from the start; the change timer set to 15 min, also square.
  servo_schedule: [
    { t_s: 0, servo_pos: 90 },
    { t_s: 900, servo_pos: 90 },
  ],
};
// Trip time in words, as the voyage card (core/voyage.py span): "45 min",
// "5 h 20 min", "3 d 7 h". `after(t)` reads "at the launch" for t = 0.
const span = (t) => {
  t = Math.round(t);
  if (t < 60) return `${t} s`;
  if (t < 3600) return `${Math.floor(t / 60)} min`;
  if (t < 86400) return `${Math.floor(t / 3600)} h ${Math.floor((t % 3600) / 60)} min`;
  return `${Math.floor(t / 86400)} d ${Math.floor((t % 86400) / 3600)} h`;
};
const after = (t) => (t < 0.5 ? "at the launch" : `after ${span(t)}`);
// Launch time: the drawer's datetime-local value read as UTC.
const launchTimeISO = () =>
  $("sc_launch_time").value ? `${$("sc_launch_time").value.slice(0, 16)}:00Z` : null;
{
  const now = new Date();
  $("sc_launch_time").value = `${now.toISOString().slice(0, 10)}T06:00`;
}
// Trip time as m:ss; h:mm:ss past an hour; "2 d 14:30" past a day.
const pad2 = (v) => String(v).padStart(2, "0");
const clock = (t) => {
  t = Math.round(t);
  if (t < 3600) return `${Math.floor(t / 60)}:${pad2(t % 60)}`;
  const h = Math.floor(t / 3600),
    m = Math.floor((t % 3600) / 60);
  if (t < 86400) return `${h}:${pad2(m)}:${pad2(t % 60)}`;
  return `${Math.floor(h / 24)} d ${pad2(h % 24)}:${pad2(m)}`;
};
// Distances: metres below 1 km, km above.
const dist = (m) =>
  m >= 1000 ? `${fmt(m / 1000, m >= 10000 ? 0 : 1)} km` : `${fmt(m, 0)} m`;
const latlon = (lat, lon) =>
  lat == null
    ? ""
    : `${fmt(Math.abs(lat), 4)}° ${lat >= 0 ? "N" : "S"} ${fmt(Math.abs(lon), 4)}° ${lon >= 0 ? "E" : "W"}`;
const compassName = (v) => COMPASS[Math.round(v / 45) % 8];
const wrap = (v) => ((Math.round(v) % 360) + 360) % 360;
// Servo mapping from physics/hydrodynamics.yaml (loaded below); these are its
// defaults: servo_pos 0..180 spans 270° of travel, servo 90 = sail square.
const servoMap = { travel: 270, zero: 90 };
const sailLimits = () => [
  ((0 - servoMap.zero) * servoMap.travel) / 180,
  ((180 - servoMap.zero) * servoMap.travel) / 180,
];
const sailToServo = (a) =>
  Math.min(180, Math.max(0, servoMap.zero + (a * 180) / servoMap.travel));
const servoToSail = (pos) => ((pos - servoMap.zero) * servoMap.travel) / 180;
function makeKnob(el, { label, kind, colour, min = 1, max = 60, onChange }) {
  const NS = "http://www.w3.org/2000/svg";
  const svg = document.createElementNS(NS, "svg");
  svg.setAttribute("viewBox", "-60 -60 120 120");
  svg.setAttribute("role", "slider");
  svg.setAttribute("tabindex", "0");
  svg.setAttribute("aria-label", label);
  const readout = text("span", "");
  readout.className = "knobvalue";
  el.replaceChildren(svg, readout);
  const knob = { value: 0, disabled: false };
  const compass = ["heading", "from", "target"].includes(kind);
  const pt = (bearing, r) => [
    r * Math.sin(bearing * deg),
    -r * Math.cos(bearing * deg),
  ];
  // Value <-> dial bearing, per kind. Sail: the handle marks the way the sail
  // FACES (perpendicular to the crossbar), so square across (0°) points at the
  // bow and the servo's dead zone sits directly behind it.
  const angleOf = (v) =>
    kind === "sail" ? -v : kind === "minutes" ? v * 6 : v;
  const limits = () =>
    kind === "sail" ? sailLimits() : kind === "minutes" ? [min, max] : [0, 359];
  const clampValue = (v) => {
    if (compass) return wrap(v);
    const [lo, hi] = limits();
    return Math.min(hi, Math.max(lo, Math.round(v)));
  };
  const fromBearing = (b, fine) => {
    if (kind === "sail") {
      const step = fine ? 1 : 5;
      const a = ((-b + 540) % 360) - 180;
      const [lo, hi] = sailLimits();
      // In the unreachable arc, snap to the nearer end stop.
      const v =
        a > hi || a < lo ? (Math.abs(a - hi) < Math.abs(a - lo) ? hi : lo) : a;
      return clampValue(Math.round(v / step) * step);
    }
    if (kind === "minutes") {
      let m = Math.round((((b % 360) + 360) % 360) / 6);
      if (m === 0 || m === 60) m = max >= 60 && min > 0 ? 60 : 0;
      return clampValue(m);
    }
    const step = fine ? 1 : 5;
    return wrap(Math.round(b / step) * step);
  };
  const keyStep = (fine) => (kind === "minutes" ? 1 : fine ? 1 : 5);
  const ticks = (n, every) =>
    Array.from({ length: n }, (_, i) => {
      const a = (360 / n) * i;
      const [x1, y1] = pt(a, i % every ? 46 : 42),
        [x2, y2] = pt(a, 50);
      return `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="#9fb5aa" stroke-width="${i % every ? 1 : 2}"/>`;
    }).join("");
  const labels = (items) =>
    items
      .map(([t, a, bold]) => {
        const [x, y] = pt(a, 33);
        return `<text x="${x}" y="${y + 4}" text-anchor="middle" font-size="10" font-weight="${bold ? 700 : 500}" fill="#4d6f73">${t}</text>`;
      })
      .join("");
  const arc = (from, to, r) => {
    const [x1, y1] = pt(from, r),
      [x2, y2] = pt(to, r);
    const large = (((to - from) % 360) + 360) % 360 > 180 ? 1 : 0;
    return `M${x1} ${y1}A${r} ${r} 0 ${large} 1 ${x2} ${y2}`;
  };
  const face = () => {
    if (compass)
      return (
        ticks(24, 6) +
        labels([
          ["N", 0, true],
          ["E", 90],
          ["S", 180],
          ["W", 270],
        ])
      );
    if (kind === "minutes")
      return (
        ticks(60, 5) +
        labels([
          [max >= 60 && min > 0 ? "60" : "0", 0, true],
          ["15", 90],
          ["30", 180],
          ["45", 270],
        ])
      );
    // Sail: greyed arc where the servo cannot reach (behind the bow when
    // servo mid-travel = square across).
    const [lo, hi] = sailLimits();
    return (
      ticks(24, 6) +
      `<path d="${arc(-lo, -hi + 360, 50)}" stroke="#c9d3cc" stroke-width="8" fill="none"/>` +
      labels([["bow", 0, true]])
    );
  };
  const describe = (v) => {
    if (compass) return `${v}° · ${compassName(v)}`;
    if (kind === "minutes") return v === 0 ? "never" : `${v} min`;
    const servo = Math.round(sailToServo(v));
    const side = v === 0 ? "square" : v > 0 ? "anticlockwise" : "clockwise";
    return `${v > 0 ? "+" : ""}${v}° ${side} · servo ${servo}`;
  };
  const draw = () => {
    const v = knob.value;
    const [hx, hy] = pt(angleOf(v), 50);
    let pointer = "";
    if (kind === "heading") {
      const [bx, by] = pt(v, 22),
        [lx, ly] = pt(v - 90, 14),
        [l1x, l1y] = pt(v - 25, 14),
        [l2x, l2y] = pt(v + 25, 14);
      pointer =
        `<circle r="12" fill="#fbfcf7" stroke="${colour}" stroke-width="2.5"/>` +
        `<line x1="${lx}" y1="${ly}" x2="${-lx}" y2="${-ly}" stroke="${colour}" stroke-width="2.5"/>` +
        `<polygon points="${bx},${by} ${l1x},${l1y} ${l2x},${l2y}" fill="${colour}"/>`;
    } else if (kind === "from") {
      const [tx, ty] = pt(v, 40),
        [px, py] = pt(v + 180, 40),
        [ax, ay] = pt(v + 180 - 14, 28),
        [cx, cy] = pt(v + 180 + 14, 28);
      pointer =
        `<line x1="${tx}" y1="${ty}" x2="${px}" y2="${py}" stroke="${colour}" stroke-width="3"/>` +
        `<polygon points="${px},${py} ${ax},${ay} ${cx},${cy}" fill="${colour}"/>`;
    } else if (kind === "target") {
      const [fx, fy] = pt(v, 38);
      pointer =
        `<circle r="4" fill="#2e9a4e"/>` +
        `<line x1="0" y1="0" x2="${fx}" y2="${fy}" stroke="${colour}" stroke-width="2" stroke-dasharray="4 3"/>` +
        `<circle cx="${fx}" cy="${fy}" r="6" fill="none" stroke="${colour}" stroke-width="2.5"/>` +
        `<circle cx="${fx}" cy="${fy}" r="2" fill="${colour}"/>`;
    } else if (kind === "sail") {
      // Bow-up turtle; the sail line turns with the value.
      const a = 90 - v,
        [sx, sy] = pt(a, 40),
        [bx, by] = pt(0, 22),
        [l1x, l1y] = pt(-25, 14),
        [l2x, l2y] = pt(25, 14);
      pointer =
        `<circle r="12" fill="#fbfcf7" stroke="#173d3c" stroke-width="2"/>` +
        `<polygon points="${bx},${by} ${l1x},${l1y} ${l2x},${l2y}" fill="#173d3c"/>` +
        `<line x1="${sx}" y1="${sy}" x2="${-sx}" y2="${-sy}" stroke="${colour}" stroke-width="4" stroke-linecap="round"/>`;
    } else {
      // Minutes: a filled wedge from 0 to the value, like a kitchen timer.
      const a = v * 6;
      const wedge =
        v > 0 && v < 60
          ? `<path d="M0 0L0 -40${arc(0, a, 40).replace(/^M[^A]+/, "")}Z" fill="${colour}" opacity="0.18"/>`
          : v >= 60
            ? `<circle r="40" fill="${colour}" opacity="0.18"/>`
            : "";
      const [tx, ty] = pt(a, 38);
      pointer =
        wedge +
        `<line x1="0" y1="0" x2="${tx}" y2="${ty}" stroke="${colour}" stroke-width="3" stroke-linecap="round"/>` +
        `<circle r="4" fill="${colour}"/>`;
    }
    svg.innerHTML =
      `<circle r="54" fill="#f1f5ef" stroke="#c6d5c9"/>` +
      face() +
      pointer +
      `<circle cx="${hx}" cy="${hy}" r="6" fill="${colour}" stroke="#fff" stroke-width="2"/>`;
    const [lo, hi] = limits();
    svg.setAttribute("aria-valuemin", String(lo));
    svg.setAttribute("aria-valuemax", String(hi));
    svg.setAttribute("aria-valuenow", String(v));
    svg.setAttribute("aria-valuetext", describe(v));
    readout.textContent = describe(v);
    if (kind === "minutes" && v > 0) {
      const secs = document.createElement("small");
      secs.className = "knobsecs";
      secs.textContent = `${(v * 60).toLocaleString("en")} s`;
      readout.append(secs);
    }
  };
  knob.set = (v) => {
    knob.value = clampValue(v);
    draw();
  };
  knob.setDisabled = (d) => {
    knob.disabled = d;
    el.closest(".knobcard")?.classList.toggle("disabled", d);
    svg.setAttribute("aria-disabled", String(d));
  };
  const fromPointer = (e) => {
    const r = svg.getBoundingClientRect();
    const dx = e.clientX - (r.left + r.width / 2),
      dy = e.clientY - (r.top + r.height / 2);
    if (Math.hypot(dx, dy) < 4) return;
    knob.set(fromBearing(Math.atan2(dx, -dy) / deg, e.shiftKey));
    onChange?.(knob.value);
    el.dispatchEvent(new Event("input", { bubbles: true }));
  };
  // Track the drag at window level so it keeps working outside the dial.
  let dragging = false;
  svg.addEventListener("pointerdown", (e) => {
    if (knob.disabled) return;
    dragging = true;
    svg.focus();
    fromPointer(e);
    e.preventDefault();
  });
  window.addEventListener("pointermove", (e) => dragging && fromPointer(e));
  window.addEventListener("pointerup", () => (dragging = false));
  window.addEventListener("pointercancel", () => (dragging = false));
  svg.addEventListener("keydown", (e) => {
    if (knob.disabled) return;
    const step = keyStep(e.shiftKey);
    // For the sail, right = clockwise on the dial = a more negative angle.
    const sign = kind === "sail" ? -1 : 1;
    const d = {
      ArrowRight: sign * step,
      ArrowUp: sign * step,
      ArrowLeft: -sign * step,
      ArrowDown: -sign * step,
    }[e.key];
    if (d === undefined) return;
    e.preventDefault();
    knob.set(knob.value + d);
    onChange?.(knob.value);
    el.dispatchEvent(new Event("input", { bubbles: true }));
  });
  knob.set(kind === "minutes" ? min : 0);
  return knob;
}
const syncSailChange = () => {
  // The change dial matters only if the change happens before the trip ends.
  const t = knobs.timer.value,
    d = tripSeconds() / 60;
  knobs.duration.setDisabled($("sc_voyage").value !== "0");
  knobs.sail1.setDisabled(t === 0 || t >= d);
  $("timer_hint").textContent =
    t === 0
      ? "The sail stays at its start position for the whole trip."
      : t >= d
        ? "This is after the trip ends, so the sail never changes."
        : `The sail moves ${t} min into the trip.`;
};
// Trip length in seconds: the minutes dial, or the Voyage menu when set.
const MAX_VOYAGE_S = 30 * 86400;
function tripSeconds() {
  const v = $("sc_voyage").value;
  if (v === "landfall") return MAX_VOYAGE_S;
  return Number(v) > 0 ? Number(v) : knobs.duration.value * 60;
}
$("sc_voyage").addEventListener("change", () => syncSailChange());
const knobs = {
  heading: makeKnob($("k_heading"), {
    label: "Bow points at start",
    kind: "heading",
    colour: "#173d3c",
  }),
  wind: makeKnob($("k_wind"), {
    label: "Wind from",
    kind: "from",
    colour: "#2f5f8a",
  }),
  current: makeKnob($("k_current"), {
    label: "Current from",
    kind: "from",
    colour: "#2b7a6a",
  }),
  sail0: makeKnob($("k_sail0"), {
    label: "Sail at start",
    kind: "sail",
    colour: "#7a4fa0",
  }),
  timer: makeKnob($("k_timer"), {
    label: "Change sail after, minutes",
    kind: "minutes",
    colour: "#8a5a2b",
    min: 0,
    max: 59,
    onChange: () => syncSailChange(),
  }),
  sail1: makeKnob($("k_sail1"), {
    label: "Change sail to",
    kind: "sail",
    colour: "#7a4fa0",
  }),
  duration: makeKnob($("k_duration"), {
    label: "Trip length, minutes",
    kind: "minutes",
    colour: "#225d49",
    min: 1,
    max: 60,
    onChange: () => syncSailChange(),
  }),
};
function scenarioToForm(sc) {
  knobs.heading.set(sc.heading_deg);
  knobs.wind.set(sc.wind_from_deg);
  $("sc_wind_speed").value = sc.wind_speed_mps;
  knobs.current.set(sc.current_from_deg);
  $("sc_cur_speed").value = sc.current_speed_mps;
  syncPreset("sc_wind_speed");
  syncPreset("sc_cur_speed");
  // The dials hold one sail change; a file with more keeps only the first.
  const [first, change] = sc.servo_schedule;
  knobs.sail0.set(servoToSail(first.servo_pos));
  knobs.timer.set(change ? Math.round(change.t_s / 60) : 0);
  knobs.sail1.set(servoToSail((change ?? first).servo_pos));
  knobs.duration.set(Math.min(60, Math.max(1, Math.round(sc.duration_s / 60))));
  // Over an hour: the nearest Voyage choice.
  const voyage = $("sc_voyage");
  if (sc.until_landfall) voyage.value = "landfall";
  else if (sc.duration_s <= 3600) voyage.value = "0";
  else {
    const opts = [...voyage.options].filter((o) => Number(o.value) > 0);
    voyage.value = opts.reduce((a, o) =>
      Math.abs(Number(o.value) - sc.duration_s) <
      Math.abs(Number(a.value) - sc.duration_s)
        ? o
        : a,
    ).value;
  }
  if (sc.start_time_utc) $("sc_launch_time").value = sc.start_time_utc.slice(0, 16);
  void scenarioPins(sc);
  syncSailChange();
  $("sc_description").textContent = sc.description ?? "";
  refreshTrack();
}
// Launch and destination pins from a scenario. A scenario file without a
// start keeps the current launch. The older bearing + distance destination
// becomes a point destination at the same spot.
async function scenarioPins(sc) {
  if (sc.start_lat != null) await setStart(sc.start_lat, sc.start_lon);
  const stop = !!sc.stop_at_destination;
  if (sc.destination === "gaza_coast")
    setDest({ mode: "gaza_coast", id: "gaza_coast", name: "Gaza coast", lat: null, lon: null });
  else if (sc.destination === "point") {
    const p = geo.data?.destinations.find((p) =>
      sameSpot(p, { lat: sc.destination_lat, lon: sc.destination_lon }),
    );
    setDest({
      mode: "point",
      id: p ? p.id : "pin",
      name: sc.destination_name || p?.name || "Map pin",
      lat: sc.destination_lat,
      lon: sc.destination_lon,
      stop,
    });
  } else if ((sc.destination_distance_m ?? 0) > 0 && sail.start.lat != null) {
    const [lat, lon] = destinationPoint(
      sail.start.lat,
      sail.start.lon,
      sc.destination_bearing_deg ?? 0,
      sc.destination_distance_m,
    );
    setDest({
      mode: "point",
      id: "pin",
      name: `${dist(sc.destination_distance_m)} ${compassName(wrap(sc.destination_bearing_deg ?? 0))} of the launch`,
      lat,
      lon,
      stop,
    });
  } else setDest({ mode: "none", id: "none", name: "", lat: null, lon: null });
  if (sc.arrival_radius_m != null && sail.dest.mode === "point")
    $("destradius").value = +(sc.arrival_radius_m / 1000).toPrecision(3);
  refreshTrack();
}
function formToScenario() {
  const custom = $("scenario").value === CUSTOM;
  const base = custom
    ? {}
    : (sail.scenarios.find((s) => s.id === $("scenario").value) ?? {});
  const num = (id, name) => {
    const v = Number($(id).value);
    if ($(id).value === "" || !Number.isFinite(v))
      throw new Error(name + " must be a number");
    if (id in SPEED_MAX && (v < 0 || v > SPEED_MAX[id]))
      throw new Error(`${name} must be 0 to ${SPEED_MAX[id]} m/s`);
    return v;
  };
  const duration = tripSeconds(),
    change = knobs.timer.value * 60;
  const schedule = [{ t_s: 0, servo_pos: sailToServo(knobs.sail0.value) }];
  if (change > 0 && change < duration)
    schedule.push({ t_s: change, servo_pos: sailToServo(knobs.sail1.value) });
  return {
    schema_version: 1,
    id: base.id ?? "custom",
    name: base.name ?? "Custom",
    description: base.description ?? sail.customFrom ?? "",
    duration_s: duration,
    until_landfall: $("sc_voyage").value === "landfall",
    // Physics step: 1 s on long trips, 0.5 s on short ones. On voyages the
    // engine thins the output itself (at most 20000 samples).
    dt_s: duration > 1200 ? 1 : 0.5,
    geography: "eastern_med",
    ...(sail.start.lat != null
      ? { start_lat: sail.start.lat, start_lon: sail.start.lon }
      : {}),
    heading_deg: knobs.heading.value,
    initial_speed_mps: base.initial_speed_mps ?? 0,
    wind_from_deg: knobs.wind.value,
    wind_speed_mps: num("sc_wind_speed", "Wind speed"),
    current_from_deg: knobs.current.value,
    current_speed_mps: num("sc_cur_speed", "Current speed"),
    ...(launchTimeISO() ? { start_time_utc: launchTimeISO() } : {}),
    ...(sail.dest.mode === "point"
      ? {
          destination: "point",
          destination_lat: sail.dest.lat,
          destination_lon: sail.dest.lon,
          destination_name: sail.dest.name,
          arrival_radius_m: radiusM(),
          stop_at_destination: sail.dest.stop !== false,
        }
      : sail.dest.mode === "gaza_coast"
        ? { destination: "gaza_coast", destination_name: "Gaza coast" }
        : {}),
    servo_schedule: schedule,
  };
}
async function loadScenarios() {
  try {
    const h = await api("hydrodynamics");
    servoMap.travel = h.servo_travel_deg.value;
    servoMap.zero = h.servo_zero_pos.value;
  } catch (e) {
    status("Coefficients: " + e.message, true);
  }
  sail.scenarios = await api("scenarios");
  await loadGeography(sail.start.lat, sail.start.lon);
  const custom = text("option", "Custom (your own settings)");
  custom.value = CUSTOM;
  $("scenario").replaceChildren(
    custom,
    ...sail.scenarios.map((s) => {
      const o = text("option", s.name);
      o.value = s.id;
      return o;
    }),
  );
  // Open on Custom, preset to the default settings below.
  $("scenario").value = CUSTOM;
  scenarioToForm(CUSTOM_DEFAULT);
  sail.customFrom = "";
}
// Choosing a preset loads it; choosing Custom keeps whatever is on the dials.
$("scenario").onchange = () => {
  const sc = sail.scenarios.find((s) => s.id === $("scenario").value);
  if (sc) scenarioToForm(sc);
  else markCustom();
  dropSailRun();
};
function markCustom() {
  const sel = $("scenario");
  if (sel.value !== CUSTOM) {
    const from = sail.scenarios.find((s) => s.id === sel.value);
    sail.customFrom = from
      ? `Your own settings, started from "${from.name}".`
      : "";
    sel.value = CUSTOM;
  }
  $("sc_description").textContent =
    sail.customFrom ||
    "Your own settings. Every dial and field is used as set.";
}
// Any change to a dial or field (but not the scenario menu itself) = Custom:
// the dials beside the map and the timing drawer alike.
const isSetting = (e) =>
  e.target.closest(".knobs") || e.target.id === "sc_launch_time";
for (const box of [$("sailing"), $("journeydrawer")]) {
  box.addEventListener("input", (e) => {
    if (!isSetting(e)) return;
    markCustom();
    dropSailRun();
  });
  box.addEventListener("change", (e) => onSettingChange(e));
}
function onSettingChange(e) {
  if (!isSetting(e)) return;
  // Pull an out-of-range speed back to the nearest end of 0..cap.
  const cap = SPEED_MAX[e.target.id];
  if (cap !== undefined && e.target.value !== "") {
    const v = Number(e.target.value);
    if (Number.isFinite(v) && (v < 0 || v > cap))
      e.target.value = Math.min(cap, Math.max(0, v));
    syncPreset(e.target.id);
  }
  markCustom();
  dropSailRun();
}
$("sailrun").onclick = async () => {
  let scenario;
  try {
    scenario = formToScenario();
  } catch (e) {
    status(e.message, true);
    return;
  }
  if (!floated()) {
    status("Calculate flotation first: a scenario sails from that float pose.", true);
    return;
  }
  state.busy = true;
  updateActions();
  const rev = state.revision;
  try {
    const { job_id } = await api("sail/run", "POST", {
      configuration: state.config,
      scenario,
    });
    status(
      "Building the sailing model (first run ~1 min) and sailing the scenario…",
      false,
      "working",
    );
    let j;
    do {
      await new Promise((r) => setTimeout(r, 1000));
      j = await api("jobs/" + job_id);
    } while (j.status === "running");
    if (j.status === "failed") throw new Error(j.message);
    if (rev !== state.revision) {
      status("Measurements changed during the run. Old result discarded.");
      return;
    }
    showSail(j.result);
    const finished = ["complete", "landfall"].includes(j.result.status);
    status(
      j.result.voyage && finished
        ? `${j.result.voyage.verdict} Uniform wind and current, uncalibrated coefficients: an indicative track only.`
        : finished
          ? "Sailing run complete. Coefficients are uncalibrated: treat speeds and turn rates as indicative."
          : "Run stopped early: " + j.result.message,
      !finished,
      finished ? "done" : "",
    );
  } catch (e) {
    status(e.message, true);
    await recheckModel();
  } finally {
    state.busy = false;
    updateActions();
    void readiness();
  }
};
function showSail(run) {
  sail.run = run;
  view.user = false; // fit the new track
  const n = run.samples.t_s.length;
  $("sailresult").hidden = false;
  $("sailtimebar").hidden = false;
  $("sailtime").max = n - 1;
  $("sailtime").value = n - 1;
  const m = run.model;
  const sails = m.plates.filter((p) => p.medium === "air");
  $("sailwarnings").replaceChildren(
    text(
      "li",
      `Model: ${fmt(m.mass_kg, 2)} kg, sail ${fmt(
        sails.reduce((a, p) => a + p.area_m2, 0),
        3,
      )} m², underwater area ${fmt(m.projected_area_m2.water.head_on, 3)} m² head-on / ${fmt(
        m.projected_area_m2.water.beam,
        3,
      )} m² beam, float pose roll ${fmt(m.equilibrium.roll_deg)}° pitch ${fmt(
        m.equilibrium.pitch_deg,
      )}°.`,
    ),
    ...run.warnings.map((w) => text("li", w)),
  );
  showVerdict(run);
  updateSail();
}
// The verdict (one line, from core/voyage.py) and the voyage card.
function showVerdict(run) {
  const ds = $("destsummary"),
    d = run.destination,
    vy = run.voyage,
    n = run.samples.t_s.length,
    end = run.samples.t_s[n - 1];
  ds.className = "destsummary hasrun";
  const detail = [];
  if (d && !d.arrived)
    detail.push(
      `Closest approach to ${d.name}: ${dist(d.closest_m)} ${after(d.closest_t_s)}.`,
    );
  if (d?.arrived && d.kind !== "gaza_coast" && !run.stopped_at_destination && !run.landfall)
    detail.push(
      `Reached ${d.name} after ${span(d.arrival_t_s)} and sailed on, ending ${dist(d.final_m)} from it.`,
    );
  if (!d) detail.push("No destination was set.");
  const verdict = vy
    ? vy.verdict
    : run.landfall
      ? `Landed near ${run.landfall.near.name} after ${span(run.landfall.t_s)}.`
      : `Run complete: ${span(end)} sailed.`;
  const big = text("span", verdict);
  big.className = "verdict";
  ds.replaceChildren(big, document.createTextNode(detail.join(" ")));
  const good = vy ? ["gaza", "destination"].includes(vy.outcome) : !!d?.arrived;
  ds.classList.add(good ? "arrived" : vy?.outcome === "at_sea" ? "idle" : "landed");
  const card = $("voyagecard");
  card.replaceChildren();
  card.hidden = !vy;
  if (!vy) return;
  const row = (k, v) => card.append(text("dt", k), text("dd", v));
  const near = (p) => (p ? `${p.name}${p.country ? ", " + p.country : ""}` : "");
  row(
    "Launch",
    `${launchName()} · ${latlon(vy.launch.lat, vy.launch.lon)}` +
      (vy.start_time_utc ? ` · ${vy.start_time_utc.replace("T", " ").replace(":00Z", " UTC")}` : ""),
  );
  if (vy.landfall)
    row(
      "Landfall",
      `near ${near(vy.landfall.near)} (${dist(vy.landfall.near.distance_m)} away) · ${latlon(vy.landfall.lat, vy.landfall.lon)}`,
    );
  else
    row(
      "End",
      `still at sea · ${latlon(run.samples.lat[n - 1], run.samples.lon[n - 1])}`,
    );
  row("Duration", span(vy.duration_s));
  row(
    "Distance",
    `${dist(vy.distance_made_good_m)} made good · ${dist(vy.distance_sailed_m)} sailed`,
  );
  row(
    "Closest to Gaza",
    vy.gaza.closest_m <= 0
      ? `reached the Gaza segment after ${span(vy.gaza.closest_t_s)}`
      : `${dist(vy.gaza.closest_m)} ${after(vy.gaza.closest_t_s)}`,
  );
  row(
    `Within ${dist(vy.gaza.time_within_m)} of Gaza`,
    vy.gaza.time_within_s > 0 ? span(vy.gaza.time_within_s) : "never",
  );
  if (d)
    row(
      "Destination",
      d.arrived
        ? `${d.name}: reached after ${span(d.arrival_t_s)}`
        : `${d.name}: not reached (closest ${dist(d.closest_m)})`,
    );
}
$("sailtime").oninput = () => updateSail();
window.addEventListener("resize", () => refreshTrack());
new ResizeObserver(() => refreshTrack()).observe($("track"));
function updateSail() {
  const run = sail.run,
    s = run.samples,
    k = Number($("sailtime").value);
  drawTrack(run, k);
  $("sailreadout").textContent =
    `time ${clock(s.t_s[k])} · heading ${fmt(s.heading_deg[k], 0)}° · ` +
    `over ground ${fmt(s.sog_mps[k], 2)} m/s · through water ${fmt(s.stw_mps[k], 2)} m/s · ` +
    `sail ${fmt(s.sail_deg[k], 0)}° (servo ${fmt(s.servo_cmd[k], 0)}) · ` +
    `apparent wind ${fmt(s.apparent_wind_mps[k], 1)} m/s from ${fmt(s.apparent_wind_from_deg[k], 0)}° off the bow · ` +
    `heel ≈ ${fmt(s.heel_estimate_deg[k])}°` +
    (run.destination
      ? ` · ${dist(run.destination.distance_m[k])} to destination`
      : "") +
    (s.lat?.[k] != null ? ` · ${latlon(s.lat[k], s.lon[k])}` : "");
  // Heading plotted within ±180° of the start heading, so passing north
  // doesn't jump between 0 and 360 (e.g. start 0: 350° plots as −10°).
  const h0 = run.scenario.heading_deg;
  const centred = s.heading_deg.map((h) => h0 + ((h - h0 + 540) % 360) - 180);
  $("sailplots").replaceChildren(
    plot("Speed over ground · m/s", s.t_s, s.sog_mps, k),
    plot(
      h0 === 0 ? "Heading · ° (− = west of north)" : "Heading · ° true",
      s.t_s,
      centred,
      k,
      [h0 - 180, h0 + 180],
    ),
    plot("Sail angle · °", s.t_s, s.sail_deg, k),
  );
}
function plot(title, t, v, k, range) {
  const f = document.createElement("figure");
  const vals = v.filter((x) => x != null);
  let lo = range ? range[0] : Math.min(...vals),
    hi = range ? range[1] : Math.max(...vals);
  if (hi - lo < 1e-9) {
    lo -= 1;
    hi += 1;
  }
  const T = t[t.length - 1] || 1;
  const X = (x) => 5 + (190 * x) / T,
    Y = (y) => 75 - (70 * (y - lo)) / (hi - lo);
  // Break the line where a value is missing or (for heading) wraps around.
  let d = "",
    prev = null;
  v.forEach((y, i) => {
    if (y == null) return (prev = null);
    const jump = range && prev != null && Math.abs(y - prev) > 180;
    d +=
      (prev == null || jump ? "M" : "L") +
      X(t[i]).toFixed(1) +
      " " +
      Y(y).toFixed(1);
    prev = y;
  });
  f.innerHTML =
    `<svg viewBox="0 0 200 80" role="img" aria-label="${title}">` +
    `<path d="${d}" stroke="#315d4c" fill="none" stroke-width="1.5"/>` +
    `<line x1="${X(t[k])}" x2="${X(t[k])}" y1="2" y2="78" stroke="#c9473a" stroke-width="1"/>` +
    `<text x="4" y="10" font-size="8" fill="#617c72">${fmt(hi, 1)}</text>` +
    `<text x="4" y="78" font-size="8" fill="#617c72">${fmt(lo, 1)}</text></svg>`;
  f.prepend(text("figcaption", title));
  return f;
}
function niceStep(span) {
  const p = 10 ** Math.floor(Math.log10(span));
  return [1, 2, 5, 10].map((m) => m * p).find((s) => span / s <= 6);
}
// Size the overhead canvas to its box (crisp on high-DPI screens).
function trackCanvas() {
  const c = $("track"),
    dpr = window.devicePixelRatio || 1,
    W = c.clientWidth,
    H = c.clientHeight;
  c.width = W * dpr;
  c.height = H * dpr;
  const g = c.getContext("2d");
  g.setTransform(dpr, 0, 0, dpr, 0, 0);
  return { g, W, H };
}
// The overhead turtle drawing from sim/turtle_sprite.svg. Its two groups
// become two square images centred on the sail hub (the circle in
// turtle_sail_system), so the sail image can turn on top of the body image.
// In the drawing the bow points up and the sail bar spans port-starboard
// (sail 0°). Until it loads (or if it fails) the plain sprite is drawn.
const turtleArt = { body: null, sail: null };
(async function loadTurtleArt() {
  try {
    const res = await fetch("/turtle_sprite.svg");
    if (!res.ok) return;
    const doc = new DOMParser().parseFromString(
      await res.text(),
      "image/svg+xml",
    );
    const svg = doc.documentElement;
    if (svg.nodeName !== "svg") return;
    // Measure in a hidden live copy: positions in root (viewBox) units.
    const live = document.importNode(svg, true);
    live.setAttribute(
      "style",
      "position:absolute;left:-9999px;top:0;visibility:hidden",
    );
    document.body.append(live);
    const toRoot = live.getScreenCTM().inverse();
    const rootPt = (el, x, y) => {
      const p = live.createSVGPoint();
      p.x = x;
      p.y = y;
      return p.matrixTransform(toRoot.multiply(el.getScreenCTM()));
    };
    const corners = (el) => {
      const b = el.getBBox();
      return [
        [b.x, b.y],
        [b.x + b.width, b.y],
        [b.x, b.y + b.height],
        [b.x + b.width, b.y + b.height],
      ].map(([x, y]) => rootPt(el, x, y));
    };
    const bodyEl = live.querySelector("#turtle_body"),
      sailEl = live.querySelector("#turtle_sail_system");
    const hub =
      sailEl?.querySelector("circle") ?? sailEl?.querySelector("ellipse");
    if (!bodyEl || !sailEl || !hub) {
      live.remove();
      return;
    }
    const c = rootPt(hub, +hub.getAttribute("cx"), +hub.getAttribute("cy"));
    // Radius that holds the body and the sail at any angle (+ stroke room).
    const R =
      Math.max(
        ...[...bodyEl.children, ...sailEl.children]
          .flatMap(corners)
          .map((p) => Math.hypot(p.x - c.x, p.y - c.y)),
      ) + 1;
    live.remove();
    // One standalone SVG per group: same viewBox, everything else stripped.
    const image = (keepId) => {
      const s = svg.cloneNode(true);
      s.querySelectorAll("#turtle_body, #turtle_sail_system").forEach((el) => {
        if (el.id !== keepId) el.remove();
      });
      s.setAttribute("viewBox", `${c.x - R} ${c.y - R} ${2 * R} ${2 * R}`);
      s.setAttribute("width", "512");
      s.setAttribute("height", "512");
      const img = new Image();
      const url = URL.createObjectURL(
        new Blob([new XMLSerializer().serializeToString(s)], {
          type: "image/svg+xml",
        }),
      );
      return new Promise((ok, fail) => {
        img.onload = () => ok(img);
        img.onerror = fail;
        img.src = url;
      });
    };
    const [body, sailImg] = await Promise.all([
      image("turtle_body"),
      image("turtle_sail_system"),
    ]);
    turtleArt.body = body;
    turtleArt.sail = sailImg;
    refreshTrack();
  } catch (e) {
    console.warn("turtle_sprite.svg not used:", e);
  }
})();
// A turtle seen from above, the body turned to the heading and the sail
// system turned on top of it. At sail 0° the sail spans port-starboard
// (heading − 90°); + sail angle turns it counter-clockwise seen from above.
// r sets the size: the drawing is about 4r across. weight is the line width
// of the plain fallback sprite.
function drawTurtleSprite(g, x, y, r, headingDeg, sailDeg, weight) {
  if (turtleArt.body && turtleArt.sail) {
    const side = 4 * r;
    const layer = (img, turnDeg) => {
      g.save();
      g.translate(x, y);
      g.rotate(turnDeg * deg);
      g.drawImage(img, -side / 2, -side / 2, side, side);
      g.restore();
    };
    layer(turtleArt.body, headingDeg);
    layer(turtleArt.sail, headingDeg - sailDeg);
    return;
  }
  const at = (b, d) => [x + d * Math.sin(b * deg), y - d * Math.cos(b * deg)];
  const sb = headingDeg - 90 - sailDeg;
  g.lineWidth = weight;
  g.strokeStyle = "#173d3c";
  g.fillStyle = "rgba(251,252,247,0.9)";
  g.beginPath();
  g.arc(x, y, r, 0, 2 * Math.PI);
  g.fill();
  g.stroke();
  g.lineWidth = weight + 1;
  g.beginPath();
  g.moveTo(...at(sb + 180, 1.5 * r));
  g.lineTo(...at(sb, 1.5 * r));
  g.stroke();
  g.fillStyle = "#173d3c";
  g.beginPath();
  g.moveTo(...at(headingDeg, 1.9 * r));
  g.lineTo(...at(headingDeg - 28, 0.95 * r));
  g.lineTo(...at(headingDeg + 28, 0.95 * r));
  g.closePath();
  g.fill();
}
function drawCompassRose(g, rx, ry) {
  g.fillStyle = "rgba(251,252,247,0.85)";
  g.strokeStyle = "#9fb5aa";
  g.lineWidth = 1;
  g.beginPath();
  g.arc(rx, ry, 20, 0, 2 * Math.PI);
  g.fill();
  g.stroke();
  g.fillStyle = "#c9473a";
  g.beginPath();
  g.moveTo(rx, ry - 15);
  g.lineTo(rx - 4, ry);
  g.lineTo(rx + 4, ry);
  g.closePath();
  g.fill();
  g.fillStyle = "#9fb5aa";
  g.beginPath();
  g.moveTo(rx, ry + 15);
  g.lineTo(rx - 4, ry);
  g.lineTo(rx + 4, ry);
  g.closePath();
  g.fill();
  g.font = "bold 10px Mulish, sans-serif";
  g.textAlign = "center";
  g.fillStyle = "#173d3c";
  g.fillText("N", rx, ry - 23);
  g.font = "9px Mulish, sans-serif";
  g.fillStyle = "#4d6f73";
  g.fillText("E", rx + 27, ry + 3);
  g.fillText("S", rx, ry + 31);
  g.fillText("W", rx - 27, ry + 3);
  g.textAlign = "left";
}
// Short labelled arrow pointing the way the wind/current flows.
function drawFlowArrow(g, x, y, bearing, colour, label) {
  const b = bearing * deg,
    dx = Math.sin(b),
    dy = -Math.cos(b);
  g.strokeStyle = g.fillStyle = colour;
  g.lineWidth = 2;
  g.beginPath();
  g.moveTo(x - 16 * dx, y - 16 * dy);
  g.lineTo(x + 16 * dx, y + 16 * dy);
  g.stroke();
  g.beginPath();
  g.moveTo(x + 16 * dx, y + 16 * dy);
  g.lineTo(x + 8 * dx - 5 * dy, y + 8 * dy + 5 * dx);
  g.lineTo(x + 8 * dx + 5 * dy, y + 8 * dy - 5 * dx);
  g.fill();
  g.font = "11px Mulish, sans-serif";
  g.fillText(label, x + 24, y + 4);
}
// A run that no longer matches the dials or measurements is dropped, and the
// overhead view goes back to previewing the dials.
function dropSailRun() {
  sail.run = null;
  $("sailresult").hidden = true;
  $("sailtimebar").hidden = true;
  $("voyagecard").hidden = true;
  $("destsummary").className = "destsummary idle";
  $("destsummary").textContent = idleSummary();
  refreshTrack();
}
function refreshTrack() {
  if (sail.run) updateSail();
  else drawPreview();
}
// Before a run: the turtle in the middle, bow and sail from the dials, with
// the wind and current arrows flowing in toward it.
function drawPreview() {
  if (!knobs?.heading) return;
  const { g, W, H } = trackCanvas();
  if (!W || !H) return;
  // The map under the preview: whole sea until zoomed, start at 0,0.
  const v = mapView(W, H, null, [0, 0]);
  drawGrid(g, v, W, H);
  drawMap(g, v, W, H);
  drawGaza(g, v, sail.dest.mode === "gaza_coast");
  syncZoomButtons(W, H);
  // A smaller turtle on a wide map, where it is only a marker.
  const [cx, cy] = v.P(0, 0),
    r = Math.min(W, H) / v.scale < 5000 ? 24 : 14;
  // Destination: dashed amber line from the launch to the pin.
  if (sail.dest.mode === "point") {
    const [dx, dy] = v.P(...here(sail.dest.lat, sail.dest.lon));
    g.strokeStyle = "#b07a12";
    g.lineWidth = 2;
    g.setLineDash([5, 4]);
    g.beginPath();
    g.moveTo(cx, cy);
    g.lineTo(dx, dy);
    g.stroke();
    g.setLineDash([]);
    drawDestPin(g, v, radiusM());
  }
  // Launch: a green ring under the turtle.
  g.strokeStyle = "#2e9a4e";
  g.lineWidth = 3;
  g.beginPath();
  g.arc(cx, cy, r * 1.9, 0, 2 * Math.PI);
  g.stroke();
  const gridStep = Math.min(W, H) / v.scale;
  const speed = (id) => {
    const v = Number($(id).value);
    return Number.isFinite(v) ? v : 0;
  };
  const wind = { from: knobs.wind.value, v: speed("sc_wind_speed") },
    cur = { from: knobs.current.value, v: speed("sc_cur_speed") };
  // Room for the arrows: up to the nearest edge from the turtle (which sits
  // off-centre on the whole-sea map), but never squeezed below 110 px.
  const reach = Math.max(110, Math.min(cx, W - cx, cy, H - cy) - 14);
  // Arrow from the upwind (up-current) side toward the turtle. Its length
  // grows with the square root of speed (so light winds stay visible under
  // the 30 m/s cap): full length (to the edge of the view) at the cap.
  const inflow = (from, colour, side, frac, label) => {
    const b = from * deg,
      ux = Math.sin(b),
      uy = -Math.cos(b),
      px = -uy * side,
      py = ux * side;
    const start = r * 2.4,
      // Full length stops short of the view's edge, leaving room for the
      // label and the caption line at the bottom.
      len = Math.max(16, Math.min(1, frac) * (reach - 22 - start));
    const tail = [cx + ux * (start + len) + px, cy + uy * (start + len) + py],
      head = [cx + ux * start + px, cy + uy * start + py];
    // Same weight and head as the old corner key arrows: 2 px line, head
    // 8 px long and 10 px wide.
    g.strokeStyle = g.fillStyle = colour;
    g.lineWidth = 2;
    g.beginPath();
    g.moveTo(...tail);
    g.lineTo(head[0] + ux * 8, head[1] + uy * 8);
    g.stroke();
    g.beginPath();
    g.moveTo(...head);
    g.lineTo(head[0] + ux * 8 - uy * 5, head[1] + uy * 8 + ux * 5);
    g.lineTo(head[0] + ux * 8 + uy * 5, head[1] + uy * 8 - ux * 5);
    g.closePath();
    g.fill();
    g.font = "600 11px Mulish, sans-serif";
    // Label just beyond the tail, kept inside the canvas and clear of the
    // caption line at the bottom.
    const half = g.measureText(label).width / 2 + 4;
    let lx = tail[0] + ux * 14,
      ly = tail[1] + uy * 14;
    if (side) {
      // Side by side with the other arrow: beside the tail, on this arrow's
      // outer side, so neither label crosses the other arrow.
      const ox = px / Math.abs(side),
        oy = py / Math.abs(side);
      lx = tail[0] + ox * (Math.abs(ox) * half + Math.abs(oy) * 8 + 4);
      ly = tail[1] + oy * (Math.abs(ox) * 8 + Math.abs(oy) * 10 + 2);
      ly = Math.min(H - 30, Math.max(14, ly));
    } else if (ly > H - 30 || ly < 14) {
      // No room beyond the tail: beside it, on the arrow's outer side.
      const out = px > 0 ? 1 : px < 0 ? -1 : 1;
      lx = tail[0] + out * (half + 6);
      ly = Math.min(H - 30, Math.max(14, tail[1] - uy * 10));
    }
    lx = Math.min(W - half, Math.max(half, lx));
    g.textAlign = "center";
    g.textBaseline = "middle";
    g.fillText(label, lx, ly);
    g.textAlign = "left";
    g.textBaseline = "alphabetic";
  };
  // Side-by-side when wind and current come from about the same way.
  const close = Math.abs(((wind.from - cur.from + 540) % 360) - 180) < 25;
  if (wind.v > 0)
    inflow(
      wind.from,
      "#2f5f8a",
      close && cur.v > 0 ? -8 : 0,
      Math.sqrt(wind.v / SPEED_MAX.sc_wind_speed),
      `wind ${wind.v} m/s`,
    );
  if (cur.v > 0)
    inflow(
      cur.from,
      "#2b7a6a",
      close && wind.v > 0 ? 8 : 0,
      Math.sqrt(cur.v / SPEED_MAX.sc_cur_speed),
      `current ${cur.v} m/s`,
    );
  drawTurtleSprite(g, cx, cy, r, knobs.heading.value, knobs.sail0.value, 2.5);
  drawCompassRose(g, W - 42, 32);
  g.font = "11px Mulish, sans-serif";
  g.fillStyle = "#4d6f73";
  g.fillText(
    `Preview: bow ${knobs.heading.value}°, sail at start ${knobs.sail0.value > 0 ? "+" : ""}${knobs.sail0.value}°. Not run yet.`,
    10,
    H - 10,
  );
  if (geo.data)
    g.fillText(
      `grid ${dist(niceStep(gridStep))} · ` +
        `Launch ${launchName()} · ${latlon(sail.start.lat, sail.start.lon)}`,
      10,
      H - 26,
    );
}
function drawTrack(run, k) {
  const { g, W, H } = trackCanvas();
  const s = run.samples,
    sc = run.scenario;
  const dest = run.destination;
  const xs = [0, ...s.x_m],
    ys = [0, ...s.y_m];
  if (dest?.x_m != null) {
    xs.push(dest.x_m - dest.arrival_radius_m, dest.x_m + dest.arrival_radius_m);
    ys.push(dest.y_m - dest.arrival_radius_m, dest.y_m + dest.arrival_radius_m);
  }
  // Math.min(...array) overflows the stack past ~100k values; a loop doesn't.
  let x0 = Infinity,
    x1 = -Infinity,
    y0 = Infinity,
    y1 = -Infinity;
  for (let i = 0; i < xs.length; i++) {
    x0 = Math.min(x0, xs[i]);
    x1 = Math.max(x1, xs[i]);
    y0 = Math.min(y0, ys[i]);
    y1 = Math.max(y1, ys[i]);
  }
  const extent = Math.max(x1 - x0, y1 - y0, 2);
  const margin = 40;
  // Auto view: fitted to the track (and destination), as before the map.
  const fit = {
    scale: Math.min((W - 2 * margin) / extent, (H - 2 * margin) / extent),
    mx: (x0 + x1) / 2,
    my: (y0 + y1) / 2,
  };
  const v = mapView(W, H, fit, [s.x_m[k], s.y_m[k]]);
  const { P, scale } = v;
  const step = drawGrid(g, v, W, H);
  drawMap(g, v, W, H);
  drawGaza(g, v, dest?.kind === "gaza_coast");
  syncZoomButtons(W, H);
  g.font = "11px Mulish, sans-serif";
  g.fillStyle = "#4d6f73";
  g.fillText(`grid ${dist(step)} · north up`, 8, H - 8);
  // Destination: amber ring = arrival radius, with a pin for a named point.
  const AMBER = "#b07a12";
  if (dest?.x_m != null) {
    const [dx, dy] = P(dest.x_m, dest.y_m);
    g.strokeStyle = AMBER;
    g.fillStyle = "rgba(176,122,18,0.12)";
    g.lineWidth = 2;
    g.setLineDash([5, 4]);
    g.beginPath();
    g.arc(dx, dy, Math.max(dest.arrival_radius_m * scale, 8), 0, 2 * Math.PI);
    g.fill();
    g.stroke();
    g.setLineDash([]);
    g.fillStyle = AMBER;
    g.beginPath();
    g.arc(dx, dy, 3, 0, 2 * Math.PI);
    g.fill();
    if (dest.kind === "point") drawPin(g, dx, dy, AMBER, dest.name);
  }
  // Track, darkening with time. Long voyages are drawn from at most ~4000
  // points (every stride-th sample, plus the last); the record keeps them all.
  const n = s.t_s.length;
  const stride = Math.max(1, Math.ceil(n / 4000));
  g.lineWidth = 2.5;
  for (let j = stride; j < n - 1 + stride; j += stride) {
    const i = Math.min(j, n - 1),
      h = j - stride;
    const f = i / n;
    g.strokeStyle = `rgb(${Math.round(150 - 127 * f)},${Math.round(190 - 129 * f)},${Math.round(175 - 115 * f)})`;
    g.beginPath();
    g.moveTo(...P(s.x_m[h], s.y_m[h]));
    g.lineTo(...P(s.x_m[i], s.y_m[i]));
    g.stroke();
  }
  // Where it first entered the arrival circle.
  // (Skipped when the trip ended there: the turtle itself marks it.)
  if (dest?.arrived && !run.stopped_at_destination) {
    const i = s.t_s.indexOf(dest.arrival_t_s);
    const [ax, ay] = P(s.x_m[i], s.y_m[i]);
    g.fillStyle = AMBER;
    g.strokeStyle = "#fff";
    g.lineWidth = 2;
    g.beginPath();
    g.arc(ax, ay, 5, 0, 2 * Math.PI);
    g.fill();
    g.stroke();
    g.font = "600 11px Mulish, sans-serif";
    g.fillText(`arrived ${clock(dest.arrival_t_s)}`, ax + 9, ay + 4);
    g.font = "11px Mulish, sans-serif";
  }
  const turtle = (...args) => drawTurtleSprite(g, ...args);
  const dot = (x, y, colour) => {
    g.fillStyle = colour;
    g.strokeStyle = "#ffffff";
    g.lineWidth = 2;
    g.beginPath();
    g.arc(x, y, 6, 0, 2 * Math.PI);
    g.fill();
    g.stroke();
  };
  // Small turtles along the track show how the sail was set.
  const every = Math.max(1, Math.round(n / 12));
  for (let i = every; i < n - every / 2; i += every)
    turtle(...P(s.x_m[i], s.y_m[i]), 4, s.heading_deg[i], s.sail_deg[i], 1);
  dot(...P(0, 0), "#2e9a4e");
  dot(...P(s.x_m[n - 1], s.y_m[n - 1]), "#c9473a");
  // Landfall: the trip ended on the coast.
  if (run.landfall) {
    const [lx, ly] = P(run.landfall.x_m, run.landfall.y_m);
    g.font = "600 11px Mulish, sans-serif";
    const label = `landfall near ${run.landfall.near.name} · ${clock(run.landfall.t_s)}`;
    const w = g.measureText(label).width;
    const tx = lx + 10 + w > W - 4 ? lx - 10 - w : lx + 10;
    g.fillStyle = "rgba(251,252,247,0.85)";
    g.fillRect(tx - 3, ly - 20, w + 6, 16);
    g.fillStyle = "#8c2f25";
    g.fillText(label, tx, ly - 8);
    g.font = "11px Mulish, sans-serif";
  }
  // The turtle at the slider's time.
  turtle(...P(s.x_m[k], s.y_m[k]), 9, s.heading_deg[k], s.sail_deg[k], 2);
  drawCompassRose(g, W - 42, 32);
  // Key, bottom right; wraps to a second row on narrow screens.
  g.font = "11px Mulish, sans-serif";
  g.textAlign = "right";
  let kx = W - 10,
    ky = H - 8;
  const key = (label, draw) => {
    const need = g.measureText(label).width + 34;
    if (kx - need < W * 0.3 && kx < W - 10) {
      kx = W - 10;
      ky -= 20;
    }
    g.fillStyle = "#4d6f73";
    g.fillText(label, kx, ky);
    kx -= g.measureText(label).width + 12;
    draw(kx, ky - 4);
    kx -= 22;
  };
  key(
    turtleArt.body
      ? "turtle from above (long bar = sail)"
      : "turtle (arrow = bow, line = sail)",
    (x, y) => turtle(x, y, 5, 0, 0, 1),
  );
  if (dest)
    key("destination", (x, y) => {
      g.strokeStyle = AMBER;
      g.lineWidth = 2;
      g.setLineDash([3, 2]);
      g.beginPath();
      g.arc(x, y, 6, 0, 2 * Math.PI);
      g.stroke();
      g.setLineDash([]);
    });
  key("end", (x, y) => dot(x, y, "#c9473a"));
  key("start", (x, y) => dot(x, y, "#2e9a4e"));
  g.textAlign = "left";
  const arrow = (...args) => drawFlowArrow(g, ...args);
  if (sc.wind_speed_mps > 0)
    arrow(
      26,
      26,
      sc.wind_from_deg + 180,
      "#2f5f8a",
      `wind ${sc.wind_speed_mps} m/s from ${sc.wind_from_deg}° (${compassName(sc.wind_from_deg)})`,
    );
  if (sc.current_speed_mps > 0)
    arrow(
      26,
      62,
      sc.current_from_deg + 180,
      "#2b7a6a",
      `current ${sc.current_speed_mps} m/s from ${sc.current_from_deg}° (${compassName(sc.current_from_deg)})`,
    );
}
loadScenarios().catch((e) => status("Scenarios: " + e.message, true));

// ---- Measurement guide modal ------------------------------------------------
// docs/buoyancy_measurements.md is served as text/plain at /measurement-guide.
// A small Markdown subset (headings, paragraphs, lists, tables, bold, code,
// links) is rendered here: no external library, so it still works offline.
// Everything is HTML-escaped before inline markup is applied.
const escapeHtml = (s) =>
  s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
function mdInline(s) {
  const code = [];
  s = escapeHtml(s).replace(/`([^`]+)`/g, (_, c) => {
    code.push(c);
    return `\u0000${code.length - 1}\u0000`;
  });
  s = s
    .replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>")
    .replace(
      /\[([^\]]+)\]\(([^)\s]+)\)/g,
      (_, t, u) =>
        /^https?:\/\//.test(u)
          ? `<a href="${u}" target="_blank" rel="noopener">${t}</a>`
          : t,
    )
    .replace(
      /(^|[\s(])(https?:\/\/[^\s)<]+)/g,
      '$1<a href="$2" target="_blank" rel="noopener">$2</a>',
    );
  return s.replace(/\u0000(\d+)\u0000/g, (_, i) => `<code>${code[i]}</code>`);
}
function renderMarkdown(src) {
  const lines = src.replace(/\r/g, "").split("\n");
  const out = [];
  let i = 0;
  const isTable = (l) => /^\s*\|.*\|\s*$/.test(l);
  const isItem = (l) => /^\s*[-*]\s+/.test(l);
  const cells = (l) =>
    l.trim().replace(/^\||\|$/g, "").split("|").map((c) => mdInline(c.trim()));
  while (i < lines.length) {
    const line = lines[i];
    if (!line.trim()) {
      i++;
      continue;
    }
    const h = /^(#{1,4})\s+(.*)$/.exec(line);
    if (h) {
      // The dialog title is the h2; shift document levels down one.
      const n = Math.min(h[1].length + 1, 5);
      out.push(`<h${n}>${mdInline(h[2])}</h${n}>`);
      i++;
    } else if (isTable(line)) {
      const rows = [];
      while (i < lines.length && isTable(lines[i])) rows.push(lines[i++]);
      const body = rows.filter((r, k) => !(k === 1 && /^[\s|:-]+$/.test(r)));
      const [head, ...rest] = body;
      out.push(
        '<div class="guidetable"><table><thead><tr>' +
          cells(head).map((c) => `<th>${c}</th>`).join("") +
          "</tr></thead><tbody>" +
          rest
            .map(
              (r) =>
                "<tr>" + cells(r).map((c) => `<td>${c}</td>`).join("") + "</tr>",
            )
            .join("") +
          "</tbody></table></div>",
      );
    } else if (isItem(line)) {
      const items = [];
      while (i < lines.length && (isItem(lines[i]) || /^\s{2,}\S/.test(lines[i]))) {
        if (isItem(lines[i])) items.push(lines[i].replace(/^\s*[-*]\s+/, ""));
        else items[items.length - 1] += " " + lines[i].trim();
        i++;
      }
      out.push("<ul>" + items.map((t) => `<li>${mdInline(t)}</li>`).join("") + "</ul>");
    } else {
      const para = [];
      while (
        i < lines.length &&
        lines[i].trim() &&
        !/^#{1,4}\s/.test(lines[i]) &&
        !isTable(lines[i]) &&
        !isItem(lines[i])
      )
        para.push(lines[i++].trim());
      out.push(`<p>${mdInline(para.join(" "))}</p>`);
    }
  }
  return out.join("\n");
}
let guideLoaded = false;
$("guidelink").onclick = async (ev) => {
  ev.preventDefault();
  const dlg = $("guidedialog");
  dlg.showModal();
  if (guideLoaded) return;
  const body = $("guidebody");
  body.replaceChildren(text("p", "Loading the guide…"));
  try {
    const r = await fetch("/measurement-guide", { cache: "no-cache" });
    if (!r.ok) throw new Error("HTTP " + r.status);
    let md = await r.text();
    // The first "# Title" duplicates the dialog heading.
    md = md.replace(/^#\s+.*\n/, "");
    body.innerHTML = renderMarkdown(md);
    body.scrollTop = 0;
    guideLoaded = true;
  } catch (e) {
    body.replaceChildren(text("p", "Could not load the guide: " + e.message));
  }
};
$("guideclose").onclick = () => $("guidedialog").close();
// Click on the backdrop (outside the panel) closes it; Escape is native.
$("guidedialog").addEventListener("click", (ev) => {
  if (ev.target === ev.currentTarget) ev.currentTarget.close();
});

// ---- Self-righting check ----------------------------------------------------
// The server (turtle_sim/core/righting.py) tips the turtle to ~600 body "up"
// directions, floats it at each, and records the energy m g (zG - zB). The
// turtle always turns downhill, so every low point is a pose it can rest in.
// Gated on a successful flotation calculation, like Run Scenario; any
// measurement change drops the result (clearResult -> dropRighting).
function dropRighting() {
  state.righting = null;
  $("rightingresult").hidden = true;
}
$("rightrun").onclick = async () => {
  if (!floated()) {
    status("Calculate flotation first.", true);
    return;
  }
  state.busy = true;
  updateActions();
  const rev = state.revision;
  try {
    const { job_id } = await api("righting", "POST", state.config);
    status(
      "Tipping the turtle to every orientation. This takes a few minutes…",
      false,
      "working",
    );
    let j;
    do {
      await new Promise((r) => setTimeout(r, 1500));
      j = await api("jobs/" + job_id);
    } while (j.status === "running");
    if (j.status === "failed") throw new Error(j.message);
    if (rev !== state.revision) {
      status("Measurements changed during the check. Old result discarded.");
      return;
    }
    showRighting(j.result);
    status(
      j.result.verdict === "self_rights"
        ? "Self-righting check complete: it rights itself from every orientation (calm water)."
        : "Self-righting check complete: it can come to rest tipped. See the self-righting panel.",
      false,
      "done",
    );
  } catch (e) {
    status(e.message, true);
    await recheckModel();
  } finally {
    state.busy = false;
    updateActions();
    void readiness();
  }
};
// Map position of a body up direction u: distance from the centre = tilt
// (0 upright .. 180 upside down); direction = the body side that went down,
// drawn as seen from above with the bow at the top (port left, starboard right).
function rightingXY(u, R) {
  const tilt = Math.acos(Math.max(-1, Math.min(1, u[2])));
  const h = Math.hypot(u[0], u[1]) || 1;
  const r = (tilt / Math.PI) * R;
  return [(u[1] / h) * r, (u[0] / h) * r]; // down = -u: bow down -> top, port down -> left
}
function rightingFromXY(x, y, R) {
  const r = Math.hypot(x, y);
  if (r > R) return null;
  const tilt = (r / R) * Math.PI;
  const s = Math.sin(tilt);
  return r < 1e-9 ? [0, 0, 1] : [(y / r) * s, (x / r) * s, Math.cos(tilt)];
}
// Sequential one-hue ramp (light = low energy, dark = high).
const RIGHTING_RAMP = [
  "#cde2fb", "#b7d3f6", "#9ec5f4", "#86b6ef", "#6da7ec", "#5598e7", "#3987e5",
  "#2a78d6", "#256abf", "#1c5cab", "#184f95", "#104281", "#0d366b",
];
function poseWords(p) {
  const d = p.description;
  return `${d[0].toUpperCase()}${d.slice(1)} · tilted ${Math.round(p.tilt_deg)}°`;
}
function showRighting(r) {
  state.righting = r;
  $("rightingresult").hidden = false;
  const v = $("rightingverdict");
  const traps = r.traps.length;
  v.className = "rightingverdict" + (r.verdict === "self_rights" ? " ok" : "");
  v.textContent =
    r.verdict === "self_rights"
      ? "✓ Rights itself from every orientation: upright is its only resting pose."
      : r.verdict === "tipped"
        ? "✕ It has no upright resting pose: it settles tilted even in calm water."
        : `✕ Can get stuck: ${traps} resting pose${traps === 1 ? "" : "s"} besides upright.`;
  // Pose list: upright first (if it is a resting pose), then the traps.
  const list = $("rightingposes");
  list.replaceChildren();
  const weight = r.mass_kg * 9.80665;
  let n = 0;
  for (const p of r.poses) {
    const li = document.createElement("li");
    const mark = text("span", p.tilt_deg < 15 ? "✓" : String(++n));
    mark.className = "mark" + (p.tilt_deg < 15 ? " good" : "");
    const body = document.createElement("div");
    body.append(text("strong", p.tilt_deg < 15 ? "Upright" : poseWords(p)));
    const note =
      p.tilt_deg < 15
        ? p.lowest
          ? "Its lowest-energy pose."
          : `Resting pose, ${p.energy_above_lowest_j.toFixed(2)} J above the lowest.`
        : p.escape_j == null
          ? "Its lowest-energy pose: it would settle here."
          : `Needs ${p.escape_j.toFixed(2)} J to roll out (like lifting the turtle ${((p.escape_j / weight) * 1000).toFixed(1)} mm). A wave can knock it out; calm water will not.`;
    body.append(text("small", note));
    li.append(mark, body);
    list.append(li);
  }
  $("rightingwarnings").replaceChildren(
    ...r.warnings.map((w) => text("li", w)),
  );
  drawRightingMap();
}
function drawRightingMap() {
  const r = state.righting;
  if (!r) return;
  const canvas = $("rightingmap");
  const dpr = window.devicePixelRatio || 1;
  const css = canvas.clientWidth || 300;
  canvas.width = css * dpr;
  canvas.height = css * dpr;
  const g = canvas.getContext("2d");
  g.setTransform(dpr, 0, 0, dpr, 0, 0);
  g.clearRect(0, 0, css, css);
  const c = css / 2,
    R = c - 26;
  const pts = r.points; // [ux, uy, uz, energy above lowest]
  const emax = Math.max(...pts.map((p) => p[3])) || 1;
  // Raster: each pixel takes the energy of the nearest sampled orientation,
  // clipped to the disc so the edge stays round.
  g.save();
  g.beginPath();
  g.arc(c, c, R, 0, 2 * Math.PI);
  g.clip();
  const step = 2;
  for (let py = -R; py <= R; py += step)
    for (let px = -R; px <= R; px += step) {
      const u = rightingFromXY(px, py, R);
      if (!u) continue;
      let best = -2,
        e = 0;
      for (const p of pts) {
        const d = p[0] * u[0] + p[1] * u[1] + p[2] * u[2];
        if (d > best) {
          best = d;
          e = p[3];
        }
      }
      g.fillStyle =
        RIGHTING_RAMP[
          Math.min(
            RIGHTING_RAMP.length - 1,
            Math.floor((e / emax) * RIGHTING_RAMP.length),
          )
        ];
      g.fillRect(c + px - step / 2, c + py - step / 2, step + 0.5, step + 0.5);
    }
  g.restore();
  // Tilt rings and side labels (recessive).
  g.strokeStyle = "rgba(255,255,255,0.55)";
  g.lineWidth = 1;
  g.font = "10px Mulish, sans-serif";
  g.fillStyle = "#456555";
  g.textAlign = "center";
  for (const deg of [45, 90, 135, 180]) {
    g.beginPath();
    g.arc(c, c, (deg / 180) * R, 0, 2 * Math.PI);
    g.stroke();
  }
  g.fillText("90°", c + 4, c - R / 2 - 3);
  g.fillText("bow down", c, 12);
  g.fillText("stern down", c, css - 4);
  g.save();
  g.translate(10, c);
  g.rotate(-Math.PI / 2);
  g.fillText("port down", 0, 0);
  g.restore();
  g.save();
  g.translate(css - 10, c);
  g.rotate(Math.PI / 2);
  g.fillText("starboard down", 0, 0);
  g.restore();
  // Resting poses: green check = upright, numbered red = traps.
  let n = 0;
  for (const p of r.poses) {
    const good = p.tilt_deg < 15;
    const [x, y] = rightingXY(p.up_body, R);
    g.beginPath();
    g.arc(c + x, c + y, 9, 0, 2 * Math.PI);
    g.fillStyle = good ? "#2e9a4e" : "#c0392b";
    g.fill();
    g.lineWidth = 2;
    g.strokeStyle = "#fff";
    g.stroke();
    g.fillStyle = "#fff";
    g.font = "bold 10px Mulish, sans-serif";
    g.fillText(good ? "✓" : String(++n), c + x, c + y + 3.5);
  }
  canvas._righting = { c, R, css };
}
$("rightingmap").addEventListener("mousemove", (ev) => {
  const r = state.righting,
    canvas = $("rightingmap"),
    geo = canvas._righting,
    tip = $("rightingtip");
  if (!r || !geo) return;
  const box = canvas.getBoundingClientRect();
  const x = ev.clientX - box.left - geo.c,
    y = ev.clientY - box.top - geo.c;
  const u = rightingFromXY(x, y, geo.R);
  if (!u) {
    tip.hidden = true;
    return;
  }
  let best = -2,
    hit = null;
  for (const p of r.points) {
    const d = p[0] * u[0] + p[1] * u[1] + p[2] * u[2];
    if (d > best) {
      best = d;
      hit = p;
    }
  }
  const tilt = (Math.acos(Math.max(-1, Math.min(1, u[2]))) * 180) / Math.PI;
  const side =
    tilt < 8
      ? "upright"
      : tilt > 172
        ? "upside down"
        : Math.abs(u[0]) >= Math.abs(u[1])
          ? u[0] < 0
            ? "bow down"
            : "stern down"
          : u[1] < 0
            ? "port side down"
            : "starboard side down";
  tip.innerHTML = "";
  tip.append(
    text("div", `Tilted ${Math.round(tilt)}° · ${side}`),
    text("div", `Energy +${hit[3].toFixed(2)} J above the lowest pose`),
  );
  tip.style.left = ev.clientX - box.left + "px";
  tip.style.top = ev.clientY - box.top + "px";
  tip.hidden = false;
});
$("rightingmap").addEventListener("mouseleave", () => {
  $("rightingtip").hidden = true;
});
window.addEventListener("resize", () => drawRightingMap());
