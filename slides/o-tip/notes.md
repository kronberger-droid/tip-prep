# Speaker notes, two minutes

About 20 seconds a slide.

## 1. The task

We want to turn a blunt tip into a CuOx tip, with nobody watching.
That is a copper tip that ends in a single oxygen atom.
It picks the oxygen up from copper that is partly covered with stripes of copper oxide.
And this is what it is for: on aluminium oxide, a copper tip shows triangles, a CuOx tip shows single atoms.

## 2. The frequency shift

Our tip vibrates, and the surface changes its frequency.
That change is delta f, our main signal.
A blunt tip feels a strong pull, a sharp one only a weak pull.
Very close, the pull turns into a push, and delta f rises again.

## 3. The state machine

Tip prep makes the tip sharp.
Then we find a copper oxide stripe, touch it to pick up an oxygen atom, and check the tip.
The fingerprint is a close-up scan that shows whether the oxygen is really there.
Green exists, red is what we build.

## 4. The classifier

A classifier would only save time, so we skip it for now, and every fingerprint gives us one more labelled scan to train it later.

If somebody asks:

- Why not train it now? A sharp copper tip can look like a CuOx tip: the simple score gives 0.13 to 0.49 for Cu tips and 0.32 to 1.36 for CuOx tips.
- Which one then? A simple score set by hand first, then a transformer, if it beats the score (see the backup slides).
- Why a transformer? It can judge a scan before it is finished. On another surface (H:Si) it reaches 0.86 AUROC after 16 of 128 lines.
- Has the labelling been tried? No, it needs the fingerprint first. While collecting, every tip gets one, also those that look like metal.

## 5. Finding the copper oxide stripes

We had no detector for the stripes, so we build one.
We level the scan, find the direction, remove dirt and single atoms, and what is left are dark troughs: our stripes.

## 6. Stop 1: the oxygen pushes back

(Five clicks: the window moves down the scan.)

During the fingerprint the tip comes closer line by line.
Along a row, oxygen and copper alternate, so we can sort the lines: bright is oxygen, dark is copper.
First both show the same pattern across the rows, so their correlation is close to one.
When the oxygen pushes back, its pattern flips and the correlation drops below zero: we stop.

If somebody asks:

- How do you know which line is O? We do not see the element. The mean of every line goes up and down with the known period of 0.361 nm, here 18 lines. We fit that wave: lines near its top count as O, lines near its bottom as Cu, and the 40% in between are left out. That bright means O is known from the literature on CuOx tips.
- What is in r? Two curves across the rows, the average O line and the average Cu line, without their smooth background. r says how well the one follows the other, in shape only. It is no force, no height and no frequency.
- Does a negative r prove that oxygen pushes? Not alone. If O and Cu were swapped, r would be the same. It proves that the two kinds of line show opposite patterns. That it is the oxygen comes from the brightness and the literature.
- Why not a limit in Hz? The strength of the ripple changes with the tip, the amplitude and the distance, the flip does not need a number in Hz.
- What if it never flips? Then this rule never stops the scan, so a limit on how close the tip may come is needed too.

## 7. Stop 2: the tip changed

Here the stripe suddenly vanishes: the tip has changed.
The signal on the bare copper jumps, although nobody moved the tip.
Both rules are a first version, tried on recorded scans.
Next we run the whole loop in simulation, then on the microscope.

If somebody asks:

- Stripes or rows? A stripe is the wide band, several nm across. The rows are the single Cu-O chains in it, 0.51 nm apart.

## Backup: pull requests and agents

If somebody asks: most of the code was written by Claude, in several sessions at the same time.
First we wrote the plan and merged the types that everybody needs.
Then every session got a one-page handoff and its own part.
They cannot see each other's chat, so everything they share has to be in a file: the plan, the handoff, and a log of decisions.
In the end a fresh session reviewed all of it together, and that led to ten more pull requests.
The agents were fast, the waiting was for a person.

## Backup: the two networks

If somebody asks: both read the scan while it is being made, and both start with a CNN.
The LSTM network looks at windows of 20 lines and hands one state from window to window.
The transformer takes every line alone and looks back at all earlier lines, so it can answer from the first line on.

## Backup: settings as extra input

If somebody asks: this is an idea, it is not built.
Bias, amplitude and setpoint change how a scan looks, and every saved scan carries them.
In training we hide them at random, so the model also works without them.
The loop has to vary the settings, but in the same way for good and bad tips, otherwise the settings give away the answer.

## Where the numbers are from

- Surface: Cu(110) with the oxygen added-row reconstruction, (2×1)O, named "partially oxidized Cu(110)" as on our poster.
- Name: "oxygen-terminated copper tip", short "CuOx tip", as in the papers of Mönig et al. who introduced it.
- Al2O3 pictures: Figure S2 A and B of Hütner et al., arXiv:2405.19263 (CC BY 4.0), published in Science 385, 1241 (2024), cropped and with a new scale bar.
  The two were not taken with the same settings: 80 pm and -0.8 V with the Cu tip, 500 pm and -2.7 V with the CuOx tip.
  The paper itself puts the change in contrast down to the tip.
- Only a CuOx tip? A comparison of metal, CO, Xe and CuOx tips on oxidised Cu(110) found a clear contrast between Cu and O only for CuOx (Schulze Lammers et al., Nanoscale 2021, summed up in arXiv:2402.11045).
  On Al2O3 the figure only compares it with a Cu tip.
- Stop 1: the same paper reads its fingerprint scan this way, with repulsive (bright) O and attractive (dark) Cu while the tip comes closer.
- Stripes, from `tip_dataset`: `Zeolite_A02_0006`, a Cu tip, 30 nm.
  The marking is the real output of `CuoxMaskFinder` in rusty-tip.
  It misses the narrow stripe at the left edge, a known limit.
- "No detector": rusty-tip got a first one for exported images in March 2026, the one for scan files shown here is from December 2026.
- Detector steps: in the order of `src/analyzer/cuox_mask.rs` in rusty-tip.
  1. Level: least-squares plane through the largest terrace, outliers dropped in 10 rounds. Also tried with the scan lines aligned (median of differences), and the clearer result wins.
  2. Direction: the angle where the troughs add up to the most, first in steps of 2°, then 0.25°.
  3. Dirt: a grey opening along the rows, only where a spot stands out by more than 30 pm.
  4. Atoms: a grey opening across the rows, just wider than the row spacing of 0.51 nm.
  5. Troughs: windows of 1.5 to 12 nm, the best by depth times the root of the width.
  6. Join: majority over 4 nm along the rows, then connected regions, cut at half depth.
  It was tuned by eye on 70 scans, and a test on new ones is still open.
- The Δf curve is a sketch, not a measurement.
- Fingerprint: `SFig4_Al2O3(0001)_B3_103`, 3 August 2023, not part of `tip_dataset`.
  The tip comes 319 pm closer.
  Every line is shown against the bare Cu on the right.
- Oxygen trigger: the window holds the last two Cu-O periods (36 lines) over three rows and their edge.
  Every line loses its smooth background, then the mean O line is correlated with the mean Cu line.
  It stops once the correlation stays below 0 for a full period (18 lines) and the ripple is above the noise: 2.5 times on the O lines, 3 times on the Cu lines.
  The correlation is Pearson's, so only the shape counts and not how strong the ripple is.
  Here it goes from +0.98 to -0.90, is below 0 for good from line 203 and fires at line 221.
  It needs no limit in Hz, and works with one row and its edge too (line 223).
- On 43 close-ups of the dataset that are long enough, it fires on one (with one row): `MgAl2O4(001)_D01_0172`, labelled "Worked", where the bright O lines are visible by eye.
- Tip-change example: `MgAl2O4(111)_A02_0035` from `tip_dataset`, a jump of about 1 Hz at line 107, with noise of 0.013 Hz.
  The step around line 75 is the operator moving 10 pm closer, and it does not count.
- Tip-change trigger: the bare Cu jumps by more than 0.1 Hz and 6 times the noise while the height stands still.
  It fires on 10 of 56 close-ups and on none of the 16 labelled "Worked".
- Both were set on these same recordings, so a test on new ones is missing.
- Scores: labelled frames, see `docs/plans/image-checks.md` in rusty-tip.
- 0.86 AUROC: spm-transformer-rs, `RESEARCH.md` 3.10 to 3.12, on Gordon's H:Si data.
- LSTM network: Gordon et al., arXiv:1907.13401 (2020), section 3.3.
  A VGG-like 2D CNN (32, 64, 128 filters, two layers each) on a window of 20 lines, an LSTM in front of the last dense layer, 4 tip states.
  The layers are in the supplement, figure "network structures", drawn for a window of 30 lines.
  The paper writes "256 hidden layers": its LSTM kernel of 896 x 1024 means 256 units, since there are four gates.
  The sizes on the arrows are worked out, not printed there: first convolution unpadded, the others padded, which gives exactly the 896 inputs of the LSTM.
  The same layers give 1 469 412 parameters, 1 180 672 of them in the LSTM.
  0.960 AUROC and 0.847 balanced accuracy at the full scan.
- Transformer: `CausalLineEncoder` in spm-transformer-rs, `docs/ARCHITECTURE.md`.
  Three 1D convolutions (32, 64, 128 channels), 8 positions per line into one token of 128 numbers, 3 layers with 4 heads, causal mask, 757 956 parameters, 594 816 of them in the transformer layers, plus 256 for the height range.
  The height range of each line goes in as one extra number, since the line itself is scaled.
  0.926 AUROC and 0.753 balanced accuracy at the full scan, `RESEARCH.md` 3.10.
- Same dataset, other test images: the 648 test images of the paper were never published, so we cut our own test set from the published file.
  We did not rebuild the LSTM, its 0.960 is from the paper.
  What we rebuilt is Gordon's plain CNN on the full image: 0.932 on our test images, 0.963 in the paper.
  Each network is about level with the CNN on its own test images, which only hints that the two are close.
- Both were trained on H:Si(100) with 4 tip states. For the CuOx tip the last layer would have two classes, and the network has to be trained again.
- The layer drawings leave out the activations (ReLU after each convolution, GELU in the transformer) and the dropout.
- Settings: read from the headers of all 131 scans in `tip_dataset`, which all carry bias, scan size, setpoint and amplitude.
  The temperature is 290 K in every file, so it says nothing, and the surface is only in the file name.
  The comment can name the tip ("Cu tip -0.5 Hz"), so it must not go into the model.
- Why the dataset cannot be used for it: 1 V bias appears only with Cu tips (3 of 8), 300 pm amplitude only with CuOx tips (57 of 123), and all scans of 4 and 5 nm are CuOx.
- Pull requests: GitHub, `kronberger-droid/rusty-tip`, read on 17 December 2026.
  The 25 are #74, #76 to #82, #85 to #97 and #99 to #102, opened from 16 December 11:32 on and all merged by 17 December 13:30.
  #81 and #85 are the same work: the first was merged into the wrong branch. Without it, 15 027 lines were added and 2 005 removed, with a median of 354 changed lines.
  Opened to merged is not working time, since a pull request is opened when the work is mostly done.
  All 25 carry a marker for the use of AI: the code was written by Claude, and either read by Martin or only checked by running it.
- Agents: four handoffs (guards, simulator, score per line, transformer) of 340 to 530 words, written on 16 December after the shared types were merged.
  The score per line never became part of the program: its types were removed again in #102.
- What went wrong: from the log in the context repo, entries of 16 and 17 December.
