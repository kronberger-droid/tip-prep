# Speaker notes, two minutes

About 25 seconds a slide, a little more on the graph.

## 1. The problem

We brought our own challenge.
This is the same surface on the same day, once with a copper tip and once with a single oxygen atom on it.
Today somebody makes that tip by hand: pulse, dip, look at the scan, and start again.
We want to go from a blunt tip to a confirmed oxygen tip with nobody watching.
We build it on rusty-tip, our open library for automating these microscopes.

## 2. The state machine

Tip prep makes the tip sharp.
Then we scan, find a row, dip into it, and check whether the tip still scans well.
If not, it dips deeper or goes back to tip prep.
Green is built, but only ran on a simulated microscope so far.
Red is missing: the fingerprint, which confirms the oxygen, and the loop for tip after tip.
Yellow is a classifier that would send a metal tip straight back to the dip.
The loop works without it, so we skip it for now.

## 3. Where are the rows?

The oxygen sits in these dark rows, so we have to hit one.
We started without a detector, so we built one.
It marks every pixel as row or not, even on a tilted and dirty surface.

## 4. When to stop the fingerprint

(Five clicks: the window moves down the scan.)

For the fingerprint we switch the feedback off and lower the tip while it scans.
At first, the oxygen lines and the copper lines show the same pattern.
Then the oxygen starts to repel, and its pattern flips.
That is where we stop.
We also stop if the tip changes.
So far we only tried this on recordings.

## 5. The classifier

Why no classifier yet?
It would only save time, since the fingerprint decides anyway.
And we only have four usable copper scans to train it on.
But every fingerprint labels the scan before it, so the loop collects the training data by itself.
Then a transformer that reads line by line has to beat a simple score.

If somebody asks:

- Why not train it now? A sharp copper tip can look like an oxygen tip: the simple score gives 0.13 to 0.49 for copper and 0.32 to 1.36 for oxygen.
- Why a transformer? It can judge a scan before it is finished. On another surface (H:Si) it reaches 0.86 AUROC after 16 of 128 lines.
- Has the labelling been tried? No, it needs the fingerprint first. While collecting, every tip gets one, also those that look like metal.

## Where the numbers are from

All scans are from `tip_dataset`.

- Cu tip and O tip: `MgAl2O4(111)_A02_0039` and `_0044`, 24 April 2025, 10:15 and 13:26, both 30 nm at -0.2 V, cut to 10 nm.
- Rows: `Zeolite_A02_0006`, a Cu tip, 30 nm.
  The marking is the real output of `CuoxMaskFinder` in rusty-tip.
  It misses the narrow row at the left edge, a known limit.
- Started without a detector: the first one came into rusty-tip in March 2026, the one shown here in December 2026.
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
