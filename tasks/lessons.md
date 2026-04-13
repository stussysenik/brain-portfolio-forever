# Lessons — brain-portfolio-forever

> Running log of lessons learned so the same mistake does not recur. Per the
> global CLAUDE.md convention, update after any correction or notable session.

## 2026-04-13

### Lesson: check for prior art across both repos before running a design session

**Context:** Spent five rounds of ideation re-deriving a vision that was
already documented in four prior artifacts:

- `portfolio-forever/openspec/changes/mobile-admin-kernel/proposal.md`
- `system/graphs/studio.rb`
- `system/subsystems/progressive-repl.rb`
- `system/studio.rb` (working implementation)

Saved the phrase "batteries-included" as a feedback memory as if it were a
fresh correction, then discovered it was already in the mobile-admin-kernel
proposal from before today.

**Rule:** at the start of any design or brainstorming session about a feature
that sounds anywhere near "mobile admin", "studio", "brain surface", "CMS",
"authoring", or "briefing" — before asking clarifying questions, grep both
repos for overlapping artifacts. Specifically:

- `grep -r "batteries-included\|mobile-first\|admin\|studio\|brain surface" portfolio-forever/openspec/changes/ portfolio-system/system/`
- Read any matching proposal or DSL file end-to-end.
- Then open the session.

**Why:** a design session against prior art is consolidation work, not
ideation. These are different conversations with different moves. Starting
ideation when the answer is consolidation wastes rounds and causes drift.

### Lesson: the DSL has no auto-sync mechanism and is already stale

**Context:** The DSL in this repo describes `portfolio-forever` by hand. There
is no script, no hook, and no check that the DSL matches the sister repo's
Convex schema or route tree. Three sync strategies are documented in
`docs/research/2026-04-13-live-portfolio-ideation.md` but none are implemented.

**Rule:** before making claims about what the live site does based on the DSL,
verify against the code in `~/Desktop/portfolio-forever/`. When giving advice
about the live site, check `convex/schema.ts` and the routes tree — the DSL is
a hint, not an oracle, until the drift audit lands.

### Lesson: step back when ideation does not converge after 3–4 rounds

**Context:** By round five, I was still producing longer and longer responses
and the user was still correcting the framing. The pattern did not break until
the user explicitly said "I don't have a clear idea" and asked to archive.

**Rule:** if three or four rounds of clarifying questions have not produced a
stable design shape, stop pushing for another round. Step back, write a
research note, preserve the state on disk, and invite a fresh session. A
deliberate pause is worth more than a sixth round.
