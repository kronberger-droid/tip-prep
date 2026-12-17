# Speaker notes, two minutes

About 20 seconds a slide.

## 1. The problem

We brought our own challenge.
This is the same surface, once with a copper tip and once with a single oxygen atom on it.
Today somebody makes that tip by hand.
We want to get there with nobody watching.

## 2. The frequency shift

Our tip vibrates, and the surface changes its frequency.
That change is delta f, and it is our main signal.
A blunt tip feels a strong pull, a sharp one only a weak pull.
Very close to the surface the pull turns into a push, and delta f rises again.

## 3. The state machine

Tip prep makes the tip sharp.
Then we find a copper oxide row, touch it to pick up an oxygen atom, and check the tip.
The fingerprint is a close-up scan that shows whether the oxygen is really there.
Green exists, red is what we build.
Yellow is a classifier that we skip for now.

## 4. The classifier

Why skip it?
It would only save time, since the fingerprint decides anyway.
But every fingerprint labels the scan before it, so the loop collects the training data by itself.
Then a transformer has to beat a simple score.

If somebody asks:

- Why not train it now? A sharp copper tip can look like an oxygen tip: the simple score gives 0.13 to 0.49 for copper and 0.32 to 1.36 for oxygen.
- Why a transformer? It can judge a scan before it is finished. On another surface (H:Si) it reaches 0.86 AUROC after 16 of 128 lines.
- Has the labelling been tried? No, it needs the fingerprint first. While collecting, every tip gets one, also those that look like metal.

## 5. Finding the copper oxide rows

We had no detector, so we build one.
We level the scan and find the direction of the rows.
Then we remove dirt, smooth out the atoms, look for dark troughs, and join them into rows.

## 6. When to stop the fingerprint

(Five clicks: the window moves down the scan.)

During the fingerprint the tip comes closer line by line.
First, oxygen and copper show the same pattern.
Then the oxygen pushes back and its pattern flips: we stop.
We also stop if the signal jumps, since then the tip has changed.

## Where the numbers are from

All scans are from `tip_dataset`.

- Cu tip and O tip: `MgAl2O4(111)_A02_0039` and `_0044`, 24 April 2025, 10:15 and 13:26, both 30 nm at -0.2 V, cut to 10 nm.
- Rows: `Zeolite_A02_0006`, a Cu tip, 30 nm.
  The marking is the real output of `CuoxMaskFinder` in rusty-tip.
  It misses the narrow row at the left edge, a known limit.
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
  It stops once the correlation stays below 0 for half a period and the ripple is above the noise.
  Here it goes from +0.98 to -0.90 and fires at line 221.
  It needs no limit in Hz, and works with one row and its edge too (line 223).
- On 43 close-ups of the dataset that are long enough, it fires on one (with one row): `MgAl2O4(001)_D01_0172`, labelled "Worked", where the bright O lines are visible by eye.
- Tip-change trigger: the bare Cu jumps by more than 0.1 Hz and 6 times the noise while the height stands still.
  It fires on 10 of 56 close-ups and on none of the 16 labelled "Worked".
- Both were set on these same recordings, so a test on new ones is missing.
- Scores: labelled frames, see `docs/plans/image-checks.md` in rusty-tip.
- 0.86 AUROC: spm-transformer-rs, `RESEARCH.md` 3.10 to 3.12, on Gordon's H:Si data.
