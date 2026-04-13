# brain-portfolio-forever

> The queryable brain of [portfolio-forever](https://github.com/stussysenik/portfolio-forever).
>
> A multi-file Ruby DSL that humans and agents can read, traverse, query, and
> chat with — plus a SvelteKit PWA and serverless chat endpoint that expose
> the same brain over the web.

---

## Table of Contents

- [What this repo is](#what-this-repo-is)
- [What this repo is NOT](#what-this-repo-is-not)
- [Relationship to portfolio-forever](#relationship-to-portfolio-forever)
- [Quick start](#quick-start)
- [Directory structure](#directory-structure)
- [How to navigate the DSL](#how-to-navigate-the-dsl)
- [The three Brain surfaces](#the-three-brain-surfaces)
- [Query patterns](#query-patterns)
- [Chat over the web](#chat-over-the-web)
- [Mobile PWA (GLYPH // OPCODE)](#mobile-pwa-glyph--opcode)
- [Audit](#audit)
- [Status](#status)
- [Research notes](#research-notes)
- [OpenSpec](#openspec)

---

## What this repo is

`brain-portfolio-forever` is a **machine-queryable specification** for the live
portfolio site at [stussysenik.com](https://stussysenik.com). The specification
is written as a small Ruby DSL split across many files — each file owns one
concept (a section, a store, a subsystem, a design token layer, or a
cross-cutting graph) and every file carries a `meta` block at the top that
makes it greppable.

Two principles govern everything here:

1. **The DSL is the map, the code is the territory.** If they disagree, the
   code wins. The map is maintained to describe the territory, not to define it.
2. **Every file has a `meta` block that is the query interface.** Grep `meta`
   blocks to find anything. Read one file at a time — each file is designed to
   stand alone.

The DSL is paired with three surfaces that make it consumable:

- A **Ruby REPL** (`system/repl.rb`) for single-operator exploration via IRB
- A **multi-role Studio REPL** (`system/studio.rb`) for team-shaped work
- A **web chat endpoint** (`api/chat.js`) that stuffs the full DSL into Claude
  Sonnet as system context, so anyone with the password can ask questions over
  HTTP

The SvelteKit frontend (`src/`) is a small mobile-first PWA called **GLYPH //
OPCODE** that surfaces some of the DSL as a 3-pane mission-control interface.

## What this repo is NOT

- **Not a CMS.** Content and configuration mutations happen in
  `portfolio-forever`'s `/admin` route, which writes to Convex. The DSL is
  read-only with respect to live content.
- **Not the source of truth for the live site.** The live SvelteKit routes and
  Convex schema in `portfolio-forever` are authoritative. This repo is
  downstream of them — a narrative layer that captures what each part means.
- **Not auto-synchronized with the code yet.** The DSL is hand-authored today.
  A drift audit is on the roadmap (see
  [docs/research/2026-04-13-live-portfolio-ideation.md](docs/research/2026-04-13-live-portfolio-ideation.md)
  for three candidate sync strategies).

## Relationship to portfolio-forever

```
  brain-portfolio-forever (this repo)     portfolio-forever  (sister repo)
  ─────────────────────────────           ─────────────────────────────────
  The map                                 The territory
  Narrative / semantics                   SvelteKit 5 + Convex + Vercel
  Hand-authored Ruby DSL                  Typed Convex schema + live data
  Read-only                               Mutates via /admin
  Grepped by agents                       Browsed by humans

       ╲                                       ╱
        ╲                                     ╱
         ╲                                   ╱
          │   Convex schema + route tree    │
          │   are the source of truth;      │
          │   DSL describes them.           │
          │                                 │
          ╰─────────────────────────────────╯
```

A change in `portfolio-forever` (new route, new Convex field, new section)
should eventually be reflected in the DSL here — via a future drift audit, not
by hand. Until that lands, expect occasional drift. When in doubt, the Convex
schema wins.

## Quick start

### Prerequisites

- Ruby 3.0+
- Node 20+ and npm (for the PWA and chat endpoint)
- Optional: `NIM_API_KEY` in `.env.local` for the Ruby REPL's `q "..."` helper
- Optional: `ANTHROPIC_API_KEY` in `.env.local` for `api/chat.js` and the
  Studio web surface

### Talk to the brain from the terminal

```bash
# founder's solo REPL
ruby system/repl.rb

# inside IRB:
q "what depends on mux?"
find :works
what_uses :themes
audit
help
exit
```

### Run the SvelteKit PWA locally

```bash
npm install
npm run dev
# visit http://localhost:5173
# enter the gate password (see README.md status section)
```

### Query the web chat endpoint

```bash
curl -X POST https://brain.stussysenik.com/api/chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"what sections are archived?"}]}'
```

## Directory structure

```
system/
├── index.rb              ← THE entry point — always read first
├── kernel.rb             ← DSL loader, registry, NIM client
├── repl.rb               ← founder REPL (IRB + q helper)
├── studio.rb             ← multi-role team REPL (Ruby, working)
├── audit.rb              ← DSL integrity checks
├── builder.rb            ← DSL base classes
├── generator.rb          ← file scaffolding helpers
├── api.rb                ← programmatic DSL query API
├── history.rb            ← session tracking
├── sections/*.rb         ← 15 routable sections
├── stores/*.rb           ← 27 Convex tables with schemas and semantics
├── subsystems/*.rb       ← non-routable system layers (pixel engine, keyboard, progressive-repl)
├── design/*.rb           ← visual language (colors, typography, motion, layout, admin)
└── graphs/*.rb           ← cross-cutting views (dependencies, identity, media, controls, studio)

api/
└── chat.js               ← Vercel serverless chat endpoint

src/                      ← SvelteKit 5 PWA frontend (GLYPH // OPCODE)
├── app.html
├── hooks.server.ts       ← password gate
├── routes/               ← /, /login, /admin, …
└── lib/components/       ← MissionControl, ScratchupBoard, AdminSlider, …

docs/
└── research/             ← design notes and session reports

openspec/                 ← OpenSpec change proposals (mirrors sister repo)
├── config.yaml
├── project.md
└── changes/

tests/                    ← Vitest + Playwright test setup
public/, static/          ← PWA assets
```

## How to navigate the DSL

Every Ruby file under `system/` follows this shape:

```ruby
# header comment with file path

meta do
  id           :unique_key
  type         :section | :store | :subsystem | :design | :graph
  semantics    "One sentence — what this IS"
  depends_on   [:other_ids]
  feeds        [:other_ids]
  files        %w[real/path/in/portfolio-forever]
  status       :shipped | :proposed | :archived
  # ... other queryable fields
end

class Name < Section  # or Store, Subsystem, etc.
  # full behavioral semantics as a readable Ruby block
end
```

**Navigation rule of thumb:** start at `system/index.rb`, identify the concept
you care about, then drill into the one file that owns it. Every file is
self-contained — you do not need to read the rest of the repo to understand a
single file.

## The three Brain surfaces

This repo currently exposes the brain through three surfaces, each with a
different audience and stability:

| Surface | File | Audience | Status |
|---|---|---|---|
| **Founder REPL** | `system/repl.rb` | Solo exploration via IRB + NIM | Shipped |
| **Studio REPL** | `system/studio.rb` | Multi-role design team (Ruby) | Working, uncommitted — see below |
| **Web Chat** | `api/chat.js` | Anyone with the password, over HTTP | Shipped |

A fourth surface — the public **Progressive REPL** at `/play` — is designed in
`system/subsystems/progressive-repl.rb` but not built. It would expose the
brain to visitors of the live site, not as a chat widget but as the portfolio
itself.

The Studio surface has a companion web route under `src/routes/studio/` for
mobile access to the same corpus. See the
[research notes](docs/research/2026-04-13-live-portfolio-ideation.md) for the
active conversation about how all four surfaces relate.

## Query patterns

Grep-first patterns that answer common questions without reading every file:

| Question | How to find the answer |
|---|---|
| "What depends on Mux?" | `grep "depends_on.*:mux" system/sections/*.rb` |
| "What stores feed into hero?" | `grep "feeds.*:hero" system/stores/*.rb` |
| "Which sections are archived?" | `grep "archived.*true" system/sections/*.rb` |
| "What feature flags exist?" | Read `system/stores/feature-flags.rb` |
| "How does the pixel engine work?" | Read `system/subsystems/pixel-engine.rb` |
| "What are the 5 themes?" | Read `system/design/color-system.rb` |
| "What data does Works need?" | Read `system/sections/works.rb` — `depends_on` in meta |
| "Show me the dependency graph" | Read `system/graphs/dependencies.rb` |
| "What's the identity model?" | Read `system/graphs/identity.rb` |

Programmatic equivalents exist in `system/api.rb` and via the REPL helpers
`find(:id)`, `what_uses(:id)`, and `registry`.

## Chat over the web

`api/chat.js` is a Vercel serverless function that:

1. Walks `system/*.rb` at cold-start and concatenates every file
2. Feeds the full concatenation to Claude Sonnet as the system prompt
3. Accepts a `messages` array and returns a text completion

This means the chat endpoint has complete knowledge of the DSL every time
it cold-starts — there is no indexing step and no embedding store. The trade-off
is token cost per request; the benefit is zero infrastructure and 100% fresh
context.

**Endpoint:** `POST /api/chat` with body `{ messages: [{ role, content }, ...] }`.

**Requires:** `ANTHROPIC_API_KEY` environment variable in the Vercel project.

## Mobile PWA (GLYPH // OPCODE)

The SvelteKit frontend is a mobile-first PWA that currently surfaces:

- **3-pane mission control grid** (Workspace, Sidebar, Telemetry)
- **Scratchup Board** (draggable JS Doc brainstorming cards)
- **Multi-Brain Stack** (concurrent AI responses with surgical deletion)
- **Orientation logic** (pro-level mobile/desktop swapping)
- **Installable** — add to home screen for a full-screen experience
- **Offline asset caching** via the service worker in `src/service-worker.js`

The PWA is gated by a simple password check in `src/hooks.server.ts` — see the
status section below for the current access token if you need one.

## Audit

`system/audit.rb` is a small integrity engine that verifies:

1. Every section has a matching `*_entries` store (or warns if not)
2. Every `depends_on` entry points at a real id in the registry
3. Every store has a `:pattern` signature (`:crud_section`, `:singleton_config`,
   or `:platform`)

Run from the Ruby REPL:

```ruby
ruby system/repl.rb
> audit
```

Audit output is JSON with `passed`, `failed`, and `warnings` arrays. Failures
indicate the DSL has drifted from its own internal references and needs a
hand-edit.

**Roadmap:** extend `audit.rb` to also diff against the sister repo — see
[docs/research/2026-04-13-live-portfolio-ideation.md](docs/research/2026-04-13-live-portfolio-ideation.md)
for three candidate cross-repo sync strategies.

## Status

- **Branch:** `main`
- **Deployed at:** [brain.stussysenik.com](https://brain.stussysenik.com)
- **Gate password:** `surgical-utility-2026`
- **Last major commit:** see `git log -10`
- **Known in-flight work** (not always committed): studio web route, progressive
  REPL subsystem spec, admin primitive rollout. See the session report in
  `docs/research/` for the current state.

## Research notes

- **[2026-04-13 — Live-Portfolio Ideation Session](docs/research/2026-04-13-live-portfolio-ideation.md)**
  — archived ideation transcript, strategic finding about four overlapping
  vision artifacts, three sync strategies, and a cold-start brief for the next
  session.

## OpenSpec

This repo uses [OpenSpec](https://github.com/tuist/openspec) conventions for
change proposals. The structure mirrors the sister repo:

```
openspec/
├── config.yaml          ← schema marker
├── project.md           ← project context shown to AI
└── changes/             ← change proposals, one directory per change
```

Proposed changes go in `openspec/changes/<slug>/` and typically contain
`proposal.md`, `design.md`, `tasks.md`, and a `specs/` sub-directory. See
`openspec/project.md` for project-specific conventions.
