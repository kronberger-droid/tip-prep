// Two minutes, five slides. What to say is in notes.md.
#import "@preview/fletcher:0.5.8": diagram, edge, node
#import "@preview/lilaq:0.5.0" as lq

// The look follows the Metropolis theme of my transformer talk.
#let accent = blue.darken(30%)
#let ink = rgb("23373b")
#let built = rgb("2E7D32")
#let missing = rgb("B0533A")
#let planned = rgb("9A6F00")
#let quiet = luma(90)

#let side = 1.8cm
#let top-margin = 3.1cm

#set document(title: "An oxygen tip, unattended", author: "Martin Kronberger")
#set page(
  width: 33.867cm,
  height: 19.05cm,
  margin: (x: side, top: top-margin, bottom: 1.5cm),
  fill: rgb("fafafa"),
  footer: context {
    let (now, last) = (counter(page).get().first(), counter(page).final().first())
    set text(15pt, fill: ink)
    align(right)[#now / #last]
    place(bottom + left, dx: -side, dy: -1.5pt, line(length: 33.867cm, stroke: 3pt + accent.lighten(70%)))
    place(bottom + left, dx: -side, dy: -1.5pt, line(length: 33.867cm * now / last, stroke: 3pt + accent))
  },
)
#set text(font: "Libertinus Serif", size: 23pt, fill: ink, lang: "en")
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
    // The letters are cut out of the signet, so it needs white behind it.
    block(fill: white, radius: 0.25cm, inset: 0.04cm, image("assets/tu-signet.pdf", height: 1.6cm)),
  ),
))
#let caption(body) = text(15pt, fill: quiet, body)

// 1. The problem
= We want a microscope that makes its own oxygen tip
#grid(
  columns: (1fr, 12.2cm),
  column-gutter: 1.4cm,
  align: horizon,
  [
    - A single O atom on the tip shows what a bare metal tip cannot.
    - Today it is made by hand: pulse, dip, look, repeat.
    - The surface offers the atom: rows of copper oxide on Cu(110).

    #v(0.4em)
    #block(fill: accent.lighten(88%), inset: 0.8em, radius: 5pt, width: 100%)[
      *Our own challenge:* from a blunt tip to a confirmed O tip, with nobody watching.
    ]
    #v(0.4em)
    #grid(columns: (auto, 1fr), column-gutter: 0.8cm, align: horizon,
      image("assets/rusty-tip.svg", width: 4.6cm),
      text(16pt)[Built on *rusty-tip*, our open Rust library for automating scanning probe microscopes.],
    )
  ],
  [
    #image("assets/scan.png", width: 100%)
    #caption[Cu(110), 30 nm wide. The dark bands are the oxide rows.]
  ],
)
#pagebreak()

// 2. The state machine, after the graph in docs/plans/o-tip-pickup.md of rusty-tip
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
    state((0, 0), <prep>)[Tip prep][Δf sharp and stable],
    state((1, 0), <overview>)[Overview][scan, find bands],
    state((2, 0), <dip>)[Dip][Δf, Tip Shaper, Δf],
    state((3, 0), <check>)[Check][scan, mean Δf],
    state((4, 0), <finger>, color: missing)[Fingerprint][close-up, loop off],
    state((3, -1.25), <classify>, color: planned, dash: "dashed")[Classify][O tip or metal?],
    edge(<prep>, <overview>, "-|>"),
    edge(<overview>, <dip>, "-|>"),
    edge(<dip>, <check>, "-|>"),
    edge(<check>, <finger>, "-|>", stroke: open),
    // The detour a classifier would add.
    edge(<check>, <classify>, "-|>", stroke: later),
    edge(<classify>, (4, -1.25), <finger>, "-|>", stroke: later),
    edge(<classify>, (2, -1.25), <dip>, "-|>", stroke: later),
    says((3.98, -1.5), color: planned)[O tip],
    says((2.2, -1.5), color: planned)[metal: dip again],
    edge(<overview>, <overview>, "-|>", bend: 130deg),
    says((0.62, -0.95))[none: \ new area],
    // Built: what a failed dip or check does. The loop at Dip goes below.
    edge(<dip>, <dip>, "-|>", bend: -130deg),
    says((2.5, 0.8))[no change: \ deeper],
    edge(<check>, (3, 1.35), (0, 1.35), <prep>, "-|>"),
    says((0.9, 1.1))[contact, out of range],
    edge(<finger>, (4, 1.75), (-0.2, 1.75), (-0.2, 0.35), "-|>", stroke: open),
    says((3.5, 1.55), color: missing)[bad, or make the next one],
  )
})
#v(0.1em)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 1cm,
  text(17pt)[#text(built)[*Built*] and tested, on a simulated microscope only.],
  text(17pt)[#text(missing)[*Missing:*] the fingerprint and the loop for tip after tip.],
  text(17pt)[#text(planned)[*Skipped for now:*] a classifier before the fingerprint.],
)
#pagebreak()

// 3. Where the rows are
= Where are the rows?
#grid(
  columns: (auto, auto, 1fr),
  column-gutter: 0.9cm,
  align: horizon,
  [#image("assets/scan.png", height: 10.6cm) #caption[the scan, 30 nm wide]],
  [#image("assets/rows-marked.png", height: 10.6cm) #caption[what the finder marks]],
  [
    - Every pixel: row or not
    - Copes with steps, dirt and rows that end
    - Tuned by eye on 70 scans

    #v(0.3em)
    #text(missing)[*Open:*] a test on scans it has not seen
  ],
)
#pagebreak()

// 4. When to stop
= When do we stop the fingerprint?
#grid(
  columns: (auto, 1fr),
  column-gutter: 1.2cm,
  align: horizon,
  {
    set text(16pt)
    let line = (8, 110, 178, 212, 280)
    lq.diagram(
      width: 15.5cm,
      height: 9.4cm,
      xlabel: [Scan line, the tip gets closer],
      ylabel: [Rows against the gaps (Hz)],
      xlim: (0, 296),
      ylim: (-0.27, 0.15),
      legend: (position: bottom + left),
      lq.hlines(0.02, stroke: (paint: luma(90), dash: "dashed")),
      lq.vlines(204, stroke: 1.5pt + missing),
      lq.plot(line, (0.00, -0.02, 0.00, 0.05, 0.08), color: accent, stroke: 2.5pt, mark-size: 8pt, label: [on O]),
      lq.plot(line, (0.00, -0.05, -0.14, -0.21, -0.23), color: luma(130), stroke: 2.5pt, mark-size: 8pt, label: [on Cu]),
      lq.place(198, 0.115, align: right, text(missing)[*stop*]),
    )
  },
  [
    - Loop off, the tip comes closer line by line
    - Too far shows nothing, too close costs the atom
    - *Stop once the rows on O turn brighter than the gaps*

    #v(0.3em)
    #text(missing)[*Open:*] tried on one scan, and the threshold comes from the same one
  ],
)
#pagebreak()

// 5. The classifier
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
