# Tip-Prep Report

Project report on automated SPM tip conditioning. `README.md` covers the build,
the file layout and the template parameters. This file covers how the text gets
written. The `scientific-writing` skill carries the editing conventions.

## Commits

No `Co-Authored-By` trailers here. The declaration page states the LLM use for
the whole work, which is where a reader looks for it; a trailer on every commit
adds nothing and clutters the log. The older template commits still carry
theirs and keep them.

## Claims

Every number, citation and hedge traces to a source: the code, the poster, the
abstract, or measured data. Where a source is missing, mark the gap and ask.
Inventing a plausible DOI, title or figure is the one unrecoverable mistake
here, because it reads exactly like a checked one.

The chapter files hold prose and markup only, no comments. Where a claim comes
from, who decided a wording and how a number was counted go into the body of
the commit that brings the sentence in, so `git blame` leads there. An open
question is a `#todo[..]` or a `#note[..][..]`, which show in the PDF. Comments
stay in the figure files (`fig_*.typ`), `lib.typ` and the scripts, where they
explain code. The source comments the chapters once carried are readable with
`git show 1c0e7e4:report/src/<chapter>/default.typ`.

## Sources of truth

| Source | Holds |
|---|---|
| `~/Projects/rust/rusty-tip` | the framework and the routine, as they are now |
| `~/Projects/rust/nanonis-rs` | the protocol client, `src/protocol.rs` for the wire format |
| `../poster/main.typ` | PI-reviewed prose, and the figures worth reusing |
| `~/Documents/work/university/seminars/2026_nc_afm/abstract/` | the submitted NC-AFM 2026 abstract |
| `../poster/refs.bib` | the maintained bibliography |

`src/B_bibliography/references.bib` is a copy of the poster's; keep the two in
step. Where the poster and the abstract disagree, the poster is later and
reviewed.

The report describes the current implementation. Earlier proof-of-concepts
appear only as the lessons in @sec:poc-lessons, never as the thing being
described.

## Structure

- Body target is about ten pages.
- A chapter opens with lead-in prose under its title. A subsection is for a
  topic a reader arrives at directly, from the contents or a cross-reference.
  Anything that is one paragraph of a larger argument stays a paragraph.
- Section titles are formal noun phrases: `Connection failures and tip
  withdrawal`, not `What type safety bought`.
- Prose in the `.typ` sources is one sentence per line, never hard-wrapped;
  the editor soft-wraps. Nothing enforces it: typstyle on save keeps whatever
  line breaks it finds, so the writer holds the line. Bind an abbreviation to
  what follows (`eq.~3.31`) so no tool mistakes its period for a sentence end.
- Cross-reference by label. A dangling `@sec:` fails the build, which is how a
  restructure announces what it broke.
