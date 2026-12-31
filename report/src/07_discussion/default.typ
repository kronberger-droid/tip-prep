#import "/lib.typ": todo

= Discussion <sec:discussion>

This chapter first assesses whether the framework justifies its size (@sec:architecture-eval).
It then states the limits of the criterion and of the recorded runs (@sec:limitations), and compares the work with other approaches to tip conditioning (@sec:comparison).

== Assessment of the architecture <sec:architecture-eval>

For tip preparation alone, the framework is large.
A fixed Python script could apply pulses, move the tip and read $Delta f$ on this instrument.
Such a script, however, automates one task on one instrument.
It often handles errors poorly, records little of what it did and contains little that another task could reuse.

The present design is based on experience with the earlier ones (@sec:poc-lessons).
Routines described in a configuration file could only be checked at run time, so a routine is now written as plain code.
Error handling, cleanup, events and limits, which every routine needs, are implemented once, in the harness around it (@sec:harness).

Tip preparation already benefits from this structure.
Every run statistic in @sec:validation was computed from the run logs alone, across thirteen source revisions (@sec:events).
The paths of @tab:coverage that no counted run took are still tested, through the mock backend.
Configuration changes during a run and a second routine were added without changes to the control flow of tip preparation.

The size of the framework is justified by its goal, which goes beyond one routine on one instrument.
This work assumes that the need for reliable automated routines will grow, whether an operator or an agent starts them.
Such a routine is easier to trust if it consists of tested subroutines, runs within enforced limits and logs every step.
Each further routine should then require less work than the previous one.
The routine for an oxygen-terminated tip is a first example, since it reuses the whole tip-preparation routine and adds only the steps that follow.
So far, it has run against the mock backend only (@sec:outlook).

Portability across instruments remains a design intention, not a result.
Since the mock was written alongside the controller interface, it does not show that the interface fits the instrument of another vendor.
Only a backend for a second controller can show this.

== Limitations of the criterion and the evidence <sec:limitations>

The criterion reduces the state of an atomic-scale apex to a single number.
That this number follows the image quality rests on operator experience; the three apexes of @sec:proxy-validation illustrate the relation but do not calibrate it.
The sharp window depends mainly on the history of the tip and the stability of the sensor, and to some extent on the surface.
It is therefore a parameter of the routine, and the runs used four lower bounds between $-1.0$ and $-2.0$ Hz (@tab:run-params).

The parameters were varied during development, not in a designed comparison.
The data therefore show that the routine reaches a confirmed sharp tip under a range of settings, not that one strategy, voltage or window does so faster than another.
The linear strategy as designed has not been tested on the instrument at all, since its mapping was inverted in every run that used it (@sec:hardware-results).

The medians of @sec:hardware-results describe only the runs that completed.
The 53 stopped runs lasted up to $69$ min, with a median of $3.6$ min, and how long they would have needed is unknown.
The time to a sharp tip is therefore likely underestimated.

The measurement gates have a blind spot.
They judge how a batch varies, not where it lies.
A frequency shift beyond the PLL controller's range reads as a constant value at its limit, and all 494 readings at that limit passed both measurement gates (@fig:readings).
A railed reading lies outside every interval the linear strategy maps, so the strategy applies the maximum voltage, although the tip may be in contact with the surface.
The 290 readings that failed the measurement gates on every retry were used anyway, by design (@sec:measurement).
This keeps the run from stalling, but bases a decision on a doubtful number.
Both cases have been addressed in the code since the runs.
A batch that holds one constant value no longer passes the measurement gates, a tip in contact is backed off before it is pulsed, and after a reading that fails the gates, the tip moves to a fresh site before anything is decided.
These changes are tested against the mock backend, not yet on the instrument.

The stability test was rarely used, since most of the machine time went into testing the code.
It ran once, with a tolerance of $1.0$ Hz instead of the default $0.2$ Hz.
The runs also span thirteen revisions of a development line.
Every run is traceable through the revision its log records, but the runs were not all made on the same code.

The criterion itself received less attention than the framework.
Development time went mainly into the harness, the client and the log.
Operators assess a tip from a few scan lines and their profiles, while the routine compares one number with a window; @sec:image-criteria returns to this.

== Comparison with related work <sec:comparison>

The routine itself is not much more than an automated version of the procedure that operators in our laboratory follow by hand.
The approaches of @sec:conditioning differ from it, and from each other, in how they judge the tip and in what they are bound to.

A standardized procedure such as mechanical annealing @tewari2017 needs no learned criterion, but runs as a script for one controller on a gold sample at liquid-helium temperature.
Learned criteria @rashidi2018 @krull2020 @wang2021 judge tips well on the surface they were trained on, but they are costly, since each new surface needs labelled data @barker2024.
Template matching removes the training but still needs an image and prior knowledge of how the surface looks @barker2024.
Auto-CO-AFM is tied to one vendor's control software @alldritt2022.

Scanbot is the closest relative @ceddia2024.
It is open source and runs on any STM controlled by the Nanonis V5 software, so it is not limited to one installation.
It also exposes hooks for the laboratory-specific parts, the same transferability this work argues for.
It differs in what it judges, an imprint scan rather than a $Delta f$ reading (@sec:conditioning).
This work also adds a typed client for the instrument (@sec:interface) and a log from which each run can be reconstructed (@sec:events).

The routine, in turn, needs its window set for the tip and instrument at hand (@sec:limitations).
Like Scanbot, it is bound to one vendor until a backend for a second controller exists.
This dependence is confined to the backend and is not part of the routine itself.

The approaches differ in their criterion but share many of the steps around it: approaching, moving, scanning, changing the tip and judging it again.
In a framework that provides these steps as tested subroutines, much of this prior work could be implemented with little more than the criterion of each method.
@sec:outlook builds on this idea.
