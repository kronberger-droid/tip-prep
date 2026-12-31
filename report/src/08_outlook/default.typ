= Outlook <sec:outlook>

The routine of @sec:routine is a step towards reliable automated tip functionalization.
It is also the first application of a framework designed to carry most operating procedures of a scanning probe microscope.
Three directions follow: more reusable subroutines, access for agents, and criteria that judge an image.

== Reusable subroutines <sec:subroutines>

A solved problem should become a subroutine that other routines can call, not only a tool in the workbench.
The approach, the change of site and the validated $Delta f$ reading are already shared in this way.
The routine for an oxygen-terminated tip combines whole routines: it runs tip preparation, then dips the tip into CuO#sub[x] rows and checks the result.
It has run against the mock backend only.

Other solutions still have to follow.
Drift compensation is a routine of its own, saved operating points are a tool of the workbench, and tilt compensation is planned.
As subroutines, each could become a step of a longer routine.

An improvement then reaches every routine that uses the subroutine.
The same holds for safety: the harness already refuses unsafe commands (@sec:harness), and guards that still live in one routine, such as the safe-tip handling of @sec:outcomes, can move there.

The logs support this work.
Since every run can be reconstructed, parameter sweeps can run unattended, and a routine is improved by measuring it rather than by reasoning about it.
The same logs are a dataset from which pulse amplitude, polarity and timing can be optimized offline and ultimately learned @alldritt2022 @rashidi2018.

A backend for a second controller remains the test of whether a routine written here runs elsewhere (@sec:architecture-eval).

== Access for agents <sec:agents>

For an agent, the same subroutines are a set of tools with defined arguments, limits and a log.
Language-model agents already run experiments and operate instruments, imperfectly @boiko2023 @mandal2025.
Standards for giving them tools and for reaching laboratory hardware are being written @mcp2024 @mhs2026.

Such agents have also conditioned STM tips end to end after a brief apprenticeship @cheng2026.
They reached their limits where the effect of an action could not be observed directly, or where the agent's picture of the instrument did not contain the state that had changed @cheng2026.
The framework addresses both: the routine measures after every pulse instead of assuming its effect (@sec:routine), and the harness models the instrument's state once, for every caller (@sec:harness).

The read-only half of such access exists.
A control server answers requests from scripts and agents as JSON over a local socket, and a command-line tool wraps it.
A run can thus be analysed in few steps and without risk to the tip.
The acting half, routed through the same handles as a routine, does not exist yet.

Whether agents gain from such a toolbox can be tested.
The same task, first the analysis of a run and later a conditioning run against the mock backend, can be given to an agent with the toolbox and without it, and the steps, errors and outcomes compared.

== Image-based criteria <sec:image-criteria>

The criterion is the next thing to change.
Defined terminations such as CO @gross2009 or CuO#sub[x] @wiesener2024 require judging a structure in an image, not a single value, and so does STM, where no frequency shift is available.

The framework's place for such a judgement is an analyzer: a pure function over a scan image and its pixel size, with no access to the instrument.
The same code can thus run on a live frame, over archived data and in a test.
CuO#sub[x]-row detection is one, applied to archived and simulated images so far.

For a CuO#sub[x] tip, a promising criterion is its _fingerprint_: a close-up of the copper-oxide rows, scanned with the Z-controller off while the tip comes nearer step by step.
Once the surface oxygen repels the tip, the contrast across the rows inverts on the oxygen lines but not on the copper lines.
This tests the termination itself, not only the sharpness, and needs no training data.
The framework's check found the inversion in the two recorded scans of this kind it was run on, but it has not yet judged a tip on the instrument.

A more general judgement needs a classifier, a trained model consulted in the same place.
A prototype of the boundary to such a model exists outside the released code.
A trained model and the labelled frames to fit it are still missing.
A classifier depends less on the patterns of one surface if it uses what is known about it: step heights, lattice spacings, the agreement of forward and backward pass, the contrast.

Ideally, the criterion runs while scanning and reports a confidence for each line rather than a verdict per frame.
Operators judge this way from a few scan lines, and a classifier over a rolling window of scan lines has identified the tip state from a small fraction of an image @gordon2020.
