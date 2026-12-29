#import "/report.typ": unnumbered

#unnumbered([Abstract], outlined: false)

The quality and interpretability of scanning probe microscopy (SPM) data critically depend on the tip termination.
Controlled functionalization provides reproducible contrast and makes surface structures comparable with computational modelling, but preparing a well-functionalized tip is time-consuming and strongly dependent on operator experience, limiting the reproducibility and throughput of SPM experiments.

We introduce rusty-tip, an open-source automation framework for scanning probe microscopes.
It addresses the controller through a typed, instrument-independent interface and logs every step, so that a run can be reconstructed from its log alone.
As a first application, we implemented a tip-conditioning routine that needs no image analysis: it applies bias pulses and judges the apex from the frequency shift of a qPlus sensor, read after each pulse.
A tip that reads sharp must hold at further sites, and optionally under bias sweeps, before the run ends; otherwise pulsing resumes.
On a Nanonis-controlled STM/NC-AFM, 106 runs on partially oxidized Cu(110) gave 53 confirmed sharp tips without operator intervention; the other 53 were stopped by the operator to change parameters.
The 41 completed runs that needed at least one pulse took a median of 11 pulses and 2.4 minutes.
In 14 runs the confirmation readings rejected a tip that had already reached the sharp window, and the routine went on to confirm a later one.
The criterion is a single scalar, with its sharp window set on one instrument and one surface; the framework is built so that image-based criteria and tip functionalization can take its place.
