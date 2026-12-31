#import "/report.typ": flex-caption
#import "/lib.typ": drawn, todo
#import "fig_frame.typ": frame-diagram

= The instrument protocol client <sec:interface>

The Nanonis controller @nanonis is controlled over a TCP protocol.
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

The message format does not say what a value means.
Arguments are positional, signals and settings are plain integers, and conventions differ between commands: a scan at constant linear speed is coded as $1$ when set and as $0$ when read.
An unattended routine requires that every call either succeeds or reports why it failed, and that failures are predictable.

The client answers with one function per command, so its signature fixes the argument order.
Numeric codes such as the six motor directions become enumerations.
Commands with many optional settings take a set of named fields, in which an unset field means "no change".
Of the 661 commands in the targeted specification revision, the client wraps 576 ($87 %$), including every scanning command.

Errors are typed as well, since the caller needs the distinction to choose its next step: a connection failure, a timeout, a protocol violation, or an error reported by the instrument, with its code and description.

Variation across installations is not captured by the types, and with one installation tested, the client cannot be assumed to cover it.
Where a response is known to have grown across Nanonis versions, such as the scan properties, the function for that command handles it.

== Connection failures and tip withdrawal <sec:connection>

The client treats a connection as unusable after its first failure.
Any I/O error, and any response under a name other than the one requested, counts as such a failure.
The connection's socket may then hold half a message, and the next response the client reads would belong to the wrong command.
Every later command is refused until the caller reconnects, as the harness of @sec:harness does before it withdraws the tip.

When the client is released (dropped, in Rust terms), it can withdraw the tip and make a coarse Z retract, but only on request and only while the connection is healthy.
The routines of @sec:framework rely instead on the harness (@sec:harness), and the client's own withdrawal is a last resort for programs written directly against it.
