# brain-portfolio-forever

> The queryable brain of [portfolio-forever](https://github.com/stussysenik/portfolio-forever).
> A multi-file Ruby DSL that agents and humans can traverse, query, and chat with.

## How to Navigate

1. **Start here:** Read `system/index.rb` — it's the catalog (~130 lines)
2. **Drill in:** Each entry points to a specific `.rb` file
3. **Every file is self-contained** — you can understand it without reading others
4. **Every file has a `meta` block** — machine-queryable metadata at the top

## Directory Structure

```
system/
  index.rb              ← THE entry point (always read first)
  sections/*.rb         ← 15 routable sections (works, cv, labs, etc.)
  stores/*.rb           ← 27 Convex tables with schemas and semantics
  subsystems/*.rb       ← Non-routable system layers (pixel engine, keyboard)
  design/*.rb           ← Visual language (colors, typography, motion, layout)
  graphs/*.rb           ← Cross-cutting views (dependencies, identity, media, controls)
```

## Query Patterns

To answer questions about the system, use these patterns:

| Question | How to find the answer |
|----------|----------------------|
| "What depends on Mux?" | `grep "depends_on.*:mux" system/sections/*.rb` |
| "What stores feed into hero?" | `grep "feeds.*:hero" system/stores/*.rb` |
| "Which sections are archived?" | `grep "archived.*true" system/sections/*.rb` |
| "What feature flags exist?" | Read `system/stores/feature-flags.rb` |
| "How does the pixel engine work?" | Read `system/subsystems/pixel-engine.rb` |
| "What are the 5 themes?" | Read `system/design/color-system.rb` |
| "What data does Works need?" | Read `system/sections/works.rb` → `depends_on` in meta |
| "Show me the dependency graph" | Read `system/graphs/dependencies.rb` |
| "What's the identity model?" | Read `system/graphs/identity.rb` |

## File Format

Every `.rb` file follows this structure:

```ruby
# Header comment with file path

meta do
  id           :unique_key
  type         :section | :store | :subsystem | :design | :graph
  semantics    "One sentence — what this IS"
  # ... queryable fields (depends_on, touches, files, etc.)
end

class Name < Section  # or store/module block
  # Rich Ruby DSL body with full behavioral semantics
end
```

## Cross-Repo Navigation

| What | Where |
|------|-------|
| **This system spec** | `~/Desktop/portfolio-system/` |
| **Implementation** | `~/Desktop/portfolio-forever/` |
| **Legacy monolith spec** | `~/Desktop/rb-portfolio-forever/SYSTEM.rb.md` |

## Key Principles

- **The DSL is the map, the code is the territory.** If they disagree, the code wins.
- **Every file path in the DSL maps to a real file.** No hand-waving.
- **`semantics` tells you what data MEANS**, not just what fields it has.
- **`meta` blocks are the query interface.** Grep them to find anything.
- **An agent should understand the full system by reading index.rb + relevant files.**
