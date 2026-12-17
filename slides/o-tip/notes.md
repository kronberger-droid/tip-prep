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

(Five clicks: the line moves down the scan and its profile joins the plot.)

For the fingerprint we switch the feedback off and lower the tip while it scans.
Far away the profile is flat.
Closer, the single rows appear.
But too close, and we lose the atom.
When it is enough is still open: our first rule worked on one scan, but not on most others.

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
- Fingerprint: `MgAl2O4(001)_F03_0178`, labelled "Worked".
  Each profile is the mean of three lines on a Cu line (the dark spots), forward and backward.
- First stop rule: stop once the rows turn brighter than the gaps on the O lines, by more than 0.02 Hz.
  It fired on the scan it was set on (`SFig4_Al2O3(0001)_B3_103`).
  On the 43 close-ups with a clear ripple it fired in 12, and in 4 of the 13 labelled "Worked".
  The ripple on the Cu lines grew in 42 of the 43.
  This was a quick check with band edges found automatically, not a full test.
- Scores: labelled frames, see `docs/plans/image-checks.md` in rusty-tip.
- 0.86 AUROC: spm-transformer-rs, `RESEARCH.md` 3.10 to 3.12, on Gordon's H:Si data.
