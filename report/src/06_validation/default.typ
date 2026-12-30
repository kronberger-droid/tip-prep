#import "/report.typ": flex-caption
#import "/lib.typ": drawn, todo
#import "/theme.typ" as th
#import "fig_effort.typ": effort-figure
#import "fig_readings.typ": readings-figure

= Results <sec:validation>

The routine ran on a Nanonis-controlled instrument for STM and non-contact atomic force microscopy (NC-AFM) with a qPlus sensor @nanonis, on partially oxidized Cu(110), from 15 September to 6 October 2026.
All runs used the rusty-tip 0.5 development line (@sec:framework), thirteen source revisions in all, each recorded in its log.
The statistics below cover the 106 runs that completed or were stopped by the operator.
A further 86 logs from September and October 2026 are not counted, since they end in an error or without a recorded outcome; most of them date from commissioning.
This chapter reports what was observed; @sec:discussion interprets it.

== Frequency shift as an indicator of tip quality <sec:proxy-validation>

The results of the routine are only as meaningful as the quantity it optimizes.
@fig:proxy shows constant-current images of partially oxidized Cu(110) taken with three apexes on three separate days, independent of the conditioning runs.
Ordered by the apex's frequency shift, from $-1.8$ Hz to $-0.6$ Hz, they illustrate how $Delta f$ tracks the images an operator would judge by.
The $-0.6$ Hz apex resolves the oxide rows that the $-1.8$ Hz apex blurs, and the stripe edges sharpen from (a) to (c).
The three images were taken at different bias and current.

#figure(
  drawn({
    set text(size: 10pt)
    grid(
      columns: 3,
      column-gutter: 2mm,
      row-gutter: 2.5mm,
      image("fig_cu110_bad.png"),
      image("fig_cu110_okay.png"),
      image("fig_cu110_good.png"),

      [(a) $Delta f = -1.8$ Hz],
      [(b) $Delta f = -1.0$ Hz],
      [(c) $Delta f = -0.6$ Hz],
    )
  }),
  caption: flex-caption(
    [
      Constant-current STM images of partially oxidized Cu(110), $30 times 30$ nm, taken with three apexes on three separate days.
      (a) $+1.0$ V, $100$ pA; (b) $-0.5$ V, $105$ pA; (c) $-0.2$ V, $100$ pA.
      The frequency shift is that of the apex in each image.
    ],
    [STM images of partially oxidized Cu(110) taken with three apexes],
  ),
) <fig:proxy>

== Unattended conditioning runs <sec:hardware-results>

Of the 106 runs, 53 completed with a confirmed sharp tip and 53 were stopped by the operator to change parameters.
Until the live configuration reload of @sec:events was available, a different window or pulse strategy meant stopping and restarting the run.
The reload was used in one run.
All 106 runs, completed and stopped alike, ended with the tip withdrawn and a coarse Z retract.
Twelve completed runs found the tip already sharp and confirmed it without a pulse.

The other 41 completed runs needed 1 to 228 pulses (median 11) and $0.6$ to $34$ min (median $2.4$ min, @fig:effort).
Their first readings spanned the frequency-shift range from one limit to the other, with a median of $-4.0$ Hz.
@fig:run shows the course of a typical run.
For 46 pulses, $Delta f$ scattered between a few hertz and the edge of the range, with no trend towards the window.
Then a single pulse brought the tip inside it, and all three confirmation readings held.

#figure(
  drawn(effort-figure()),
  caption: flex-caption(
    [
      Pulses and duration of the 41 completed runs that needed a pulse, one dot per run, on logarithmic axes; dashed lines mark the medians.
      The ringed run is that of @fig:run.
      Twelve further runs completed without a pulse.
    ],
    [Pulses and duration of the completed runs],
  ),
) <fig:effort>

#figure(
  drawn(image(th.variant("fig_run.pdf"), width: 85%)),
  caption: flex-caption(
    [
      Run of 25 September 2026, with $plus.minus 8$ V pulses whose polarity reverses on every third pulse, and a sharp window from $-1.5$ to $0$ Hz.
      Top: frequency shift after each pulse, on an axis that is linear within $plus.minus 1$ Hz and logarithmic beyond.
      Bottom: the pulse that followed each reading.
      The tip reached the window after 47 pulses and $6.4$ min.
    ],
    [A conditioning run of 25 September 2026],
  ),
) <fig:run>

The confirmation readings rejected tips that had reached the window.
In 14 of the 53 completed runs, at least one reading inside the window failed to hold at the next sites.
This happened 25 times in total and up to four times in one run.
Each time, the routine resumed pulsing and later confirmed a tip.

The runs covered a range of parameters (@tab:run-params); the stepping strategy was not used.
The 67 runs with the linear strategy did not pulse as @sec:pulse describes.
An error in the code, corrected only after the runs, inverted the mapping inside the clamp: the hardest pulses fell next to the sharp window and the gentlest at the far end.
The stability test was enabled in four runs and ran in one, on a tip sharp from the start.
Its reading went from a baseline of $-1.26$ Hz to $-1.19$ Hz.
This change of $0.07$ Hz lay within a tolerance of $1.0$ Hz, and the tip was classified stable.
With no failed stability test, the maximum-voltage pulse of @sec:criteria-applied never fired on the instrument.

#figure(
  table(
    columns: 3,
    align: (left, left, right),
    table.header[Parameter][Value][Runs],
    table.cell(rowspan: 4)[Sharp window, lower bound],
    [$-1.0$ Hz], [3],
    [$-1.2$ Hz], [16],
    [$-1.5$ Hz], [74],
    [$-2.0$ Hz], [13],
    table.cell(rowspan: 2)[Pulse strategy],
    [fixed, $5$ to $8$ V], [39],
    [linear, between $2$ and $9$ V], [67],
    table.cell(rowspan: 2)[Polarity reversed every $n$-th pulse],
    [$n = 3$, $5$ or $6$], [44],
    [$n = 10$], [61],
    [Stability test enabled], [], [4],
    [Coarse steps per reposition],
    [3 per lateral axis, coarse Z retract 3],
    [106],
    [Settling after the landing], [$1$ s], [106],
  ),
  caption: flex-caption(
    [
      Parameters of the 106 counted runs.
      The upper bound of the window was $0$ Hz throughout; one run used no polarity reversal.
    ],
    [Parameters of the counted runs],
  ),
) <tab:run-params>

Some of the readings the routine used did not measure the frequency shift.
Of 4430 readings, 520 ($11.7 %$) lay beyond $plus.minus 76$ Hz, 494 of them at exactly $plus.minus 76.29$ Hz and one at $152.59$ Hz.
These are limits of the PLL controller's range, and readings at them are called railed in what follows.
A railed reading marks a frequency shift beyond what the PLL follows, possibly from a tip tapping the surface.
Of the 494, 446 were negative and 48 positive; a positive frequency shift of that size indicates an insulating tip.
All 494 passed both measurement gates of @sec:measurement.
A further 290 readings failed the measurement gates on every retry and were used anyway (@fig:readings).

#figure(
  drawn(readings-figure()),
  caption: flex-caption(
    [
      The 4430 readings of the counted runs in $2$ Hz bins, split into those that passed the noise and drift gates and those that failed them on every retry.
      The bins at $plus.minus 76.29$ Hz hold the readings at the limit of the PLL controller's range.
      Nine readings beyond $plus.minus 80$ Hz are not shown.
    ],
    [The frequency-shift readings of the counted runs],
  ),
) <fig:readings>

== Verification against the mock backend <sec:mock-results>

The mock backend of @sec:controller-interface exercises paths that are hard or unsafe to trigger on the instrument, from each outcome of the routine to injected faults and a panicking routine.
Each test checks that the tip ends withdrawn and that the run reports the right outcome.
The time budget is the exception: it is tested on the cycle driver alone, not through a whole run.
@tab:coverage sets these tests beside the runs on the instrument.

#figure(
  table(
    columns: 3,
    align: (left, left, right),
    table.header[][Path][Runs],
    table.cell(rowspan: 3)[Pulse strategy],
    [fixed], [39],
    [linear], [67],
    [stepping], [–],
    table.cell(rowspan: 3)[Checks],
    [confirmation readings], [$>= 53$],
    [stability test], [1],
    [maximum-voltage pulse after a failed test], [–],
    table.cell(rowspan: 4)[Outcomes],
    [completed], [53],
    [stopped by the operator], [53],
    [cycle budget reached], [–],
    [time budget exhausted], [–],
    table.cell(rowspan: 3)[Faults],
    [I/O fault mid-run], [–],
    [fault during cleanup], [–],
    [panic in the routine], [–],
    [Other],
    [live configuration reload], [1],
  ),
  caption: flex-caption(
    [
      Paths of the routine and the counted runs on the instrument that took them; a dash marks a path no counted run took.
      Every path is also tested off the instrument.
    ],
    [Paths exercised on the instrument and against the mock],
  ),
) <tab:coverage>

The protocol boundary was tested against real servers, not stubs.
The Nanonis client of @sec:interface ran against the vendor's simulator as well as the instrument.
Without either, its tests cover encoding and decoding of every data type and the typed parameter sets of its larger subsystems.
