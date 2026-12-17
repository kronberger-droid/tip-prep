// Two minutes, four slides. What to say is in notes.md.
#import "@preview/fletcher:0.5.8": diagram, edge, node
#import "@preview/lilaq:0.5.0" as lq

#let accent = rgb("0267A5")
#let built = rgb("2E7D32")
#let missing = rgb("B0533A")
#let quiet = luma(90)

#set document(title: "An oxygen tip, unattended", author: "Martin Kronberger")
#set page(width: 33.867cm, height: 19.05cm, margin: (x: 1.8cm, top: 1.5cm, bottom: 1.3cm), footer: context {
  set text(13pt, fill: quiet)
  [rusty-tip #h(1fr) #counter(page).display()]
})
#set text(font: "Inter", size: 21pt, lang: "en")
#set par(leading: 0.6em)
#set list(marker: text(accent)[•], spacing: 0.9em)
#show heading: it => block(below: 1em, text(31pt, fill: accent, weight: "bold", it.body))
#let caption(body) = text(14pt, fill: quiet, body)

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

    #v(0.6em)
    #block(fill: accent.lighten(88%), inset: 0.8em, radius: 5pt, width: 100%)[
      *Our own challenge:* from a blunt tip to a confirmed O tip, with nobody watching.
    ]
  ],
  [
    #image("assets/scan.png", width: 100%)
    #caption[Cu(110), 30 nm wide. The dark bands are the oxide rows.]
  ],
)
#pagebreak()

// 2. The state machine
= One loop: sharpen, find a row, dip, check
#v(0.4em)
#align(center, {
  set text(19pt, weight: "bold", fill: white)
  let state(x, name, body, fill: built) = node(
    (x, 0), align(center, body), name: name, fill: fill, corner-radius: 6pt, width: 4.5cm, height: 2cm,
  )
  let says(body) = text(15pt, weight: "regular", fill: black, body)
  diagram(
    spacing: (1.65cm, 1.7cm),
    edge-stroke: 1.6pt + luma(70),
    state(0, <prep>)[Tip prep],
    state(1, <overview>)[Overview],
    state(2, <dip>)[Dip],
    state(3, <check>)[Check],
    state(4, <finger>, fill: missing)[Fingerprint],
    edge(<prep>, <overview>, "-|>"),
    edge(<overview>, <dip>, "-|>"),
    edge(<dip>, <check>, "-|>"),
    edge(<check>, <finger>, "-|>"),
    edge(<dip>, <dip>, "-|>", bend: 130deg, says[no change: \ deeper, next spot]),
    edge(<check>, (3, 1), (0, 1), <prep>, "-|>"),
    node((1, 0.72), says[failed: sharpen again], inset: 2pt),
    edge(<dip>, (2, 1), "-"),
    edge(<finger>, (4, 1.75), (0, 1.75), <prep>, "--|>", stroke: 1.6pt + missing, says[blunt the tip, make the next one], label-pos: 0.5, label-side: right),
  )
})
#grid(
  columns: (1fr, 1fr),
  column-gutter: 1.4cm,
  [
    #text(built)[*Built*] \
    One function decides every next step, so it can be tested without a microscope and extended state by state.
  ],
  [
    #text(missing)[*Missing*] \
    The fingerprint, the loop around it, and a real run: so far it only ran on a simulated microscope.
  ],
)
#pagebreak()

// 3. Two interesting problems
= Two problems that were harder than they look
#grid(
  columns: (1fr, 1fr),
  column-gutter: 1.6cm,
  [
    *Where are the rows?*
    #v(0.2em)
    #align(center, image("assets/rows-marked.png", height: 8.6cm))
    - Every pixel: row or not
    - Set on 70 scans by eye, an independent test is still open
  ],
  [
    *When to stop the fingerprint?*
    #v(0.2em)
    #align(center, {
      set text(14pt)
      let line = (8, 110, 178, 212, 280)
      lq.diagram(
        width: 11.2cm,
        height: 6.8cm,
        xlabel: [Scan line, the tip gets closer],
        ylabel: [Row contrast (Hz)],
        xlim: (0, 296),
        ylim: (-0.27, 0.15),
        legend: (position: bottom + left),
        lq.hlines(0.02, stroke: (paint: luma(90), dash: "dashed")),
        lq.vlines(204, stroke: 1.5pt + missing),
        lq.plot(line, (0.00, -0.02, 0.00, 0.05, 0.08), color: accent, stroke: 2pt, mark-size: 7pt, label: [on O]),
        lq.plot(line, (0.00, -0.05, -0.14, -0.21, -0.23), color: luma(130), stroke: 2pt, mark-size: 7pt, label: [on Cu]),
        lq.place(198, 0.115, align: right, text(missing)[*stop*]),
      )
    })
    - Stop once the rows turn brighter than the gaps
    - Tried on one scan, the threshold comes from the same one
  ],
)
#pagebreak()

// 4. The classifier
= Why there is no classifier yet
#grid(
  columns: (1.15fr, 1fr),
  column-gutter: 1.5cm,
  [
    #align(center, {
      set text(14pt)
      lq.diagram(
        width: 14.2cm,
        height: 5.4cm,
        xlabel: [Score: ripple across the rows / depth of the band],
        xlim: (0, 1.45),
        ylim: (0.4, 2.6),
        yaxis: (ticks: ((1, [O tip]), (2, [Cu tip])), subticks: none),
        grid: none,
        lq.rect(0.32, 0.4, width: 0.17, height: 2.2, fill: missing.lighten(75%), stroke: none),
        lq.plot((0.32, 1.36), (1, 1), color: accent, stroke: 9pt, mark: none),
        lq.plot((0.13, 0.24, 0.39, 0.49), (2, 2, 2, 2), color: luma(90), stroke: none, mark-size: 11pt),
      )
    })
    - Sharp Cu tips look like O tips
    - 57 scans with an O tip, but only 4 usable ones with Cu
    - So the fingerprint decides, and *its result becomes the label*
  ],
  [
    *Then, one score per scan line*
    + *By hand:* the ripple score above
    + *Learned:* a transformer that reads line by line

    #v(0.4em)
    #block(fill: accent.lighten(88%), inset: 0.8em, radius: 5pt, width: 100%)[
      On another surface (H:Si) it gets *0.86 AUROC after 16 of 128 lines*, so a bad scan could stop early.
    ]
    #v(0.2em)
    The transformer goes in only if it beats the simple score.
  ],
)
