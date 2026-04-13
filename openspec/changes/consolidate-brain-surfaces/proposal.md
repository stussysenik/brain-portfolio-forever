# Proposal: Consolidate Brain Surfaces Before Building More

## Overview

Before any more implementation on brain-surface features — mobile admin, studio
mobile, progressive REPL, or today's live-portfolio mobile briefing —
**consolidate the existing artifacts and decide how many distinct surfaces
actually exist.**

This proposal is a decision artifact, not a build artifact. It has no code
tasks. Its job is to force a one-page consolidation decision that unblocks
every downstream build.

## Problem Statement

As of 2026-04-13, the vision for "mobile-first, DSL-grounded,
batteries-included authoring and briefing" has been articulated five separate
times across both repos:

1. **`portfolio-forever/openspec/changes/mobile-admin-kernel/proposal.md`**
   — Full OpenSpec proposal. Targets `/admin` as a mobile Portfolio OS kernel.
   Three-layer mobile architecture, Content + Style + Layout bookmarks,
   leverages existing admin primitives. Uses the phrase "batteries-included"
   explicitly.

2. **`system/graphs/studio.rb`** (this repo) — 444-line design graph for a
   multi-role team productivity surface. Four roles, five rituals, YAML
   corpus, dogfooding contract, mobile-first web deployment explicitly
   described.

3. **`system/studio.rb`** (this repo) — 267-line **working** Ruby
   implementation of the Studio desktop REPL. Untracked in git but runnable.

4. **`system/subsystems/progressive-repl.rb`** (this repo) — 481-line design
   spec for a public visitor-facing REPL at `/play`. iA Writer aesthetic,
   shops, Lua hooks, 15-day PM plan, status `:proposed`.

5. **Conversational ideation on 2026-04-13** — "live-portfolio data-driven CMS
   with pre-built components". Five rounds of framing that did not converge,
   archived in `docs/research/2026-04-13-live-portfolio-ideation.md`.

**Every one of these artifacts wants:**

- Mobile-first operation
- Grounded in the DSL / design system / Convex schema
- Batteries-included (every knob accessible, nothing hidden)
- Opinionated — not a generic CMS
- Coherent with the existing aesthetic (iA Writer calm, OKLCH, monospace)

**They differ on:**

- **Audience** — founder / team / public visitor
- **Write target** — Convex (admin) / YAML corpus (studio) / ephemeral
  session state (progressive-repl) / nothing (today's briefing concept)
- **Host surface** — `/admin` in sister repo / `/studio` in this repo / `/play`
  in sister repo / hypothetical new PWA

**The strategic problem:** building any one of these without first deciding
how many distinct surfaces actually exist risks duplicating work and creating
four surfaces where two would suffice.

## Proposed Solution

A single-page consolidation decision document, written before any further
build, that answers:

1. **Are the four artifacts (excluding today's conversational ideation) one
   surface, two surfaces, or four surfaces?** Recommended working hypothesis:
   **two** — (a) one internal mobile-first operator surface that collapses
   mobile-admin-kernel and studio-mobile into one tool, and (b) the public
   progressive-repl at `/play`. This hypothesis is to be confirmed or rejected
   with reasoning.

2. **What is the distinguishing axis?** Audience? Write target? Both? The
   decision doc must explicitly name which axes matter.

3. **What gets consolidated vs. kept separate?** For example: if the internal
   surfaces are unified, does the four-role mask from `studio.rb` live inside
   the mobile admin, or is it dropped? If it is kept, what problem does it
   solve that `mobile-admin-kernel`'s existing admin primitive taxonomy does
   not?

4. **What is the minimum viable shipping unit?** One compartment? One role?
   One shop? The decision must name a concrete first-shippable slice.

## Impact & Benefits

- **Prevents duplicate builds.** Without this decision, the four artifacts can
  be implemented in parallel by different sessions and converge into
  overlapping surfaces.
- **Unblocks the DSL drift audit.** The audit's design depends on what the
  surfaces need from the DSL — a single consolidated surface is easier to
  target than four separate ones.
- **Honors the existing prior art.** The consolidation is explicitly a
  synthesis of four already-thought-through proposals, not a rejection of
  them.

## Non-Goals

- This proposal does **not** write code.
- This proposal does **not** pick a winner among the existing four artifacts
  — all four informed the decision.
- This proposal does **not** settle the DSL sync strategy. That is a separate
  decision captured in `docs/research/2026-04-13-live-portfolio-ideation.md`.

## Dependencies

- Reading `portfolio-forever/openspec/changes/mobile-admin-kernel/proposal.md`
  end-to-end.
- Reading `system/graphs/studio.rb` and `system/subsystems/progressive-repl.rb`
  end-to-end.
- Acknowledgement that `system/studio.rb` already exists and works, so
  "building the studio" is partly done and should not be re-derived from
  scratch.

## Alternatives Considered

1. **Build mobile-admin-kernel first, ignore the others.** Rejected: the
   studio.rb work is already partially shipped and would either become dead
   code or grow in parallel with duplicate intent. Wasteful either way.

2. **Build progressive-repl first because it is the most specified.**
   Rejected: progressive-repl targets public visitors and would not unblock
   the "on the subway briefing" use case the founder keeps describing. Wrong
   audience for the next meaningful ship.

3. **Declare all four artifacts one surface and merge them.** Tempting but
   rejected without analysis — the public/private distinction (visitor-facing
   vs. operator-facing) is almost certainly real and splitting them is
   probably correct. This is exactly what the consolidation decision needs to
   verify.

## Success Criteria

- [ ] A single decision document exists at
      `openspec/changes/consolidate-brain-surfaces/decision.md` (not this
      proposal) that answers the four questions in the Proposed Solution
      section.
- [ ] The decision document names the surfaces that will be built, the
      distinguishing axis, and the minimum viable first shipping unit.
- [ ] The decision document is reviewed against all four prior artifacts and
      cites which parts of each artifact it reuses.
- [ ] Every subsequent `openspec/changes/` proposal in this repo is either a
      direct child of the decision or explicitly scoped outside it.

## Related Artifacts

- `docs/research/2026-04-13-live-portfolio-ideation.md` — session note that
  surfaced this proposal.
- `portfolio-forever/openspec/changes/mobile-admin-kernel/` — prior art.
- `system/graphs/studio.rb` — prior art.
- `system/subsystems/progressive-repl.rb` — prior art.
- `system/studio.rb` — prior art, working implementation.
