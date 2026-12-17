# Speaker notes, two minutes

About 25 seconds a slide, a little more on the graph.

## 1. The problem

We brought our own challenge.
A scanning probe microscope sees much more with a single oxygen atom on its tip.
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
Our finder marks every pixel, even with dirt on the surface or rows that end inside the image.

## 4. When to stop the fingerprint

For the fingerprint we switch the feedback off and lower the tip while it scans.
Too far away we see nothing, too close we lose the atom.
So we stop once the rows turn brighter than the gaps.
That worked on one recorded scan, so we need more.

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

- Rows marked: `CuoxMaskFinder` of rusty-tip on the poster's scan `Cu(110)_bad.png`.
  The image has no height scale any more, so 200 pm from black to white was assumed; the rows come out nearly the same from 60 to 300 pm.
- Stop rule: one recorded constant-height scan, means over 17 lines each.
  The rule fires at line 204 with a threshold of 0.02 Hz, which was chosen on the same scan.
- Scores: labelled frames, see `docs/plans/image-checks.md` in rusty-tip.
- 0.86 AUROC: spm-transformer-rs, `RESEARCH.md` 3.10 to 3.12, on Gordon's H:Si data.
