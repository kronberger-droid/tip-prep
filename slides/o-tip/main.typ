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
  grid(
    columns: (1fr, auto),
    align: bottom,
    text(17pt, datetime.today().display("[month repr:long] [day], [year]")),
    image("assets/rusty-tip.svg", width: 4.2cm),
  )
})

#title-slide
#counter(page).update(1)

// 1. The problem
= The task: make a #cuox tip
#let panel(name, body) = [#scan("assets/al2o3-" + name + "-tip.png", 9.2cm, 6.39, 2) #align(center, body)]
#grid(
  columns: (1fr, auto),
  column-gutter: 1.3cm,
  align: horizon,
  [
    #text(29pt)[From a blunt tip to a #cuox tip, *with nobody watching*.]

    #v(0.6em)
    A #cuox tip is a copper tip that ends in a *single oxygen atom*.
  ],
  [
    #grid(
      columns: 2,
      column-gutter: 0.4cm,
      panel("cu")[*Cu tip*], panel("cuox")[*#cuox tip*],
    )
    #v(0.1em)
    #align(center, caption[
      The same surface, Al#sub[2]O#sub[3]\(0001): the #cuox tip tells O (bright) from Al (dark). \
      #text(12pt)[Cropped from Hütner et al., arXiv:2405.19263 (CC BY 4.0); _Science_ *385*, 1241 (2024).]
    ])
  ],
)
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
    says((2.2, -1.5), color: planned)[Cu tip: dip again],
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
    - Today: 57 scans with a #cuox tip, 4 usable with a Cu tip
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
  [= Stop the fingerprint: the oxygen pushes back]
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
    }),
    {
      set text(15pt)
      let x = range(now.o.len()).map(k => k * finger.step_nm)
      lq.diagram(
        width: 9.2cm,
        height: high,
        title: [Average lines in the window],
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
        title: [Correlation $r$ of the two],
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
    [*Window:* the last 36 lines, a few rows and their edge],
    [*Average* the lines on O and the lines on Cu],
    [*Correlate:* \ #box[$r = 1$] same pattern, \ #box[$r = -1$] opposite],
    [*Stop* when $r < 0$ for a full O--Cu period],
  )
  pagebreak()
  if i < finger.steps.len() - 1 { counter(page).update(n => n - 1) }
}

// 7. Stop 2
= Stop the fingerprint: the tip changed
#let change = json("assets/tip-change.json")
#{
  let wide = 11.6cm
  let high = 7.6cm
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
        lq.place(77, -3.74, align: left + horizon, text(15pt, fill: quiet)[moved closer]),
      )
    },
  )
  v(0.2em)
  recipe(
    [*Average* the bare Cu on both sides of the rows],
    [*Compare* three lines before with three lines after],
    [*Stop* at a jump above 0.1 Hz and 6 times the noise, if the height stayed the same],
  )
}

#metadata(none) <last>

#title-slide

// Backup, after the end slide. Both networks have the same four stages, so they
// are drawn as two rows; the memory is unrolled over the scan.
#page(footer: align(right, text(15pt, fill: ink)[Backup]))[
  = Backup: two networks that read a scan line by line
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
    says((17.98cm, 1.35cm), color: missing)[*LSTM*, 256 units: one state is handed on],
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
    says((17.98cm, -5.7cm), color: built)[*Attention*, 3 layers: looks back at every line],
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
    [First answer], [after 20 lines], [after the first line],
    [Memory], [one state, rewritten at every step], [all earlier lines stay available],
    [Neighbouring lines], [seen together, as a small image], [compared by the attention],
    [AUROC, full scan], [0.960 #text(fill: quiet)[(plain CNN: 0.963)]], [0.926 #text(fill: quiet)[(plain CNN: 0.932)]],
  )
  #caption[Same dataset, H:Si(100), but each column has its own test images: compare with the plain CNN, not across.]
]
