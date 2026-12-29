// Martin's draft of 2026-12-29, reworked with Claude. Sources: runs, rejected tips and withdrawals
// @sec:hardware-results; untaken paths @tab:coverage; operating points and
// logs chapter 3; readings at the PLL limit and parameters @sec:limitations.

= Conclusion <sec:conclusion>

The frequency shift of a qPlus sensor, used as the criterion for tip sharpness in a loop of pulsing, repositioning and measuring, was sufficient to condition a tip without operator intervention.
Of 106 runs, 53 ended with a confirmed sharp tip; the operator stopped the other 53 to change parameters.
In 14 of the completed runs, a tip that had reached the sharp window failed the readings at the next sites, so a single good reading is not enough to call a tip sharp.
The tip was withdrawn after completed and stopped runs on the instrument; exhausted budgets and faults were tested against a simulated one.

The routine is the first application of a framework that is not limited to tip preparation.
The same framework already compensates piezo drift and switches between complete operating points, with controller, bias and scan settings applied in one step, and further repetitive tasks can be added in the same way.
Every run is recorded in a log from which it can be reconstructed and each decision retraced.
All run statistics in this report were computed from these logs alone, and they also exposed a weakness of the routine: it accepted readings at the limit of the PLL controller's range.

These results hold for one instrument and one surface.
The link between the frequency shift and image quality rests on operator experience and was illustrated, not calibrated.
The sharp window and the pulse parameters have to be chosen for the instrument and surface at hand; good defaults help, but a single setting for all systems is neither expected nor intended.
Whether the routine itself carries over to another vendor's controller is still untested.
The next step is a criterion that judges the image itself, which defined tip terminations require (@sec:outlook).
Until then, a sharp tip on this system no longer needs an operator to watch over every pulse.
