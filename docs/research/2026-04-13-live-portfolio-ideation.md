# 2026-04-13 — Live-Portfolio Ideation Session

> Research note, not a spec. Captures today's ideation conversation and — more
> importantly — the **provenance discovery** that it was the fifth articulation
> of a vision already documented across both repos.
>
> Status: **archived — product direction shifted, revisit with fresh eyes.**

## Table of Contents

1. [TL;DR](#tldr)
2. [The Strategic Finding](#the-strategic-finding-you-wrote-this-idea-four-times-already)
3. [Session Transcript in Phases](#session-transcript-in-phases)
4. [Three Sync Strategies (DSL ↔ Live Repo)](#three-sync-strategies-dsl--live-repo)
5. [The Subway Narrative](#the-subway-narrative)
6. [Open Questions Left for Next Session](#open-questions-left-for-next-session)
7. [Cross-References](#cross-references)
8. [Cold-Start Brief for Future Me](#cold-start-brief-for-future-me)

---

## TL;DR

Today's session explored a mobile-first "live-portfolio CMS with pre-built
components" concept. Five rounds of ideation surfaced and re-surfaced the same
core vision — batteries-included, DSL-grounded, mobile-authoring, design-system
coherent — without converging on what to build.

**Mid-session discovery:** the vision was already written down in four places
before today, in varying fidelity. The real strategic problem is not design
novelty but **consolidation**: deciding which of the existing articulations are
distinct features vs. different framings of the same thing.

User's words, closing the session: *"my product value has shifted okay"* —
signalling a deliberate pivot, not confusion. This note archives the state at
the moment of that pivot so the thinking is not lost.

---

## The Strategic Finding: You Wrote This Idea Four Times Already

Today's "live-portfolio mobile briefing" concept has substantial overlap with
four prior artifacts, two in this repo and two in the sister repo. Each was
written with real depth and each captures a slightly different facet of the
same core idea.

### Artifact 1 — `portfolio-forever/openspec/changes/mobile-admin-kernel/proposal.md`

**Size:** Full OpenSpec proposal with design.md, proposal.md, specs/, tasks.md.
**Framing:** *"Transform `/admin` into a mobile-first Portfolio OS kernel — an
iA Writer + Things-inspired interface where every database parameter, config
variable, and content entry is accessible as a quick-access control from your
phone."*

**Uses the exact phrase "batteries-included"** to describe the philosophy — the
same phrase the user emphatically used in today's conversation as if it were a
fresh correction.

**Scope:** Three-layer mobile architecture (Page Bar / Section Compartments /
Preview Drawer), Content + Style + Layout bookmarks per compartment, leverages
existing admin primitives (AdminSlider, AdminToggle, AdminChipGroup, EntryTable,
BottomSheet). Explicitly rejects three alternatives.

**Status:** Proposal exists. Implementation status unknown from this repo but
the file is on disk in the sister repo's OpenSpec changes directory.

### Artifact 2 — `system/graphs/studio.rb` (this repo)

**Size:** 444 lines, full design artifact.
**Framing:** *"Multi-role team productivity surface over the Brain — 4 roles,
self-learning corpus, zero infra."* Four roles (interaction_designer,
production_designer, industrial_designer, experience_design_engineer). Each
role is a thin mask at the input layer that primes the same Brain for a
different craft.

**Includes:** team model, three Brain surfaces (founder_repl, studio_repl_desktop,
studio_web_mobile), five rituals (morning_brief, design_review, handoff, retro,
teach), a self-learning loop backed by a YAML corpus at
`system/data/studio-corpus.yaml`, dogfooding contract, deployment plan with
both desktop (Ruby) and web (SvelteKit mobile-first) paths.

**Mobile-first is explicit:** the web surface is described as *"morning brief
on the bus, teach-back at the coffee shop, handoff from bed."* That is the same
use case today's session kept reaching for from scratch.

**Status:** Design spec complete. Untracked in git as of 2026-04-13.

### Artifact 3 — `system/studio.rb` (this repo)

**Size:** 267 lines, **working Ruby implementation**.
**Framing:** Desktop IRB surface implementing the `studio.rb` graph — role
commands `ix`, `pd`, `ind`, `edx`, rituals `daily`, `review`, `handoff`, `retro`,
a `teach` primitive that appends to the YAML corpus, help screen, corpus
load/append/tail helpers.

**Status:** Runnable with `ruby system/studio.rb`. Untracked in git as of
2026-04-13.

### Artifact 4 — `system/subsystems/progressive-repl.rb` (this repo)

**Size:** 481 lines, CTO-level technical spec + PM plan + founder pitch doc.
**Framing:** *"Text REPL frontend to the Brain — questions unlock
procedurally-generated shops."* Public visitor surface at `/play`. Every question
returns (a) direct answer, (b) spawns a shop, or (c) fires a Lua hook.

**Includes:** industry precedent analysis (Shopify Liquid, Airbnb Interferon,
Spotify Backstage), three core value pillars, REPL loop + dispatcher + shop
generator + Lua hooks architecture, UI aesthetic literally specified (iA Writer
Mono, 65ch measure, OKLCH paper-white bg), data flow, CTO impact with store
changes and rollout plan, 15-day PM plan across 5 milestones, risk register,
incorporation plan with fallbacks, success signals.

**Status:** Designed, status `:proposed`, no implementation files. Untracked in
git as of 2026-04-13.

### The Intersection

Laying the four artifacts next to today's conversation, every single one wants
the same thing with a different label:

| Dimension | Mobile Admin Kernel | Studio | Progressive REPL | Today's Chat |
|---|---|---|---|---|
| **Surface** | `/admin` on live site | `ruby studio.rb` + `/studio` | Public `/play` | Mobile PWA over DSL |
| **Audience** | Founder (operator) | Founder + team | Public visitors | Founder on subway |
| **Grounded in** | Convex schema + admin primitives | All of `design/*.rb` + corpus | Registry + shops DSL | DSL meta blocks |
| **Mobile-first** | Yes, explicit | Yes, for web surface | Not mentioned | Yes, core |
| **Batteries-included** | Yes, explicit | Implicit (all roles, all rituals) | Implicit (every section reachable by ask) | Yes, post-correction |
| **Writes to** | Convex via admin mutations | `studio-corpus.yaml` via `teach` | `repl_sessions`, `shop_definitions` | None (read-only by design) |

The artifacts differ most meaningfully on **who the audience is** and **what
gets written**. Everything else is overlap.

**This is the thing to decide next:** are these four surfaces, or one surface
with four audience profiles? The honest answer is probably *two*: an internal
surface (admin + studio collapsed into one mobile-first authoring + briefing
tool) and a public surface (progressive-repl as the visitor-facing portfolio).

---

## Session Transcript in Phases

The conversation moved through five distinct framings. Each time the user
corrected my interpretation, and each time I came back with a new framing that
turned out to be adjacent to something they had already written.

### Phase 1 — "Are we done?"

User opened with a status question: *"do you think we're fully done with the
ruby dsl + NLPCLI tool give me the deployment so I can yeah"*. Embedded in the
same message: hints about founder mode, on-the-go use, pre-built components,
n+1/n-1 scaling.

Response: confirmed that the queryable brain (REPL via `system/repl.rb` + web
chat via `api/chat.js`) is shipped, and surfaced three interpretations of
what "founder mode" might mean — (A) mutate the DSL, (B) mutate the live site,
(C) build a kit of reusable components.

### Phase 2 — "Tree of maximum possibility"

User clarified: *"write a tree layout of the entire properties... live-portfolio,
data-driven CMS call it that with pre-built components"*.

Response: wrote a ten-branch tree covering authoring surfaces, component kit,
polymorphism axes, data layer, intelligence, progressive discovery, publishing,
runtime, identity, and safety. Called out that the "build maximum, hide it"
principle is expensive and suggested *"design the whole tree, build the trunk +
one branch deeply, then grow."*

### Phase 3 — "Not hide it — batteries-included"

User corrected the framing: *"Not like hide it - that's stupid - if you need
you should be able to add it and stuff makes sense! batteries-included
philosophy."*

Response: acknowledged, struck "progressive discovery" from the tree, saved the
correction as a feedback memory. The correction was framed as novel — but the
phrase "batteries-included" already exists in
`portfolio-forever/openspec/changes/mobile-admin-kernel/proposal.md`. That
wasn't known until later.

### Phase 4 — "DSL is read-only, /admin mutates"

User corrected again: *"this is the DSL project first... DSL only like query it
but then either if I wanted the change I would go into the /admin page and do
it there makes sense"*. Raised the open question: *"how this will auto-update
with the repository"*.

Response: read `portfolio-forever` structure, confirmed no sync mechanism
exists, proposed three strategies (audit on demand / git hook / generated +
curated split). Recommended starting with audit on demand because
`system/audit.rb` already exists and can be extended in an afternoon.

### Phase 5 — "The subway perspective"

User reframed the use case: *"like I'm thinking about it and this should like
give me the idea pre-LLM how like you're in MTA Subway and thinking about your
portfolio public presence and such and then you want to implement something new
so you ask the DSL gather research and stuff and by the time you're home to
code you have a much much better immersion idea of how it really works"*.

Response: wrote a detailed day-in-the-life narrative (eight steps on a 6 train
ride) showing a mobile DSL navigation + drafts + desktop handoff flow. Proposed
a mobile tool optimized for **offline reflection and research**, with LLM as
optional overlay. Asked the chat-first vs. navigation-first question.

### Phase 6 — Step back

User response: *"It's more like both thought out frontend + backend but this
is supposed to like push-back complexity.... like english or is this even
useful.... I'd say just archive all the work and create a report for today and
properly document the README.md with TOC... I don't think I have a clear idea
great push to remote and push openspec there too! And make sure to have
provenance of this idea great"*.

Response (this document): archiving, landing the repo, not pushing for another
design round. Honest admission that five rounds did not converge, and surface
the strategic finding that the vision is already written down four times.

---

## Three Sync Strategies (DSL ↔ Live Repo)

Preserved here because the sync problem is real and unsolved regardless of
which product direction wins.

**The core split** that makes all three strategies work:

| Fact type | Example | How to sync |
|---|---|---|
| **Structural / derivable** | filenames, store fields, dependencies, integrations, route slugs, Convex patterns | **Auto-generate from code.** Read `convex/schema.ts` + routes + `convex/*.ts` and emit the structural half of each DSL file. |
| **Semantic / narrative** | `semantics:`, cluster assignment, `status: :proposed`, `archived: true`, cluster taxonomy | **Human-curated, never auto-overwritten.** This is the whole reason the DSL exists — opinion on top of facts. |

### Option A — Audit on demand (pragmatic start, 1 afternoon)

Extend `system/audit.rb` so `ruby system/audit.rb` crawls `portfolio-forever`,
reads `convex/schema.ts` + routes tree, and diffs against the DSL meta blocks.
Output is a drift report. Manual but explicit. No background process, no
auto-writing, DSL stays hand-authored.

**Good for:** confirming where the DSL is already wrong today.

### Option B — Git hook / CI check (1-2 days)

Same audit, wired as a check in `portfolio-forever`'s CI. Every PR runs the
audit against `portfolio-system` and comments drift, optionally emitting a PR
patch. Cross-repo CI + bot token required.

**Good for:** once the audit is reliable and noisy enough to need automation.
Probably not worth it for a solo operator.

### Option C — Generated + curated split (3-5 days, elegant)

Each DSL file is split visually into a `GENERATED` block (emitted from code)
and a `CURATED` block (hand-written semantics). A script replaces only the
GENERATED block. Requires defining a schema for generated content, writing the
emitter, and a one-time migration of every existing DSL file.

**Good for:** the version you live with long-term.

**Recommendation left standing:** start with **A**, upgrade to **C** after 2–3
weeks of drift reports, skip **B**.

---

## The Subway Narrative

Preserved because it crystallized the "what is the mobile tool for" question
even if the answer is now uncertain.

The narrative described an eight-step flow: **locate** a section on a visual
map → **deep-dive** briefing card → **pattern recognition** from an existing
entry → **what-if / dry-run** draft schema → **capture intent** as a local note
→ optional **LLM critique** → pocket the phone → home at desktop with the draft
already waiting as a submission in `/admin`.

**Key design insight from the narrative:** the mobile surface's value is not
*action* but *immersion + capture*. By the time you sit down at the keyboard,
your head is already loaded with the structural knowledge you would otherwise
rediscover at night. The handoff moment — mobile draft → desktop admin inbox —
is the secret that makes this not just another PWA.

**The "pre-LLM" framing the user invoked** was load-bearing: even if the LLM is
off, the tool is useful. DSL navigation, pattern templates, and intent capture
all work offline. LLM chat is an overlay, not the main UX. This aligns with
`studio.rb`'s existing design where `corpus_tail` and `teach` work without the
LLM and only `ask_as` requires NIM availability.

---

## Open Questions Left for Next Session

1. **Consolidation question (the big one):** are the four existing artifacts
   (mobile-admin-kernel, studio, progressive-repl, today's live-portfolio-mobile)
   four surfaces, two surfaces, or one surface with four audience profiles?
   Building before answering this means at least one of them becomes redundant
   on arrival.

2. **Mobile admin kernel vs. studio mobile — are they the same thing?**
   `mobile-admin-kernel` targets `/admin` in `portfolio-forever` and writes to
   Convex. `studio` (web side) targets `/studio` in `portfolio-system` and
   writes to `studio-corpus.yaml`. Same phone, same founder, different write
   surfaces. Is there a principled reason to keep them split?

3. **DSL sync strategy choice:** A vs. C (B rejected). Timing depends on how
   much the DSL has drifted from `portfolio-forever` already; unknown until
   an audit runs.

4. **Chat-first vs. navigation-first for the mobile surface** — open question
   from Phase 5, not answered before the pivot.

5. **What does "my product value has shifted" mean concretely?** Not resolved
   in the session. Could be: the CMS framing is wrong, the studio framing is
   wrong, mobile is wrong, all of the above, or none. Revisit on fresh eyes.

---

## Cross-References

Files touched or discussed this session (all paths are repo-relative unless
otherwise noted):

### Read in this repo
- `system/index.rb` — DSL entry point, 15 sections / 27 stores / 5 design files
- `system/repl.rb` — founder REPL with `q "..."` helper
- `system/audit.rb` — minimal audit engine, basis for Option A sync
- `system/subsystems/progressive-repl.rb` — 481-line public REPL spec
- `system/graphs/studio.rb` — 444-line multi-role Studio graph
- `system/studio.rb` — 267-line working Ruby Studio implementation
- `api/chat.js` — Vercel serverless chat endpoint (Claude Sonnet)
- `README.md` — pre-session minimal README
- `.gitignore` — pre-session, missing `*.log` and `.svelte-kit/*`

### Read in sister repo `portfolio-forever`
- `convex/schema.ts` (not opened but referenced — authoritative data layer)
- `convex/*.ts` (mirrors each DSL store 1:1)
- `src/routes/admin/[pageId]` (admin UI exists, paginated per page)
- `openspec/project.md` (basis for bootstrapping openspec here)
- `openspec/config.yaml` (schema)
- `openspec/changes/mobile-admin-kernel/proposal.md` (**the prior-art bombshell**)

### Untracked in this repo at session end (known in-flight, NOT committed by this session)
- `system/studio.rb` — working implementation
- `system/graphs/studio.rb` — design spec
- `system/subsystems/progressive-repl.rb` — design spec
- `system/data/studio-corpus.yaml` — corpus data
- `src/routes/studio/*` — web surface for Studio
- Modified admin components: `AdminSlider.svelte`, `AdminToggle.svelte`,
  `MissionControl.svelte`, `ScratchupBoard.svelte`
- Modified `system/index.rb` — adds `progressive_repl` subsystem and `studio` graph
- Modified `package.json` / `package-lock.json`

These files are preserved on disk but deliberately not committed as part of
this session's archive. They represent in-flight work and should be committed
on their own terms.

### Agent memory files written this session (outside the repo)
- `~/.claude/projects/-Users-s3nik-Desktop-portfolio-system/memory/MEMORY.md`
- `~/.claude/projects/-Users-s3nik-Desktop-portfolio-system/memory/project_live_portfolio_cms.md`
- `~/.claude/projects/-Users-s3nik-Desktop-portfolio-system/memory/feedback_batteries_included.md`

---

## Cold-Start Brief for Future Me

If you are reading this and trying to pick up where today left off, do these
four things in order before writing any code:

1. **Read the four existing artifacts end-to-end** in this order:
   `portfolio-forever/openspec/changes/mobile-admin-kernel/proposal.md` →
   `system/graphs/studio.rb` → `system/subsystems/progressive-repl.rb` →
   `system/studio.rb`. Put them next to each other. Note where they overlap and
   where they differ.

2. **Decide the consolidation question** before anything else. One
   single-page decision doc: *"these four things are actually [N] distinct
   surfaces because [reasons], and the distinguishing axis is [audience /
   writes-to / grounded-in]."* Without this decision, building anything risks
   duplicating work.

3. **Run the DSL drift audit** (extend `system/audit.rb` per Option A in this
   document). Knowing how stale the DSL is now will shape every future sync
   decision.

4. **Re-ask the user what shifted.** Don't assume you know. *"my product value
   has shifted okay"* could mean many things, and the session that triggered it
   was stuck in framing, not direction.

Only after those four steps should you write a fresh spec or touch code.
