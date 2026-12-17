// Two minutes, seven slides. What to say is in notes.md.
#import "@preview/fletcher:0.5.8": diagram, edge, node
#import "@preview/lilaq:0.5.0" as lq

// The look follows the talk in ../taiwan-seminar (Metropolis in TU blue).
#let accent = rgb("0070af")
#let ink = rgb("23373b")
#let built = rgb("2E7D32")
#let missing = rgb("B0533A")
#let planned = rgb("9A6F00")
#let quiet = luma(90)

#let side = 1.8cm
#let top-margin = 3.1cm

#set document(title: "Towards unattended CuOx tips", author: "Martin Kronberger")
#set page(
  width: 33.867cm,
  height: 19.05cm,
  margin: (x: side, top: top-margin, bottom: 1.5cm),
  fill: white,
  footer: context {
    let (now, last) = (counter(page).get().first(), counter(page).at(<last>).first())
    set text(15pt, fill: ink)
    align(right)[#now / #last]
    place(bottom + left, dx: -side, dy: -1.5pt, line(length: 33.867cm, stroke: 3pt + accent.lighten(70%)))
    place(bottom + left, dx: -side, dy: -1.5pt, line(length: 33.867cm * now / last, stroke: 3pt + accent))
  },
)
#set text(font: "Source Serif Pro", size: 23pt, fill: ink, lang: "en")
#set par(leading: 0.6em)
#set list(marker: text(accent)[•], spacing: 0.9em)
// Bold is blue, unless the text already has a colour of its own.
#show strong: it => context if text.fill == ink { text(accent, it) } else { it }
// The title bar, with the TU signet at its right end.
#show heading: it => place(top + left, dx: -side, dy: -top-margin, block(
  width: 33.867cm,
  height: 2.1cm,
  fill: accent,
  inset: (left: side, right: 0.5cm),
  grid(
    columns: (1fr, auto),
    rows: 100%,
    align: horizon,
    text(30pt, fill: white, weight: "medium", it.body),
    image("assets/tu-signet-white.png", height: 1.6cm),
  ),
))
// The oxygen-terminated copper tip, as Mönig et al. and Hütner et al. name it.
#let cuox = [CuO#sub[x]]
#let caption(body) = text(15pt, fill: quiet, body)

// A square or wider scan with a scale bar: `bar` of `across`, both in nm.
#let scan(file, width, across, bar) = box({
  image(file, width: width)
  place(bottom + left, dx: 0.35cm, dy: -0.35cm, block(fill: white.transparentize(20%), inset: 0.15cm, radius: 2pt, {
    set align(center)
    set text(13pt, fill: black)
    stack(spacing: 0.12cm, [#bar nm], line(length: width * bar / across, stroke: 2.5pt + black))
  }))
})

// The title slide of the seminar talk, shown first and last, without a number.
#let title-slide = page(footer: none, margin: (x: 3.4cm, y: 2cm), {
  set align(horizon)
  grid(
    columns: (1fr, auto),
    align: horizon,
    [
      #text(34pt)[Towards Unattended #cuox Tips] \
      #v(0.1em)
      #text(21pt, fill: quiet)[Automating scanning probe microscopy with #box(baseline: 35%, image("assets/rusty-tip.png", height: 1.25cm))]
    ],
    image("assets/tu-signet.pdf", width: 3.6cm),
  )
  v(0.2em)
  line(length: 100%, stroke: 1.2pt + accent)
  v(0.4em)
  text(20pt)[Martin Kronberger --- #link("https://github.com/kronberger-droid")[github.com/kronberger-droid]]
  v(0.8em)
  text(17pt)[
    Institute for Applied Physics -- Surface Physics Group \
    Technical University Vienna
  ]
  v(0.6em)
  text(17pt, datetime.today().display("[month repr:long] [day], [year]"))
})

#title-slide
#counter(page).update(1)

// 1. The problem
= Objective: automated preparation of #cuox tips
#let panel(name, body) = [#scan("assets/al2o3-" + name + "-tip.png", 9.2cm, 6.39, 2) #align(center, body)]
#grid(
  columns: (1fr, auto),
  column-gutter: 1.3cm,
  align: horizon,
  [
    #text(29pt)[From a blunt tip to a verified #cuox tip, *without an operator*.]

    #v(0.6em)
    A #cuox tip is a copper tip terminated by a *single oxygen atom*.

    #v(0.3em)
    It is prepared on *partially oxidized Cu(110)*: bare copper with copper oxide stripes.
  ],
  [
    #grid(
      columns: 2,
      column-gutter: 0.4cm,
      panel("cu")[*Cu tip*], panel("cuox")[*#cuox tip*],
    )
    #v(0.1em)
    #align(center, caption[
      Application: on Al#sub[2]O#sub[3]\(0001), a #cuox tip distinguishes O (bright) from Al (dark). \
      #text(12pt)[Cropped from Hütner et al., arXiv:2405.19263 (CC BY 4.0); _Science_ *385*, 1241 (2024).]
    ])
  ],
)
#pagebreak()

// 2. What is measured
= Measured signal: the frequency shift Δf
#grid(
  columns: (1fr, auto),
  column-gutter: 1.2cm,
  align: top,
  [
    #align(center, image("assets/sensor.pdf", width: 8.4cm))
    - *nc-AFM* in UHV with a *qPlus sensor*
    - The sensor oscillates at its resonance frequency $f_0$
    - Forces from the surface shift it: *$Delta f = f - f_0$*
    - Blunt tip: *large* shift
    - Sharp tip: *small* shift
  ],
  [
    #set text(16pt)
    #let curve(z) = 10 * (calc.pow(1 / z, 12) - 2 * calc.pow(1 / z, 6))
    #let zs = range(0, 121).map(i => 0.882 + i * 0.012)
    #lq.diagram(
      width: 14.2cm,
      height: 8.6cm,
      xlabel: [Distance to the surface],
      ylabel: [Δf],
      xlim: (0.85, 2.3),
      ylim: (-12, 6.5),
      xaxis: (ticks: none, subticks: none),
      yaxis: (ticks: ((0, [0]),), subticks: none),
      grid: none,
      lq.hlines(0, stroke: (paint: luma(120), dash: "dashed")),
      lq.plot(zs, zs.map(curve), mark: none, color: accent, stroke: 3.5pt),
      lq.place(1.5, -5.2, align: left + horizon, text(18pt, fill: accent)[*attraction:* Δf decreases]),
      lq.place(0.97, 3.2, align: left + horizon, text(18pt, fill: missing)[*repulsion:* Δf increases]),
    )
    #align(center, caption[Schematic. A fingerprint scan runs from right to left. \ nc-AFM: non-contact atomic force microscopy. UHV: ultra-high vacuum.])
  ],
)
#pagebreak()

// 3. The state machine, after the graph in docs/plans/o-tip-pickup.md of rusty-tip
= Preparation loop
#v(0.2em)
#align(center, {
  let state(pos, name, title, body, color: built, dash: none) = node(
    pos,
    align(center, {
      text(20pt, weight: "bold", title)
      linebreak()
      text(15pt, body)
    }),
    name: name,
    fill: color.lighten(85%),
    stroke: (paint: color, thickness: 1.6pt, dash: dash),
    corner-radius: 6pt,
    width: 4.7cm,
    height: 2cm,
  )
  let says(pos, body, color: luma(40)) = node(pos, align(center, text(15pt, fill: color, body)), inset: 2pt)
  let later = (paint: planned, thickness: 1.6pt, dash: "dashed")
  let open = 1.6pt + missing
  diagram(
    spacing: (1.5cm, 1.5cm),
    edge-stroke: 1.6pt + luma(70),
    state((0, 0), <prep>)[Tip prep][sharp and stable],
    state((1, 0), <overview>, color: missing)[Overview][locate stripes],
    state((2, 0), <dip>)[Dip][contact a stripe],
    state((3, 0), <check>)[Check][repeat scan, Δf],
    state((4, 0), <finger>, color: missing)[Fingerprint][close-up scan],
    state((3, -1.25), <classify>, color: planned, dash: "dashed")[Classify][#cuox or Cu tip?],
    edge(<prep>, <overview>, "-|>", stroke: open),
    edge(<overview>, <dip>, "-|>", stroke: open),
    edge(<dip>, <check>, "-|>"),
    edge(<check>, <finger>, "-|>", stroke: open),
    // The detour a classifier would add.
    edge(<check>, <classify>, "-|>", stroke: later),
    edge(<classify>, (4, -1.25), <finger>, "-|>", stroke: later),
    edge(<classify>, (2, -1.25), <dip>, "-|>", stroke: later),
    says((3.98, -1.5), color: planned)[#cuox tip],
    says((2.2, -1.5), color: planned)[Cu tip: repeat dip],
    edge(<overview>, <overview>, "-|>", bend: 130deg, stroke: open),
    says((0.62, -0.95), color: missing)[none found: \ new area],
    // Built: what a failed dip or check does. The loop at Dip goes below.
    edge(<dip>, <dip>, "-|>", bend: -130deg),
    says((2.5, 0.8))[no change: \ increase depth],
    edge(<check>, (3, 1.35), (0, 1.35), <prep>, "-|>"),
    says((0.9, 1.1))[tip degraded: repeat tip prep],
    edge(<finger>, (4, 1.75), (-0.2, 1.75), (-0.2, 0.35), "-|>", stroke: open),
    says((3.42, 1.55), color: missing)[rejected, or start next tip],
  )
})
#v(0.1em)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 1cm,
  text(17pt)[#text(built)[*Implemented:*] tip prep on the microscope, dip and check in simulation.],
  text(17pt)[#text(missing)[*In development:*] stripe detection, fingerprint, and the complete loop.],
  text(17pt)[#text(planned)[*Postponed:*] a classifier before the fingerprint.],
)
#pagebreak()

// 4. The classifier
= Training data for a classifier
#v(0.3em)
#align(center, {
  let box(pos, name, title, body, color, dash: none) = node(
    pos,
    align(center, {
      text(20pt, weight: "bold", title)
      linebreak()
      text(15pt, body)
    }),
    name: name,
    fill: color.lighten(85%),
    stroke: (paint: color, thickness: 1.6pt, dash: dash),
    corner-radius: 6pt,
    width: 6cm,
    height: 2cm,
  )
  let says(pos, body, color: luma(40)) = node(pos, text(16pt, fill: color, body), inset: 2pt)
  let later = (paint: planned, thickness: 1.6pt, dash: "dashed")
  diagram(
    spacing: (3.4cm, 1.7cm),
    edge-stroke: 1.6pt + luma(70),
    box((0, 0), <scan>, [Scan], [after every dip], built),
    box((1, 0), <finger>, [Fingerprint], [verifies the tip], missing),
    box((2, 0), <label>, [Label], [accepted or rejected], accent),
    box((1, 1), <classify>, [Classifier], [preselects tips], planned, dash: "dashed"),
    edge(<scan>, <finger>, "-|>"),
    edge(<finger>, <label>, "-|>"),
    edge(<scan>, (0, 1), <classify>, "-|>", stroke: later),
    edge(<label>, (2, 1), <classify>, "-|>", stroke: later),
    says((0.36, 1.22), color: planned)[image],
    says((1.64, 1.22), color: planned)[label],
  )
})
#v(0.5em)
*Why the classifier is postponed*
- It only saves time, since the fingerprint verifies the tip
- Available today: 57 scans with #cuox tips, but only 4 usable with Cu tips
- Every fingerprint adds one labelled scan
#pagebreak()

// 5. Where the rows are
// A stripe is a wide band of CuOx; "rows" on the later slides are the Cu-O chains in it.
= Detection of copper oxide stripes
#grid(
  columns: (auto, 1fr),
  column-gutter: 1.4cm,
  align: horizon,
  [#scan("assets/rows-marked.png", 12.6cm, 30, 5) \ #caption[Partially oxidized Cu(110), scanned with a Cu tip. \ Blue: stripes marked by the detector]],
  [
    #text(21pt)[*No detector was available*, so we develop one:]

    // Order and methods as in src/analyzer/cuox_mask.rs of rusty-tip.
    #let step(n, what, how) = (text(accent, weight: "bold")[#n.], [#what \ #text(17pt, fill: quiet, how)])
    #grid(
      columns: (auto, 1fr),
      column-gutter: 0.5cm,
      row-gutter: 0.62cm,
      align: top,
      ..step(1)[*Level* the surface][robust plane fit],
      ..step(2)[*Determine the direction* of the stripes][angle search over 180°],
      ..step(3)[*Remove* adsorbates][morphological opening along the stripes],
      ..step(4)[*Smooth* the atomic structure][morphological opening across the stripes],
      ..step(5)[*Detect* dark troughs][sliding window against the Cu on both sides],
      ..step(6)[*Combine* them into stripes][majority filter, connected regions],
    )
  ],
)
#pagebreak()

// 6. Stop 1. One page per step: the window moves down the scan, the plots show
// the rows inside it and the correlation so far. All steps share a page number.
#let finger = json("assets/fingerprint.json")
#let recipe(..steps) = {
  set text(19pt)
  grid(
    columns: (1fr,) * steps.pos().len(),
    column-gutter: 0.9cm,
    ..steps.pos().enumerate().map(((i, body)) => grid(
      columns: (auto, 1fr),
      column-gutter: 0.3cm,
      text(accent, weight: "bold")[#(i + 1).], body,
    )),
  )
}
#for (i, now) in finger.steps.enumerate() {
  [= Stop condition 1: repulsion over oxygen]
  let wide = 8.4cm
  let high = wide * finger.height_nm / finger.width_nm
  let stop = now.line >= finger.fires
  let mark = if stop { missing } else { planned }
  grid(
    columns: (auto, auto, auto),
    column-gutter: 0.5cm,
    align: top,
    box(width: wide, height: high, {
      image("assets/fingerprint.png", width: wide, height: high)
      place(
        top + left,
        dx: wide * now.left / finger.width_nm,
        dy: high * now.first / finger.lines,
        rect(
          width: wide * now.width / finger.width_nm,
          height: high * (now.line + 1 - now.first) / finger.lines,
          stroke: 3.5pt + mark,
        ),
      )
      // The lines taken as O and as Cu, beside the window.
      for (lines, color) in ((now.o_lines, accent), (now.cu_lines, luma(110))) {
        for l in lines {
          place(
            top + left,
            dx: wide * (now.left + now.width) / finger.width_nm + 0.18cm,
            dy: high * l / finger.lines,
            rect(width: 0.5cm, height: high / finger.lines + 0.01cm, fill: color),
          )
        }
      }
    }),
    {
      set text(15pt)
      let x = range(now.o.len()).map(k => k * finger.step_nm)
      lq.diagram(
        width: 9.2cm,
        height: high,
        title: [Average O line and average Cu line],
        xlabel: [Across the rows (nm)],
        ylabel: [Ripple in Δf (Hz)],
        xlim: (0, now.width),
        ylim: (-0.32, 0.42),
        legend: (position: top + right),
        lq.plot(x, now.cu, mark: none, color: luma(130), stroke: 3pt, label: [Cu]),
        lq.plot(x, now.o, mark: none, color: accent, stroke: 3.5pt, label: [O]),
      )
    },
    {
      set text(15pt)
      let seen = finger.trace.line.zip(finger.trace.r).filter(((l, _)) => l <= now.line)
      lq.diagram(
        width: 7.6cm,
        height: high,
        title: [Correlation $r$],
        xlabel: [Scan line],
        xlim: (60, 300),
        ylim: (-1.1, 1.1),
        yaxis: (ticks: (-1, 0, 1), subticks: none),
        lq.hlines(0, stroke: (paint: missing, thickness: 1.5pt, dash: "dashed")),
        lq.plot(seen.map(p => p.at(0)), seen.map(p => p.at(1)), mark: none, color: mark, stroke: 3.5pt),
        ..if stop { (lq.vlines(finger.fires, stroke: 2pt + missing), lq.place(finger.fires + 8, 0.75, align: left + horizon, text(19pt, fill: missing)[*stop*])) },
      )
    },
  )
  v(0.2em)
  recipe(
    [*Window:* last 36 lines, three Cu--O rows and their edge],
    [*Sort* the lines: \ bright = O, \ dark = Cu],
    [*Correlate* both: \ #box[$r = 1$] equal pattern, \ #box[$r = -1$] inverted],
    [*Stop* if $r < 0$ for a full O--Cu period],
  )
  place(bottom + left, caption[The O--Cu period of 0.36 nm is used to sort the lines. Bright O and dark Cu are known from the literature for #cuox tips.])
  pagebreak()
  if i < finger.steps.len() - 1 { counter(page).update(n => n - 1) }
}

// 7. Stop 2
= Stop condition 2: change of the tip
#let change = json("assets/tip-change.json")
#{
  let wide = 11.6cm
  let high = 6.2cm
  let last = change.fires
  grid(
    columns: (auto, auto),
    column-gutter: 0.9cm,
    align: top,
    // The scan is stretched along the lines, so that its axis fits the plot.
    box(width: wide, height: high, {
      image("assets/tip-change.png", width: wide, height: high, fit: "stretch")
      let side(from, to) = place(top + left, dx: wide * from / change.width_nm, rect(
        width: wide * (to - from) / change.width_nm,
        height: high,
        stroke: 2.5pt + accent,
      ))
      side(0, change.left_nm)
      side(change.right_nm, change.width_nm)
      place(top + left, dy: high * last / change.lines, line(length: wide, stroke: 2.5pt + missing))
    }),
    {
      set text(15pt)
      let x = range(change.lines)
      lq.diagram(
        width: 14.6cm,
        height: high,
        title: [Average Δf on the bare Cu, line by line],
        xlabel: [Scan line],
        ylabel: [Δf (Hz)],
        xlim: (0, change.lines),
        ylim: (-4.4, -2.8),
        lq.plot(x, change.cu, mark: none, color: accent, stroke: 3pt),
        lq.vlines(last, stroke: 2pt + missing),
        lq.place(last - 3, -2.97, align: right + horizon, text(19pt, fill: missing)[*stop*]),
        lq.place(62, -3.7, align: left + horizon, text(15pt, fill: quiet)[distance reduced]),
      )
    },
  )
  v(0.2em)
  recipe(
    [*Average* Δf over the bare Cu on both sides],
    [*Compare* three lines before and after],
    [*Stop* at a step above 0.1 Hz and 6 times the noise, at constant height],
  )
}

#v(1fr)
#text(21pt)[*Next steps:* the complete loop in simulation, then on the microscope.]
\
#caption[Both stop conditions are a first version, tested on recorded scans only.]

#metadata(none) <last>

#title-slide

// Backup pages, after the end slide and without a number.
#let backup = page.with(footer: align(right, text(15pt, fill: ink)[Backup]))

// The pull requests of the CuOx loop in rusty-tip, from opened to merged. Hours
// count from 16 December 2026, 9:00 in Vienna.
#backup[
  = Backup: 25 pull requests in 26 hours
  #let prs = json("assets/pull-requests.json")
  #let lanes = (
    ("shared", [Shared types], quiet),
    ("guard", [Safety rules], accent),
    ("mock", [Simulator], built),
    ("job", [Pickup and loop], planned),
    ("finder", [Stripe finder], missing),
    ("review", [Fixes after review], accent),
  )
  #let (names, wide, bar, gap) = (5cm, 15.6cm, 0.3cm, 0.36cm)
  #let at(h) = names + wide * h / 30
  #let rows = ()
  #let y = 0.2cm
  #for (key, label, color) in lanes {
    let mine = prs.filter(p => p.lane == key).sorted(key: p => p.from)
    rows.push((label: label, color: color, top: y, prs: mine))
    y += mine.len() * 0.385cm + gap
  }
  #grid(
    columns: (names + wide, 1fr),
    column-gutter: 1.1cm,
    box(width: names + wide, height: y + 0.9cm, {
      for (h, name) in ((0, [9:00]), (6, [15:00]), (12, [21:00]), (18, [3:00]), (24, [9:00]), (30, [15:00])) {
        place(top + left, dx: at(h), line(length: y, angle: 90deg, stroke: 0.6pt + luma(205)))
        place(top + left, dx: at(h) - 1cm, dy: y + 0.15cm, box(width: 2cm, align(center, text(13pt, fill: quiet, name))))
      }
      for row in rows {
        place(top + left, dy: row.top + row.prs.len() * 0.385cm / 2 - 0.28cm, text(15pt, fill: row.color, weight: "bold", row.label))
        for (i, p) in row.prs.enumerate() {
          place(top + left, dx: at(p.from), dy: row.top + i * 0.385cm, rect(
            width: calc.max(wide * (p.to - p.from) / 30, 0.12cm), height: bar, radius: 2pt, fill: row.color,
          ))
        }
      }
    }),
    {
      let fact(number, body) = [#text(32pt, fill: accent, weight: "bold", number) \ #text(17pt, body) #v(0.5em)]
      set par(leading: 0.4em)
      fact([15 000], [lines added, with tests and docs])
      fact([354], [lines changed per request (median)])
      fact([10], [resolve findings of an independent review])
      fact([92], [merged in rusty-tip since August])
    },
  )
  #place(bottom + left, caption[16 and 17 December, from opened to merged. Long bars: waiting for review overnight. Tested in simulation only.])
]

#backup[
  = Backup: lessons from working with AI agents
  #set text(19pt)
  #let card(n, title, color, body) = block(
    width: 100%,
    height: 9cm,
    inset: 0.55cm,
    radius: 6pt,
    fill: color.lighten(92%),
    stroke: 1.4pt + color,
    [#text(24pt, fill: color, weight: "bold")[#n. #title] #v(0.1em) #body],
  )
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 0.7cm,
    card(1, [Plan], accent)[
      - One plan with all decisions *and their reasons*
      - Define and merge shared types *before* parallel work starts
      - Record open questions
    ],
    card(2, [Distribute], built)[
      - Work packages with little overlap
      - Separate branch and working copy for each agent
      - Small pull requests that a person can review
    ],
    card(3, [Communicate], missing)[
      - Through *files*, since agents cannot see each other's sessions
      - One-page handoff: goal, order, pitfalls, open questions
      - Shared log of all decisions
    ],
  )
  #v(0.5em)
  #grid(
    columns: (auto, 1fr),
    column-gutter: 0.8cm,
    row-gutter: 0.55cm,
    [*Verification*], [An agent that wrote none of the code reviews all of it. A person decides.],
    text(fill: missing, weight: "bold")[Problems], [Two agents wrote the same file reader, since one missed the other's work. \
      A test contained the same sign error as the code, and passed.],
  )
]

// Both networks have the same four stages, so they
// are drawn as two rows; the memory is unrolled over the scan.
#backup[
  = Backup: two networks for line-by-line classification
  #let stage(pos, title, body, color, width: 4.6cm) = node(
    pos,
    align(center, {
      text(18pt, weight: "bold", title)
      linebreak()
      text(14pt, body)
    }),
    fill: color.lighten(85%),
    stroke: 1.6pt + color,
    corner-radius: 6pt,
    width: width,
    height: 2cm,
  )
  #let step(pos, body, color) = node(
    pos,
    text(14pt, body),
    fill: color.lighten(85%),
    stroke: 1.6pt + color,
    corner-radius: 3pt,
    width: 1.5cm,
    height: 1cm,
    inset: 2pt,
  )
  #let says(pos, body, color: luma(40)) = node(pos, text(14pt, fill: color, body), inset: 2pt)
  #let name(pos, title, body) = node(pos, width: 4.6cm, inset: 0pt, align(left, {
    text(18pt, weight: "bold", fill: accent, title)
    linebreak()
    text(14pt, fill: quiet, body)
  }))
  #let cells = (14.3cm, 16.75cm, 19.2cm, 21.65cm)
  #let flow = 1.6pt + luma(70)
  #diagram(
    edge-stroke: flow,
    // CNN + LSTM
    name((0cm, 0cm), [CNN + LSTM], [Gordon et al. 2020]),
    stage((4.6cm, 0cm), [Last 20 lines], [a rolling window], quiet, width: 4.2cm),
    stage((9.7cm, 0cm), [2D CNN], [6 conv. layers], accent, width: 4.2cm),
    ..cells.zip(($j - 3$, $j - 2$, $j - 1$, $j$)).map(((x, t)) => step((x, 0cm), t, missing)),
    ..cells.windows(2).map(((a, b)) => edge((a + 0.75cm, 0cm), (b - 0.75cm, 0cm), "-|>", stroke: 1.4pt + missing)),
    says((17.98cm, 1.35cm), color: missing)[*LSTM*, 256 units: one state is passed on],
    stage((25.95cm, 0cm), [Class], [from line 20 on], quiet, width: 3.8cm),
    edge((6.7cm, 0cm), (7.6cm, 0cm), "-|>"),
    edge((11.8cm, 0cm), (13.5cm, 0cm), "-|>"),
    edge((22.45cm, 0cm), (24.05cm, 0cm), "-|>"),
    // Causal transformer
    name((0cm, -4.6cm), [Transformer], [ours, causal]),
    stage((4.6cm, -4.6cm), [One line], [as it arrives], quiet, width: 4.2cm),
    stage((9.7cm, -4.6cm), [1D CNN], [3 conv. layers], accent, width: 4.2cm),
    ..cells.zip(($j - 3$, $j - 2$, $j - 1$, $j$)).map(((x, t)) => step((x, -4.6cm), t, built)),
    ..cells.slice(0, 3).enumerate().map(((i, x)) => edge(
      (x, -4.1cm), (21.65cm + (0.5cm, 0cm, -0.5cm).at(i), -4.1cm), "-|>", stroke: 1.4pt + built, bend: (34deg, 38deg, 48deg).at(i),
    )),
    says((17.98cm, -5.7cm), color: built)[*Attention*, 3 layers: uses every previous line],
    stage((25.95cm, -4.6cm), [Class], [from line 1 on], quiet, width: 3.8cm),
    edge((6.7cm, -4.6cm), (7.6cm, -4.6cm), "-|>"),
    edge((11.8cm, -4.6cm), (13.5cm, -4.6cm), "-|>"),
    edge((22.45cm, -4.6cm), (24.05cm, -4.6cm), "-|>"),
  )
  #v(0.2em)
  #set text(18pt)
  #table(
    columns: (6.4cm, 1fr, 1.15fr),
    stroke: (x, y) => if y > 0 { (top: 0.6pt + luma(180)) },
    inset: (x: 0.2cm, y: 0.22cm),
    table.header([], [*CNN + LSTM*], [*Transformer*]),
    [First prediction], [after 20 lines], [after the first line],
    [Memory], [one state, updated at every step], [all previous lines remain available],
    [Neighbouring lines], [processed together, as a small image], [related by the attention],
    [AUROC, full scan], [0.960 #text(fill: quiet)[(plain CNN: 0.963)]], [0.926 #text(fill: quiet)[(plain CNN: 0.932)]],
  )
  #caption[Same dataset, H:Si(100), but different test images: compare each network with its plain CNN, not with each other.]
]

// The layers of both networks, one page each: what happens to a single window or
// line on top, the memory over the scan below. Shapes are on the arrows.
#let wire = 1.4pt + luma(70)
#let layer(pos, title, body, color, width: 3.3cm, height: 1.9cm) = node(
  pos,
  align(center, {
    set par(leading: 0.35em)
    text(15pt, weight: "bold", title)
    if body != none { parbreak(); v(-0.55em); text(13pt, body) }
  }),
  fill: color.lighten(85%),
  stroke: 1.4pt + color,
  corner-radius: 5pt,
  width: width,
  height: height,
  inset: 3pt,
)
#let op(pos, sign, color) = node(pos, text(16pt, sign), shape: "circle", radius: 0.36cm, inset: 0pt, fill: white, stroke: 1.4pt + color)
#let note(pos, body, color: luma(40), width: auto) = node(pos, text(14pt, fill: color, body), inset: 2pt, width: width)
#let frame(from, to, color) = node(
  ((from.at(0) + to.at(0)) / 2, (from.at(1) + to.at(1)) / 2),
  [],
  width: to.at(0) - from.at(0),
  height: from.at(1) - to.at(1),
  fill: color.lighten(95%),
  stroke: (paint: color, thickness: 1.2pt, dash: "dashed"),
  corner-radius: 8pt,
  snap: false,
  layer: -1,
)
#let flow(from, to, shape: none) = edge(from, to, "-|>", stroke: wire, label: if shape != none { text(13pt, shape) }, label-side: left, label-sep: 3pt)

#backup[
  = Backup: CNN + LSTM, layer by layer
  #let block(x, filters, first) = node(
    (x, 0cm),
    {
      set align(center)
      let bar(body, color) = rect(width: 4.3cm, height: 0.75cm, inset: 0pt, radius: 3pt, fill: color, align(center + horizon, text(14pt, fill: white, body)))
      stack(spacing: 0.13cm, text(16pt, weight: "bold", filters), v(0.1cm), bar(first, accent), bar([Conv 3×3], accent), bar([Max pool 2×2], built))
    },
    width: 4.9cm,
    height: 3.7cm,
    fill: accent.lighten(85%),
    stroke: 1.4pt + accent,
    corner-radius: 5pt,
    inset: 3pt,
  )
  #let gate(x, name, kind) = layer((x, -7.4cm), name, kind, missing, width: 2.3cm, height: 1.4cm)
  #let red = 1.4pt + missing
  #diagram(
    edge-stroke: wire,
    layer((1.5cm, 0cm), [Window], [30 lines], quiet, width: 3cm),
    block(7.7cm, [32 filters], [Conv 7×7, stride 2]),
    block(14.85cm, [64 filters], [Conv 3×3]),
    block(22cm, [128 filters], [Conv 3×3]),
    layer((28.4cm, 0cm), [Flatten], [896 numbers: $x_j$], quiet, width: 3.7cm),
    flow((3cm, 0cm), (5.25cm, 0cm), shape: [30×128]),
    flow((10.15cm, 0cm), (12.4cm, 0cm), shape: [6×30]),
    flow((17.3cm, 0cm), (19.55cm, 0cm), shape: [3×15]),
    flow((24.45cm, 0cm), (26.65cm, 0cm), shape: [1×7]),
    // The LSTM cell: the cell state c on top, the output h at the bottom.
    frame((4.4cm, -2.9cm), (20.6cm, -9.7cm), missing),
    note((12.5cm, -3.5cm), color: missing)[*LSTM cell, 256 units:* the same cell for every window],
    note((2.6cm, -4.9cm))[memory $c_(j-1)$],
    note((2.6cm, -9.1cm))[output $h_(j-1)$],
    op((7.4cm, -4.9cm), [×], missing),
    op((13cm, -4.9cm), [+], missing),
    op((13cm, -6cm), [×], missing),
    op((18.8cm, -7.4cm), [×], missing),
    gate(7.4cm, [Forget], [σ]),
    gate(10.3cm, [Input], [σ]),
    gate(13cm, [New], [tanh]),
    gate(16.2cm, [Output], [σ]),
    edge((4cm, -4.9cm), (7.04cm, -4.9cm), "-|>", stroke: 2.4pt + missing),
    edge((7.76cm, -4.9cm), (12.64cm, -4.9cm), "-|>", stroke: 2.4pt + missing),
    edge((13.36cm, -4.9cm), (21.6cm, -4.9cm), "-|>", stroke: 2.4pt + missing),
    edge((7.4cm, -6.7cm), (7.4cm, -5.26cm), "-|>", stroke: red),
    edge((10.3cm, -6.7cm), (10.3cm, -6cm), (12.64cm, -6cm), "-|>", stroke: red),
    edge((13cm, -6.7cm), (13cm, -6.36cm), "-|>", stroke: red),
    edge((13cm, -5.64cm), (13cm, -5.26cm), "-|>", stroke: red),
    edge((17.35cm, -7.4cm), (18.44cm, -7.4cm), "-|>", stroke: red),
    edge((18.8cm, -4.9cm), (18.8cm, -7.04cm), "-|>", stroke: red, label: text(13pt)[tanh], label-side: left),
    // h and x reach every gate.
    edge((4cm, -9.1cm), (16.2cm, -9.1cm), (16.2cm, -8.1cm), "-|>", stroke: wire),
    ..(7.4cm, 10.3cm, 13cm).map(x => edge((x, -9.1cm), (x, -8.1cm), "-|>", stroke: wire)),
    edge((5.6cm, -10.5cm), (5.6cm, -9.1cm), "-", stroke: wire),
    note((6.9cm, -10.4cm))[window $x_j$],
    edge((18.8cm, -7.76cm), (18.8cm, -9.1cm), (22.9cm, -9.1cm), "-|>", stroke: wire),
    note((22.6cm, -4.9cm))[$c_j$],
    note((21.7cm, -8.6cm))[$h_j$],
    layer((24.4cm, -9.1cm), [Dense], [256 → 4], accent, width: 3.1cm),
    flow((25.9cm, -9.1cm), (27.1cm, -9.1cm)),
    layer((28.6cm, -9.1cm), [Class], [per window], quiet, width: 3cm),
  )
  #place(bottom + left, caption[About 1.5 million parameters, 80% of them in the LSTM. Layers: supplement of Gordon et al. 2020, for 30 lines.])
]

#backup[
  = Backup: the transformer, layer by layer
  #let xs = range(6).map(k => 1.65cm + k * 5.38cm)
  #let shapes = ([1×128], [32×64], [64×32], [128×16], [128×8])
  #let y = -6.3cm
  #let green = 1.4pt + built
  #diagram(
    edge-stroke: wire,
    layer((xs.at(0), 0cm), [One line], [128 points], quiet),
    layer((xs.at(1), 0cm), [Conv 7], [32 filters, ÷2], accent),
    layer((xs.at(2), 0cm), [Conv 3], [64 filters, ÷2], accent),
    layer((xs.at(3), 0cm), [Conv 3], [128 filters, ÷2], accent),
    layer((xs.at(4), 0cm), [Pool], [mean, to 8], built),
    layer((xs.at(5), 0cm), [Linear], [to token $t_j$], quiet),
    ..range(5).map(k => flow((xs.at(k) + 1.65cm, 0cm), (xs.at(k + 1) - 1.65cm, 0cm), shape: shapes.at(k))),
    // One transformer layer, used three times.
    frame((3.4cm, -2.6cm), (21.9cm, -8cm), built),
    note((12.6cm, -3.2cm), color: built)[*Transformer layer, three in a row:* the only step that combines lines],
    note((1.15cm, -4.2cm))[tokens \ $t_1$ to $t_j$],
    op((1.15cm, y), [+], quiet),
    note((1.6cm, -8.6cm))[line number, \ height range],
    edge((1.15cm, -5cm), (1.15cm, -5.94cm), "-|>", stroke: wire),
    edge((1.15cm, -7.8cm), (1.15cm, -6.66cm), "-|>", stroke: wire),
    flow((1.51cm, y), (4.1cm, y)),
    layer((5.3cm, y), [Norm], none, quiet, width: 2.4cm, height: 1.3cm),
    flow((6.5cm, y), (7.4cm, y)),
    layer((9.4cm, y), [Attention], [4 heads, causal], built, width: 4cm),
    flow((11.4cm, y), (12.24cm, y)),
    op((12.6cm, y), [+], built),
    flow((12.96cm, y), (14cm, y)),
    layer((15.2cm, y), [Norm], none, quiet, width: 2.4cm, height: 1.3cm),
    flow((16.4cm, y), (17cm, y)),
    layer((18.7cm, y), [Linear ×2], [128→512→128], accent, width: 3.4cm),
    flow((20.4cm, y), (20.84cm, y)),
    op((21.2cm, y), [+], built),
    flow((21.56cm, y), (23.1cm, y)),
    edge((3.75cm, y), (3.75cm, -4.4cm), (12.6cm, -4.4cm), (12.6cm, y + 0.36cm), "-|>", stroke: green),
    edge((13.4cm, y), (13.4cm, -4.4cm), (21.2cm, -4.4cm), (21.2cm, y + 0.36cm), "-|>", stroke: green),
    layer((24.6cm, y), [Norm, linear], [128 → 4], accent, width: 3.1cm),
    flow((26.1cm, y), (27.1cm, y)),
    layer((28.6cm, y), [Class], [every line], quiet, width: 3cm),
    // What the causal mask lets every line see.
    node((9.4cm, -10cm), inset: 0pt, grid(
      columns: (0.36cm,) * 7,
      rows: 0.36cm,
      stroke: 0.6pt + white,
      fill: (x, y) => if x <= y { built } else { luma(220) },
      ..range(49).map(_ => []),
    )),
    edge((9.4cm, -8.65cm), (9.4cm, -7.25cm), "-|>", stroke: (paint: built, thickness: 1.4pt, dash: "dotted")),
    note((14.6cm, -10cm), width: 7.6cm, align(left)[*Causal mask:* each line (row) uses only itself and previous lines (green).]),
    note((24.4cm, -10cm), width: 9cm, align(left)[*Residual connection (green):* each step adds its result to the token.]),
  )
  #place(bottom + left, caption[About 0.76 million parameters, 78% of them in the three transformer layers. ÷2: stride 2. From the code of spm-transformer-rs.])
]

// An idea, not built: scan settings as optional extra input.
#backup[
  = Backup: scan settings as optional input (proposal)
  #let field(y, name, value) = layer((7cm, y), name, value, accent, width: 5cm, height: 1.5cm)
  #let embed(y, body, color) = layer((14.2cm, y), body, none, color, width: 4.6cm, height: 1.2cm)
  #diagram(
    edge-stroke: wire,
    layer((1.7cm, -2cm), [Scan file], [header], quiet, width: 3.4cm),
    field(0cm, [Bias], [−0.2 V]),
    field(-2cm, [Amplitude], [500 pm]),
    field(-4cm, [Setpoint], [100 pA]),
    ..(0cm, -2cm, -4cm).map(y => edge((3.4cm, -2cm), (4.5cm, y), "-|>")),
    embed(0cm, [128 numbers], built),
    embed(-2cm, ["unknown"], planned),
    embed(-4cm, [128 numbers], built),
    flow((9.5cm, 0cm), (11.9cm, 0cm)),
    edge((9.5cm, -2cm), (11.9cm, -2cm), "-|>", stroke: (paint: planned, thickness: 1.4pt, dash: "dashed"), label: text(13pt, fill: planned)[hidden], label-side: left),
    flow((9.5cm, -4cm), (11.9cm, -4cm)),
    op((18.7cm, -2cm), [+], quiet),
    ..(0cm, -2cm, -4cm).map(y => edge((16.5cm, y), (18.34cm, -2cm), "-|>")),
    note((18.7cm, 0.1cm))[line token $t_j$],
    edge((18.7cm, -0.3cm), (18.7cm, -1.64cm), "-|>"),
    layer((23cm, -2cm), [Transformer], [unchanged], built, width: 4cm),
    flow((19.06cm, -2cm), (21cm, -2cm)),
    layer((28.5cm, -2cm), [Class], [every line], quiet, width: 3.2cm),
    flow((25cm, -2cm), (26.9cm, -2cm)),
  )
  #v(0.7em)
  #set text(19pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 1cm,
    [
      *Training*
      - Hide settings at random
      - The model also works without them
      - Evaluate with and without settings
    ],
    [
      *Scan size*
      - Resample every line to the same nm per pixel
      - Rows then always have the same width
    ],
    [
      *Data from the loop*
      - Vary the settings independently of the tip
      - Otherwise they reveal the label
    ],
  )
]
