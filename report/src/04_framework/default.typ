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
      Dark: hardware; grey: not used by tip preparation.
    ],
    [Structure of the framework],
  ),
) <fig:architecture>

The framework's structure follows from the shortcomings of earlier versions, so the chapter starts with them.

== Precursor implementations <sec:poc-lessons>

Two earlier designs were deleted, and each deletion fixed a requirement that the rest of the chapter meets.

Routines were written as data, not as code: a declarative engine with its own steps, loops and conditionals sequenced actions that a registry constructed by name.
It worked, but it rebuilt inside a configuration file what a general-purpose language already provides, and did so less well.
@sec:harness replaced it with control flow in Rust, where the compiler checks names and types but not the instrument's state.
A step list read from a file can only be checked at run time, so the engine also carried a machine-state model, which tracked the instrument's state and decided whether a step was legal.
Engine, registry and state model were deleted together.
The question the model answered remains: a routine's author now answers it in the control flow, and a caller that sends its steps at run time would need the model again (@sec:outlook).

Measurements went into a shared store as JSON under string keys.
Every reader had to decode the value itself, and when the stored format changed, the readers broke without warning.
Once routines handed results on as return values, nothing read the store any more, and it was deleted.

The resulting rule is that a configuration file holds a run's parameters, not its control flow.
The reproducible artifact this report's abstract promises is then twofold: the run's log, which embeds its configuration (@sec:events), and the routine itself, which is written against the controller interface and not against one instrument (@sec:controller-interface).

== Hardware abstraction <sec:controller-interface>

A routine targets one interface to the instrument, the controller interface #code("SpmController"), not a TCP protocol.
Each implementation of the interface, a backend, reports its capabilities, such as bias control, the Z-controller, the coarse motors, scanning, the phase-locked loop (PLL) or a data stream.
An operation that needs a missing capability fails with an #code("SpmError::Unsupported")[`Unsupported`] error before any command reaches the instrument.
A routine therefore fails with a clear error on an instrument that cannot run it.
The Nanonis backend, built on the client of @sec:interface, is the only hardware backend today.
The interface is where further backends attach.

A mock backend implements the same interface without an instrument.
Its frequency shift follows a scriptable model of the tip's response to pulses, and its Z-controller is simulated too.
Faults can be injected on chosen calls, and every call is recorded for inspection.
A seeded random generator makes a simulated run repeatable.
Routines are developed and tested against the mock; @sec:mock-results reports what that covers.

== Routine harness <sec:harness>

A routine is a plain Rust struct implementing the #code("Routine") interface.
Its #code("Routine::run")[`run`] method receives a runtime, #code("Rt").
The runtime absorbs the scaffolding every routine would otherwise reimplement, so the body contains only the measurement logic:

- *Subsystem handles.*
  #code("Rt::bias")[`rt.bias()`], #code("Rt::z")[`rt.z()`], #code("Rt::scan")[`rt.scan()`] and their siblings check the backend's capabilities when obtained and report every operation through them to the event bus.
- *Cancellation.*
  Waits are interruptible, and a stop request surfaces as the outcome "stopped by the operator", not as an error.
- *Budgets.*
  A cycle driver turns cycle and time budgets into outcomes instead of hand-written checks.
- *Cleanup.*
  #code("Rt::guarded")[`rt.guarded`] pairs a body with a cleanup that runs however the body ends, restoring hardware such as a running scan or a changed scan speed.

Around the routine, the harness manages the run.
It prepares the backend and sets what the routine declares it needs (for tip preparation, the Z home position and the safe-tip protection).
It then runs the routine.
Whatever the outcome, it leaves the tip as the routine's exit policy says, restores the protection and tears down.
That includes a panic, Rust's mechanism for reporting an unrecoverable internal error.
A guard around the routine intercepts it, cleans up the hardware and re-raises the panic unchanged.

Two properties follow from the structure rather than from the routine author's care.
The handle is the only route to an operation, and the compiler enforces that every operation takes it.
Obtaining a handle runs the capability check, so a call the backend cannot serve fails there, before any command reaches the instrument.
Whether an operation is legal in the instrument's current state remains the routine's responsibility (@sec:poc-lessons).
The other checks left at run time are those only a live reading can answer, such as the landing gate of @sec:outcomes.

The harness uses the backend without taking it over, so one connection can run routine after routine.
A session builds on this.
It connects once, loads the instrument's layout and settings and starts the data stream.
It then runs jobs one at a time, each with its own log.
Tip preparation is the reference routine, not the only one: measuring and compensating the Z-piezo drift is a second routine on the same harness.
Both can be run from a graphical workbench, which also saves complete operating points, the Z-controller and PLLs with the bias and the scan settings, and applies them in one step.

== Event system <sec:events>

Every operation through a handle is reported to an event bus when it starts, completes or fails, with its parameters, duration and result.
Routines add their own typed events.
Tip preparation reports each cycle, phase change and maximum-voltage pulse.
Observers subscribe to the bus: one writes the run to a log file, one prints to the console, one forwards events to the workbench.
One bus thus serves live monitoring, logging and offline analysis.

The log is self-describing.
It opens with the tool, its version and source revision, the loaded configuration with every default applied, the resolved signals and stream rate, and a schema for every event type the tool can write.
It closes with the outcome.
A configuration change during tip preparation takes effect between cycles, except for fields frozen at run start.
The log records each change with the full resulting configuration.
The log alone therefore suffices to reconstruct what was run and with which parameters.

The front ends build on the log.
Tip preparation runs from a command-line tool or as a tool of the workbench (@fig:workbench).
Its setup there is a form generated from the configuration's schema, and its run view shows the apex state, the $Delta f$ trace against the sharp window and the pulse voltages.
The view is rebuilt entry by entry from the run's log, so a live run and a log reopened from the tool's history share one code path.
A terminal reader lists, inspects and exports archived logs.

#figure(
  image(th.variant("fig_workbench.png"), width: 100%),
  caption: flex-caption(
    [
      The tip-preparation tool of the workbench replaying a logged run of 6 October 2026: apex state, frequency shift after each cycle against the sharp window, the pulse voltages, and the run's last logged events.
    ],
    [The tip-preparation tool of the workbench],
  ),
) <fig:workbench>

== Analyzers <sec:analyzers>

An analyzer turns a scan image into a decision.
It is a pure function over a frame and its pixel size, with no access to the instrument, so the same code can run on a live frame, over archived data and in a test.
The CuO#sub[x]-row detector is the one analyzer so far, and it has been applied to archived images only.
A classifier, a trained model consulted in the same place, is planned (@sec:outlook).
Tip preparation decides on thresholds of $Delta f$ (@sec:criteria-applied) and consults no analyzer.
