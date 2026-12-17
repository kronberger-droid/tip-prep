// Two minutes, six slides. What to say is in notes.md.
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

#set document(title: "Towards unattended oxygen tips", author: "Martin Kronberger")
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
      #text(34pt)[Towards Unattended Oxygen Tips] \
      #v(0.1em)
      #text(21pt, fill: quiet)[Automating scanning probe microscopy with rusty-tip]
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
= We want a microscope that makes its own oxygen tip
#grid(
  columns: (1fr, auto),
  column-gutter: 1.1cm,
  align: horizon,
  [
    - One O atom on the tip, and single atoms appear.
    - Today it is made by hand: pulse, dip, look, repeat.
    - The surface offers the atom: rows of copper oxide on Cu(110).

    #v(0.3em)
    #block(fill: accent.lighten(88%), inset: 0.8em, radius: 5pt, width: 100%)[
      *Our own challenge:* from a blunt tip to a confirmed O tip, with nobody watching.
    ]
  ],
  grid(
    columns: 2,
    column-gutter: 0.4cm,
    row-gutter: 0.45cm,
    scan("assets/cu-tip.png", 8.2cm, 10, 2), scan("assets/o-tip.png", 8.2cm, 10, 2),
    align(center)[*Cu tip*], align(center)[*O tip*],
    grid.cell(colspan: 2, align(center, caption[Same sample, same day, same settings])),
  ),
)
#place(bottom + left, grid(columns: 2, column-gutter: 0.8cm, align: horizon,
  image("assets/rusty-tip.svg", width: 4.6cm),
  text(17pt)[Built on *rusty-tip*, our open Rust library for automating scanning probe microscopes.],
))
#pagebreak()

// 2. What is measured
= What we measure: the frequency shift Δf
#grid(
  columns: (1fr, auto),
  column-gutter: 1.2cm,
  align: top,
  [
    #align(center, image("assets/sensor.pdf", width: 8.4cm))
    - The tip vibrates at its own frequency $f_0$
    - The surface pulls and changes it: *$Delta f = f - f_0$*
    - Blunt tip: strong pull, *large* Δf
    - Sharp tip: weak pull, *small* Δf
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
      lq.place(1.5, -5.2, align: left + horizon, text(18pt, fill: accent)[*attraction:* Δf drops]),
      lq.place(0.97, 3.2, align: left + horizon, text(18pt, fill: missing)[*repulsion:* Δf rises again]),
    )
    #align(center, caption[Sketch. The fingerprint goes from right to left, line by line.])
  ],
)
#pagebreak()

// 3. The state machine, after the graph in docs/plans/o-tip-pickup.md of rusty-tip
= One loop: sharpen, find a row, dip, check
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
    state((0, 0), <prep>)[Tip prep][Δf sharp, stable],
    state((1, 0), <overview>, color: missing)[Overview][scan, find rows],
    state((2, 0), <dip>)[Dip][touch a row],
    state((3, 0), <check>)[Check][scan again, Δf],
    state((4, 0), <finger>, color: missing)[Fingerprint][close-up scan],
    state((3, -1.25), <classify>, color: planned, dash: "dashed")[Classify][O tip or metal?],
    edge(<prep>, <overview>, "-|>", stroke: open),
    edge(<overview>, <dip>, "-|>", stroke: open),
    edge(<dip>, <check>, "-|>"),
    edge(<check>, <finger>, "-|>", stroke: open),
    // The detour a classifier would add.
    edge(<check>, <classify>, "-|>", stroke: later),
    edge(<classify>, (4, -1.25), <finger>, "-|>", stroke: later),
    edge(<classify>, (2, -1.25), <dip>, "-|>", stroke: later),
    says((3.98, -1.5), color: planned)[O tip],
    says((2.2, -1.5), color: planned)[metal: dip again],
    edge(<overview>, <overview>, "-|>", bend: 130deg, stroke: open),
    says((0.62, -0.95), color: missing)[none: \ new area],
    // Built: what a failed dip or check does. The loop at Dip goes below.
    edge(<dip>, <dip>, "-|>", bend: -130deg),
    says((2.5, 0.8))[no change: \ deeper],
    edge(<check>, (3, 1.35), (0, 1.35), <prep>, "-|>"),
    says((0.9, 1.1))[tip got worse: sharpen again],
    edge(<finger>, (4, 1.75), (-0.2, 1.75), (-0.2, 0.35), "-|>", stroke: open),
    says((3.42, 1.55), color: missing)[bad, or make the next one],
  )
})
#v(0.1em)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 1cm,
  text(17pt)[#text(built)[*Built:*] tip prep runs on the real microscope, dip and check in simulation.],
  text(17pt)[#text(missing)[*What we build:*] finding the rows, the fingerprint, and the full loop.],
  text(17pt)[#text(planned)[*Skipped for now:*] a classifier before the fingerprint.],
)
#pagebreak()

// 4. The classifier
= The fingerprint teaches the classifier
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
    box((1, 0), <finger>, [Fingerprint], [is the tip good?], missing),
    box((2, 0), <label>, [Label], [good or bad], accent),
    box((1, 1), <classify>, [Classifier], [worth a fingerprint?], planned, dash: "dashed"),
    edge(<scan>, <finger>, "-|>"),
    edge(<finger>, <label>, "-|>"),
    edge(<scan>, (0, 1), <classify>, "-|>", stroke: later),
    edge(<label>, (2, 1), <classify>, "-|>", stroke: later),
    says((0.36, 1.22), color: planned)[the image],
    says((1.64, 1.22), color: planned)[the answer],
  )
})
#v(0.5em)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 1.4cm,
  [
    *Why it can wait*
    - It only saves time, the fingerprint decides
    - Today: 57 scans with an O tip, 4 usable with Cu
  ],
  [
    *Which one then?*
    - A simple score, set by hand
    - A transformer that reads line by line, *if it beats the score*
  ],
)
#pagebreak()

// 5. Where the rows are
= Finding the copper oxide rows
#grid(
  columns: (auto, 1fr),
  column-gutter: 1.4cm,
  align: horizon,
  [#scan("assets/rows-marked.png", 12.6cm, 30, 5) \ #caption[Scan with a Cu tip, in blue what the detector marks]],
  [
    We had *no detector*, so we build one:

    // Order and methods as in src/analyzer/cuox_mask.rs of rusty-tip.
    #let step(n, what, how) = (text(accent, weight: "bold")[#n.], [#what \ #text(17pt, fill: quiet, how)])
    #grid(
      columns: (auto, 1fr),
      column-gutter: 0.5cm,
      row-gutter: 0.62cm,
      align: top,
      ..step(1)[*Level* the surface][robust plane fit],
      ..step(2)[*Find the direction* of the rows][angle search over 180°],
      ..step(3)[*Remove* dirt][morphological opening along the rows],
      ..step(4)[*Smooth out* the single atoms][morphological opening across the rows],
      ..step(5)[*Find* dark troughs][sliding window against the Cu on both sides],
      ..step(6)[*Join* them into rows][majority filter, connected regions],
    )
  ],
)
#pagebreak()

// 6. When to stop. One page per step: the window moves down the scan and the
// plot shows the rows inside it. All steps carry the same page number.
#let finger = json("assets/fingerprint.json")
#for (i, now) in finger.steps.enumerate() {
  [= When do we stop the fingerprint?]
  let wide = 9.7cm
  let high = wide * finger.height_nm / finger.width_nm
  let stop = now.corr < 0
  let mark = if stop { missing } else { planned }
  grid(
    columns: (auto, 1fr),
    column-gutter: 1cm,
    align: top,
    {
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
      })
      linebreak()
      caption[The tip comes closer line by line]
    },
    {
      set text(16pt)
      let x = range(now.o.len()).map(k => k * finger.step_nm)
      lq.diagram(
        width: 15.8cm,
        height: high,
        xlabel: [Across three rows and their edge (nm)],
        ylabel: [Ripple in Δf (Hz)],
        xlim: (0, now.width),
        ylim: (-0.32, 0.42),
        legend: (position: top + right),
        lq.plot(x, now.cu, mark: none, color: luma(130), stroke: 3pt, label: [Cu lines]),
        lq.plot(x, now.o, mark: none, color: accent, stroke: 3.5pt, label: [O lines]),
        lq.place(0.06, 0.36, align: left + horizon, text(19pt, fill: mark, weight: "bold")[
          #if i == 0 [same pattern] else if stop [opposite: stop] else if now.corr > 0.8 [still the same] else [about to flip]
        ]),
      )
    },
  )
  v(0.1em)
  set text(21pt)
  grid(
    columns: (1fr, 1fr),
    column-gutter: 1.2cm,
    [
      *Stop 1: the oxygen pushes back.* \
      The pattern on the O atoms turns into the opposite of the one on the Cu atoms.
    ],
    [
      *Stop 2: the tip changed.* \
      The signal on the bare Cu jumps, although the height stayed the same.
    ],
  )
  if i < finger.steps.len() - 1 {
    pagebreak()
    counter(page).update(n => n - 1)
  }
}

#metadata(none) <last>

#title-slide
