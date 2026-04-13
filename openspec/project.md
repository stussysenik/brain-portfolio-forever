# Project Context — brain-portfolio-forever

## Purpose

`brain-portfolio-forever` is the **queryable semantic map** of
[portfolio-forever](https://github.com/stussysenik/portfolio-forever), the
live site at stussysenik.com. It is written as a multi-file Ruby DSL that
agents and humans can traverse, query, and chat with — not a runtime, not a
CMS, and not a build tool.

The DSL captures what each part of the live site *means*, how parts depend on
each other, and what patterns govern them. The sister repo owns the
implementation; this repo owns the narrative and the cross-cutting views.

## Tech Stack

- **DSL:** pure Ruby (no Rails, no ActiveRecord). Loaded via
  `system/kernel.rb` into an in-memory registry. Ruby 3.0+.
- **Web surfaces:**
  - SvelteKit 5 + Vite + Bun for the mobile-first PWA (`src/`)
  - Vercel serverless function for the chat endpoint (`api/chat.js`)
- **LLM integrations:**
  - NVIDIA NIM (llama 3.3 70b) via `system/kernel.rb::NIMClient` — Ruby side
  - Anthropic Claude Sonnet via direct `fetch()` — web side (`api/chat.js`)
- **Data layer:** none directly — the DSL is stateless; live content lives in
  the sister repo's Convex deployment.

## Project Conventions

### DSL file shape

Every file under `system/` follows this structure:

```ruby
# header comment with the file path

meta do
  id          :unique_symbol
  type        :section | :store | :subsystem | :design | :graph
  semantics   "One sentence — what this IS"
  depends_on  [:other_ids]
  feeds       [:other_ids]
  files       %w[real/path/in/portfolio-forever]
  status      :shipped | :proposed | :archived
end

class Name < BaseClass
  # readable Ruby block with full behavioral semantics
end
```

`meta` blocks are the query interface — grep them to find anything. Every file
is self-contained and should be readable in isolation.

### Store patterns

Every store file declares a `pattern:` of one of three values:

- `:crud_section` — per-section content tables (works_entries, cv_entries, …)
- `:singleton_config` — one-row config tables (site_config, hero_config, …)
- `:platform` — cross-cutting tables (feature_flags, pages, admin_history, …)

The audit engine in `system/audit.rb` fails if any store lacks a pattern.

### Section clusters

Sections are organized into three narrative clusters, as declared in
`system/index.rb`:

- **professional** — works, cv, talks, academia, github ("what have you built")
- **creative** — terminal, os, labs, hero ("how do you think")
- **curatorial** — blog, gallery, likes, minor, gifts, process ("what do you value")

### Brain surfaces

Three surfaces currently expose the DSL; a fourth is designed but not built:

| Surface | File | Audience |
|---|---|---|
| Founder REPL | `system/repl.rb` | Solo exploration |
| Studio REPL (Ruby + web) | `system/studio.rb` + `src/routes/studio/` | Multi-role team |
| Web Chat | `api/chat.js` | HTTP clients with password |
| Progressive REPL (planned) | `system/subsystems/progressive-repl.rb` | Public /play route |

## Architecture Patterns

### The DSL is downstream of code

The DSL describes the code, not the other way around. When they disagree, the
code wins. A future drift audit will surface the disagreement automatically —
until then, expect occasional staleness.

### Every graph is a cross-cutting view

Files under `system/graphs/` are not implementation concerns — they are
perspectives across the whole system (dependencies, identity, media, controls,
studio). Graphs are where you look when a question spans more than one
section or subsystem.

## Domain Context

- 15 sections, 27 stores, 3 subsystems, 6 design files, 5 graphs as of 2026-04-13
- Live site: stussysenik.com (implementation in `portfolio-forever`)
- This repo deploys to [brain.stussysenik.com](https://brain.stussysenik.com)
- Mobile-first PWA under `src/` is called GLYPH // OPCODE

## Important Constraints

- **Hand-authored DSL.** No code generation touches `system/*.rb` files today.
  A future sync strategy will change this — see
  `docs/research/2026-04-13-live-portfolio-ideation.md`.
- **Read-only with respect to live content.** If you need to mutate content or
  config on the live site, use `portfolio-forever/src/routes/admin/[pageId]`.
  This repo does not write to Convex.
- **LLM context cost.** `api/chat.js` stuffs the full DSL into the system
  prompt on every cold start. Each request carries the full DSL as input
  tokens. Watch cost if the DSL grows substantially.

## External Dependencies

- NVIDIA NIM (Ruby REPL + Studio Ruby side)
- Anthropic Claude Sonnet (web chat endpoint + Studio web side)
- Vercel (deployment)
- Sister repo: `portfolio-forever` at `~/Desktop/portfolio-forever/`
