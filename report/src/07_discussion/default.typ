#import "/lib.typ": todo

= Discussion <sec:discussion>

This chapter first assesses whether the framework justifies its size (@sec:architecture-eval).
It then states the limits of the criterion and of the recorded runs (@sec:limitations), and compares the work with other approaches to tip conditioning (@sec:comparison).

== Assessment of the architecture <sec:architecture-eval>

For tip preparation alone, the framework is large.
A fixed Python script could pulse, move and read $Delta f$ on this instrument.
But such a script automates one task on one machine.
It often handles errors poorly, records little of what it did and offers no interface that another task could use, so the next task starts again from the beginning.

The present design follows from what the earlier ones taught (@sec:poc-lessons).
Routines described in a configuration file could only be checked at run time, so a routine is now plain code.
What every routine needs, such as error handling, cleanup, events and limits, sits in a harness around it and is written once (@sec:harness).

Tip preparation already gained from this structure.
Every run statistic in @sec:validation was computed from the run logs alone, across thirteen source revisions (@sec:events).
The paths of @tab:coverage that no counted run took are still tested, through the mock backend.
A configuration change mid-run and a second routine arrived without changes to the routine's control flow.

The size is justified by the larger goal, which is not one routine on one machine.
This work assumes that the need for automated routines will grow, whether an operator or an agent starts them, and that such routines have to be trusted.
Trust is easier to build if a routine consists of subroutines that are already tested, runs within enforced limits and leaves a log of every step.
Each further routine should then cost less than the one before.
The routine for an oxygen-terminated tip is a first example: it runs tip preparation as it is and adds only the steps that follow, though so far against the mock backend only (@sec:outlook).

Portability across instruments is still a design intention, not a result.
The mock was written alongside the interface, so it does not show that the interface fits another vendor's instrument.
Only a backend for a second controller can show that.

== Limitations of the criterion and the evidence <sec:limitations>

One scalar stands in for the state of an atomic-scale apex.
That it tracks image quality rests on operator experience; the three apexes of @sec:proxy-validation illustrate it, but they are no calibration.
The sharp window depends mainly on the history of the tip and the stability of the sensor, and to some extent on the surface.
It is therefore a parameter, and the runs used four lower bounds between $-1.0$ and $-2.0$ Hz (@tab:run-params).

The parameters were varied as the work went along, not in a designed comparison.
The data therefore show that the routine reaches a confirmed sharp tip under a range of settings, not that one strategy, voltage or window does so faster than another.
The linear strategy as designed has not been tested on the instrument at all, since its mapping was inverted in every run that used it (@sec:hardware-results).

The medians of @sec:hardware-results describe only the runs that completed.
The 53 stopped runs lasted up to $69$ min, with a median of $3.6$ min, and how long they would have needed is unknown.
The time to a sharp tip is therefore likely underestimated.

The measurement gates have a blind spot.
They judge how a batch varies, not where it lies.
A frequency shift beyond the PLL controller's range reads as a constant value at its limit, and all 494 readings at that limit passed both measurement gates (@fig:readings).
A railed reading lies outside every interval the linear strategy maps, so it draws the maximum voltage.
That pulse fires where the tip may be in contact with the surface.
The 290 readings that failed the measurement gates on every retry were used anyway, by design (@sec:measurement).
This trades a stalled run for a decision on a doubtful number.
Both cases have been addressed in the code since the runs.
A batch that holds one constant value no longer passes the measurement gates, a tip in contact is backed off before it is pulsed, and a reading that fails them sends the tip to a fresh site before anything is decided.
These changes are tested against the mock backend, not yet on the instrument.

The stability test was hardly used, since machine time went mostly into testing the code; it ran once, with a tolerance of $1.0$ Hz instead of the default $0.2$ Hz.
The runs also span thirteen revisions of a development line.
Every run is traceable through the revision its log records, but the runs were not all made on the same code.

The criterion itself received less attention than the framework.
Development time went into the harness, the client and the log rather than into the question of how to judge the tip.
Operators assess a tip from a few scan lines and their profiles, while the routine decides on one scalar threshold; @sec:image-criteria returns to this.

== Comparison with related work <sec:comparison>

The routine itself is not much more than the procedure that operators in our laboratory follow by hand, automated.
The approaches of @sec:conditioning differ from it, and from each other, in two things: what judges the tip and what the method is bound to.

A standardized procedure such as mechanical annealing @tewari2017 needs no learned criterion, but runs as a script for one controller on a gold sample at liquid-helium temperature.
Learned criteria @rashidi2018 @krull2020 @wang2021 judge tips well on the surface they were trained on.
The labelled data each new surface needs make them costly @barker2024.
Template matching removes the training but still needs an image and prior knowledge of how the surface looks @barker2024.
Auto-CO-AFM is tied to one vendor's control software @alldritt2022.

Scanbot is the closest relative @ceddia2024.
It is open source and runs on any STM controlled by the Nanonis V5 software, not on one installation.
It also exposes hooks for the laboratory-specific parts, the same transferability this work argues for.
It differs in what it judges, an imprint scan rather than a $Delta f$ reading (@sec:conditioning).
This work also adds a typed client for the instrument (@sec:interface) and a log from which each run can be reconstructed (@sec:events).

In return, this work asks that the routine be written down once and its window set for the tip and instrument at hand (@sec:limitations).
It is bound to one vendor, as Scanbot is, until a backend for a second controller exists.
But the binding sits in a backend behind an interface, not in the routine itself.

The approaches differ in their criterion, but many of the steps around it recur: approach, move, scan, change the tip and judge it again.
A framework that offers these steps as tested subroutines could host much of this prior work side by side, each method adding little more than its own criterion.
@sec:outlook starts from this potential.
