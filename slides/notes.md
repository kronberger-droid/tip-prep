# Speaker notes, two minutes

About 30 seconds a slide.

## 1. The problem

We brought our own challenge.
A scanning probe microscope sees much more with a single oxygen atom on its tip.
Today somebody makes that tip by hand: pulse, dip, look at the scan, and start again.
The oxygen sits on our surface, in these dark rows.
We want to go from a blunt tip to a confirmed oxygen tip with nobody watching.

## 2. The state machine

Tip prep makes the tip sharp.
Then we scan, find a row, dip into it, and check whether the tip has changed and still scans well.
If not, it goes deeper, to the next spot, or back to tip prep.
One function decides all of that, so we can test it without a microscope and add states to it.
Green is built, but only ran on a simulated microscope so far.
Missing are the fingerprint, which confirms the oxygen, and the loop for tip after tip.

## 3. Two interesting problems

First, where are the rows?
Our finder marks every pixel, even for rows that end inside the image.
Second, the fingerprint: we switch the feedback off and lower the tip while it scans.
When do we stop?
Once the rows turn brighter than the gaps between them.
That worked on one recorded scan, so we need more.

## 4. The classifier

The obvious idea is a network that says copper or oxygen.
We left it out for now, since a sharp copper tip looks like an oxygen tip, and we only have four usable copper scans.
The fingerprint is the better judge, and it gives us the labels.
With those we compare a simple score per line with a transformer that reads line by line.
It could stop a bad scan early, but it has to beat the simple score first.

## Where the numbers are from

- Rows marked: `CuoxMaskFinder` of rusty-tip on the poster's scan `Cu(110)_bad.png`.
  The image has no height scale any more, so 200 pm from black to white was assumed; the rows come out nearly the same from 60 to 300 pm.
- Stop rule: one recorded constant-height scan, means over 17 lines each.
  The rule fires at line 204 with a threshold of 0.02 Hz, which was chosen on the same scan.
- Scores: labelled frames, see `docs/plans/image-checks.md` in rusty-tip.
- 0.86 AUROC: spm-transformer-rs, `RESEARCH.md` 3.10 to 3.12, on Gordon's H:Si data.
