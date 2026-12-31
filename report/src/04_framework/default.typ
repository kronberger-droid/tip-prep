#import "/report.typ": flex-caption
#import "/lib.typ": code, drawn, todo
#import "/theme.typ" as th
#import "fig_architecture.typ": architecture-diagram

= The automation framework <sec:framework>

The framework is the general foundation a routine runs on; the routine itself is the subject of @sec:routine.
Separating the two is meant to make a routine reproducible, shareable, extendable and portable across instruments; @sec:architecture-eval assesses how far that holds.
@fig:architecture shows the parts and how a routine reaches the instrument through them.
@tab:code lists where each of them is declared in the code.

#figure(
  drawn(architecture-diagram()),
  caption: flex-caption(
    [
      Structure of the framework.
      The harness runs a routine, which owns the control flow and reaches the controller interface only through subsystem handles that check the backend's capabilities.
      Routine and handles report to the event bus.
      Solid arrows point along calls towards the instrument; dashed arrows mark reported events.
      Dark: hardware; grey: not used by tip preparation (analyzers: @sec:outlook).
    ],
    [Structure of the framework],
  ),
) <fig:architecture>

== Precursor implementations <sec:poc-lessons>

In an earlier design, a routine was data, not code: a declarative engine with its own steps, loops and conditionals sequenced actions that it constructed by name.
It rebuilt inside a configuration file what a general-purpose language already provides, and did so less well.
A step list can only be checked at run time, so the engine also carried a machine-state model, which tracked the instrument's state and decided whether a step was legal.
Control flow in Rust replaced both: the compiler checks names and types, and the harness has since taken over the check of legal steps (@sec:harness).
A shared store, which passed measurements between steps as JSON, broke its readers whenever the stored format changed; return values replaced it.
A configuration file now holds a run's parameters, not its control flow.

== Hardware abstraction <sec:controller-interface>

A routine targets one interface to the instrument, the controller interface #code("SpmController"), not a TCP protocol.
Each implementation of the interface, a backend, reports its capabilities, such as bias control, the Z-controller, the coarse motors, scanning, the phase-locked loop (PLL) or a data stream.
An operation that needs a missing capability fails with an #code("SpmError::Unsupported")[`Unsupported`] error before any command reaches the instrument.
The Nanonis backend, built on the client of @sec:interface, is the only hardware backend today.

A mock backend implements the same interface without an instrument.
Its frequency shift follows a scriptable model of the tip's response to pulses, and its Z-controller is simulated too.
Faults can be injected on chosen calls, every call is recorded, and a seeded random generator makes a simulated run repeatable.
@sec:mock-results reports what the tests against it cover.

== Routine harness <sec:harness>

A routine is a plain Rust struct implementing the #code("Routine") interface.
Its #code("Routine::run")[`run`] method receives a runtime, #code("Rt"), which provides what every routine would otherwise reimplement:

- *Subsystem handles.*
  #code("Rt::bias")[`rt.bias()`], #code("Rt::z")[`rt.z()`], #code("Rt::scan")[`rt.scan()`] and their siblings are the only route to an operation; they check the capabilities and report every operation to the event bus.
- *Cancellation.*
  Waits are interruptible, and a stop request surfaces as the outcome "stopped by the operator", not as an error.
- *Budgets.*
  A cycle driver turns cycle and time budgets into outcomes.
- *Cleanup.*
  #code("Rt::guarded")[`rt.guarded`] pairs a body with a cleanup that runs however the body ends, restoring hardware such as a running scan or a changed scan speed.

Since the counted runs, the harness also checks a routine's preconditions before it starts and refuses commands that break a safety rule or an operator's limit, such as a pulse while the tip may be in contact.
This has been tested against the mock backend only.

Around the routine, the harness manages the run.
It prepares the backend and sets what the routine declares it needs (for tip preparation, the Z home position and the safe-tip protection of @sec:outcomes).
However the routine ends, the harness leaves the tip as the routine's exit policy says, restores the protection and tears down.
That includes a panic, Rust's mechanism for reporting an unrecoverable internal error.

One connection can host many runs: a session connects once, loads the instrument's layout and settings, starts the data stream and runs jobs one at a time, each with its own log.
Tip preparation is the reference routine; measuring and compensating the Z-piezo drift is a second one on the same harness.
A graphical workbench runs both, and also saves complete operating points (the settings of the Z-controller, the PLLs, the bias and the scan) and applies them in one step.

== Event system <sec:events>

Every operation through a handle is reported to an event bus with its parameters, duration and result, and routines add typed events of their own.
Observers write the events to a log file, print them to the console and forward them to the workbench.

The log opens with the tool, its version and source revision, the loaded configuration with every default applied, the resolved signals and stream rate, and a schema for every event type the tool can write.
It closes with the outcome.
A configuration change during tip preparation takes effect between cycles, except for fields frozen at run start, and is logged with the full resulting configuration.
The log alone therefore suffices to reconstruct what was run and with which parameters.

Tip preparation runs from a command-line tool or as a tool of the workbench (@fig:workbench).
Its setup there is a form generated from the configuration's schema (@fig:config-form).
Its run view is rebuilt from the run's log, so a live run and a reopened log share one code path.

#figure(
  image(th.variant("fig_workbench.png"), width: 100%),
  caption: flex-caption(
    [
      The tip-preparation tool of the workbench replaying a logged run of 6 October 2026: apex state, frequency shift after each cycle against the sharp window, the pulse voltages, and the run's last logged events.
    ],
    [The tip-preparation tool of the workbench],
  ),
) <fig:workbench>

#figure(
  image(th.variant("fig_config-form.png"), width: 60%),
  caption: flex-caption(
    [
      The configuration form of the tip-preparation tool, showing the default values.
    ],
    [The configuration form of the tip-preparation tool],
  ),
) <fig:config-form>
