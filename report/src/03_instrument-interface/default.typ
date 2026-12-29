#import "/report.typ": flex-caption
#import "/lib.typ": drawn, todo
#import "fig_frame.typ": frame-diagram

// Describes nanonis-rs 0.5.0 with the protocol fixes of the branch
// fix/protocol-defects applied: a reply under the wrong name poisons the
// connection, a nonzero error status is an error even without a description,
// a stalled data stream surfaces as a timeout, and the Osci2T and ZSpectr
// command names match the specification. Sources: nanonis-rs src/protocol.rs,
// src/client/mod.rs, src/error.rs, src/tcplogger_stream.rs, and the
// specification docs/tcp-protocol.md (R14718). The data-logger frame layout
// comes from a LabVIEW VI the vendor supplies, not from the specification.
// That LabVIEW reaches the controller as a client of the same TCP protocol is
// Martin's statement (2026-11-09); the Python clients are
// nanonis_spm (SPECS GitHub) and nanonisTCP (Zenodo), used by Scanbot.

= The instrument protocol client <sec:interface>

The Nanonis controller @nanonis is programmed over a TCP protocol.
LabVIEW and the vendor's Python package @nanonisspm reach it as clients of this protocol, and so do community libraries, among them the Python library @nanonistcp that Scanbot runs on @ceddia2024.
In this work, every higher layer reaches the instrument through one such client, nanonis-rs, a typed Rust library.
This chapter works up from the transport to the client.

== The message format <sec:message-format>

The Nanonis controller is a TCP server accepting up to four client connections.
TCP delivers an ordered, reliable byte stream without message boundaries, so the Nanonis protocol delimits every message.

The protocol adds an ordering guarantee per connection.
Commands on one connection execute one after another, in the order sent, while across connections no order is guaranteed.
The client therefore drives the instrument through a single connection and takes its synchronization from that connection.
Clients that only read, for monitoring for instance, could use the remaining connections, since a read needs no fixed place in that order.

Every message, in either direction, is a fixed-size header followed by a body (@fig:frame).
The header carries the command name zero-padded to 32 bytes, the body size, and, in a request, a flag asking for a response.
All numbers are encoded in big-endian byte order.
The body holds the command's arguments or return values, typed per command from the data types listed in @apx:reference.
Strings are length-prefixed, and an array usually takes its length from the argument just before it.
A body can therefore be decoded only with the command's signature.

#figure(
  drawn(frame-diagram()),
  kind: image,
  caption: flex-caption(
    [
      Request and response messages of the Nanonis TCP protocol.
      The header is 40 bytes in both directions; the error section closes every response body.
      Widths are not to scale.
    ],
    [Request and response messages of the Nanonis TCP protocol],
  ),
) <fig:frame>

A response ends in an error section: a status, a description length, and the description.
Nothing in a response identifies its request.
It is matched by position, as the next message on an in-order connection, and checked by its command name.

A second port streams the data logger as records of one value per channel, at a base rate of $2$ kHz divided by an integer, with no request-response structure.
The protocol specification omits this format; only a vendor-supplied LabVIEW example documents it.

== Type safety in the client <sec:typed-api>

Beyond the framing, the specification leaves much to the caller.
Value arrays arrive untyped and arguments are positional.
Signals are plain integers, and several per-command conventions exist only in the manual.
An unattended routine requires that every call either succeeds or reports why it failed, and that failures are predictable.

The client answers with one function per command, so the argument order is fixed by a signature rather than remembered by the caller.
For plain integers it uses newtypes, distinct types that each wrap an integer, such as a channel index constructible only within the logger's 24 channels or a motor step count checked to fit its field.
For numeric codes it uses enumerations, such as the six motor directions.
Commands with many optional settings take a set of named fields, a builder, in which an unset field means "no change".
Argument order, numeric codes, and channel and step-count ranges thus move from run time to compile time.
Signal indices do not: they are newtypes built without a range check, and conversion from a machine-sized integer truncates instead of failing.
Of the 661 commands in the targeted specification revision, the client wraps 576 ($87 %$), including every scanning command.
// 576 of 661 `####` command headings in docs/tcp-protocol.md, counted on
// fix/protocol-defects (6f12b10); the client also sends BiasSwp.PropsGet and
// Signals.InSlotsGet, which the specification does not list.

Errors are reported as typed variants, not as text.
A connection failure, a timeout, a protocol violation, and an error reported by the instrument are the four variants.
The last carries the instrument's code and description.
The caller needs the distinction to choose its next step.
Any nonzero error status counts as an error, even without a description.

Variation across installations is not captured by the types, and with one installation tested, the client cannot be assumed to cover it.
Responses such as the scan properties have grown across Nanonis versions, and the specification is self-inconsistent in places, such as the number of unused header bytes, which differs between a request and a response.
Each case is handled in the function for that command, where a caller would otherwise have had to know about it.
// The cases: scan-properties fields appended over versions (the client falls
// back to the core layout); 2 unused header bytes for a request, 4 for a
// response; error status unsigned where the rest is signed; feedback slope
// encoded differently per module; 13 data types announced, 14 listed.

== Connection failures and tip withdrawal <sec:connection>

The client treats a connection as unusable after its first failure.
Any I/O error, and any response under a name other than the one requested, counts as such a failure.
The connection's socket may then hold half a message, and the next response the client reads would belong to the wrong command.
Every later command is refused until the caller explicitly reconnects, as the session of @sec:harness does.

When the client is released (dropped, in Rust terms), it can withdraw the tip and make a coarse Z retract, but only on request and only while the connection is healthy.
The routines of @sec:framework rely instead on the harness (@sec:harness), and the client's own withdrawal is a last resort for programs written directly against it.
