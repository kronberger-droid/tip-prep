= Outlook <sec:outlook>

The routine of @sec:routine is a step towards reliable automated tip functionalization.
It is also the first application of a framework designed to carry most operating procedures of a scanning probe microscope.
Further work concerns more reusable subroutines, access for agents, and criteria that judge an image.

== Reusable subroutines <sec:subroutines>

The solution to a recurring task should be available to other routines as a subroutine, not only to the operator as a tool of the workbench.
Routines already share the approach, the move to a fresh site and the $Delta f$ reading with its measurement gates.
The routine for an oxygen-terminated tip combines whole routines: it runs tip preparation, then dips the tip into CuO#sub[x] rows and checks the result.
So far, it has run against the mock backend only.

Other tasks are not combined in this way yet.
Drift compensation runs as a routine of its own, saved operating points are a tool of the workbench, and tilt compensation is planned.
Each of them could become a step of a longer routine.

An improvement to a subroutine benefits every routine that uses it.
The same holds for safety.
The harness already refuses unsafe commands (@sec:harness), and guards that are still part of a single routine, such as the safe-tip handling of @sec:outcomes, can be moved there.

Since every run can be reconstructed from its log, parameter sweeps can run unattended, and changes to a routine can be judged by measured results.
The same logs are a dataset from which pulse amplitude, polarity and timing can be optimized offline and ultimately learned @alldritt2022 @rashidi2018.

A backend for a second controller remains the test of whether a routine written here runs elsewhere (@sec:architecture-eval).

== Access for agents <sec:agents>

An agent could use the same subroutines as tools with defined arguments, limits and a log.
Language-model agents already run experiments and operate instruments, though imperfectly @boiko2023 @mandal2025.
Standards for giving them tools and for reaching laboratory hardware are being written @mcp2024 @mhs2026.

Such agents have also conditioned STM tips end to end after a brief apprenticeship @cheng2026.
They reached their limits where the effect of an action could not be observed directly, or where the agent's picture of the instrument did not contain the state that had changed @cheng2026.
The framework addresses both: the routine measures after every pulse instead of assuming its effect (@sec:routine), and the harness models the instrument's state once, for every caller (@sec:harness).

The read-only half of such access exists.
A control server answers requests from scripts and agents as JSON over a local socket, and a command-line tool wraps it.
A run can thus be analysed in few steps and without risk to the tip.
The acting half, routed through the same handles as a routine, does not exist yet.

Whether agents benefit from such a toolbox can be tested.
The same task, first the analysis of a run and later a conditioning run against the mock backend, can be given to an agent with the toolbox and without it, and the steps, errors and outcomes compared.

== Image-based criteria <sec:image-criteria>

Defined terminations such as CO @gross2009 or CuO#sub[x] @wiesener2024 require judging a structure in an image, not a single value.
The same holds for STM, where no frequency shift is available.

In the framework, such a judgement belongs in an analyzer: a pure function over a scan image and its pixel size, with no access to the instrument.
The same code can thus run on a live frame, over archived data and in a test.
The detection of CuO#sub[x] rows is one example, so far applied to archived and simulated images only.

A CuO#sub[x] tip can be verified by its _fingerprint_, the specific contrast of the copper-oxide rows in an image taken at constant height @moenig2027.
The framework takes it as a close-up with the Z-controller off, while the tip comes nearer step by step.
Once the surface oxygen repels the tip, the contrast across the rows inverts on the oxygen lines but not on the copper lines.
This tests the termination itself, not only the sharpness, and needs no training data.
The framework's check for this inversion found it in both recorded scans in which the tip approaches the rows, but it has not yet judged a tip on the instrument.

A more general judgement needs a classifier, a trained model that takes the place of such a function.
A prototype of the boundary to such a model exists outside the released code.
A trained model and the labelled frames to fit it are still missing.
A classifier would depend less on the patterns of one surface if it used what is known about it: step heights, lattice spacings, the agreement of forward and backward pass, the contrast.

Ideally, the criterion runs while scanning and reports a confidence for each line instead of one result per frame.
Operators judge this way from a few scan lines, and a classifier over a rolling window of scan lines has identified the tip state from a small fraction of an image @gordon2020.
