# ─── system/graphs/studio.rb ─────────────────────────────────────────────────
#
# The Studio — a four-role team working the Brain as one surface.
#
# portfolio-forever has two Brain surfaces already: `system/repl.rb` (the
# founder's single-operator IRB) and the planned `progressive-repl`
# subsystem (the future public /play route). This graph defines a THIRD
# surface, built for a small design team working day-to-day:
#
#     ruby system/studio.rb
#
# The Studio is not a new application. It is a reshaping of the existing
# DSL + NIM client into a multi-role productivity loop. Every role shares
# the same Brain (kernel.rb's NIMClient, already primed with the full DSL
# registry as system context) but wears a different mask at the input
# layer. A shared corpus file accumulates institutional memory as the team
# works; git is the sync layer; the Brain reads the corpus as additional
# context on every query. Using the Studio strengthens the Studio — this
# is the dogfooding contract.
#
# Philosophy:
#   1. The DSL is the ground truth.      (design/*.rb, sections/*.rb)
#   2. The Brain is the senior designer. (kernel.rb::NIMClient)
#   3. Ruby is the productivity surface. (studio.rb)
#   4. Git is the sync layer.            (data/studio-corpus.md)
#   5. Every session teaches the next.   (self-learning loop)
#
# If you remove any layer, the Studio collapses into a chat widget.
# Keep them integrated.
#
# ─── How you (experience design engineer) actually use this ──────────────
#
# 08:47 Monday. Terminal open.
#
#     $ ruby system/studio.rb
#
# The screen clears. An iA-Writer-calm welcome block. One prompt glyph.
# You type `daily`. The Brain reads the last 24h of `studio-corpus.md`,
# spots the production designer's late-night note about gallery rhythm,
# and hands you a six-line morning brief. Two items to decide before
# 09:30.
#
#     > pd "what is the rhythm of the gallery grid right now"
#
# The production designer role prepends itself to your query. The Brain
# answers first-person ("My gallery grid lives in design/layout.rb:42-58
# and is column-ramp-fixed through 1400px. It should breathe above 1400."),
# citing its own .rb files. You agree.
#
#     > teach "gallery column ramp fluid above 1400px — morning brief decision"
#
# That line appends to `data/studio-corpus.md`. You push it. By 09:12 the
# interaction designer opens her Studio on another laptop and the decision
# is already in the Brain's context — because her query reads the corpus
# before calling NIM. No dashboard. No issue tracker. No sync job. Just
# Ruby and git.
#
#     > ix "how does the scroll affordance feel on works"
#
# Interaction designer role. Answer grounded in motion.rb + the fresh
# gallery decision. She teaches a rule about scroll snap. The corpus
# grows one more line.
#
# 11:00. Design review.
#
#     > review :layout
#
# The Brain walks every layout-affecting file in the registry, surfaces
# three tensions, and asks you to confirm or teach. Twelve minutes later
# the review is archived to `data/studio-log.jsonl`. The corpus grew
# by four lines. The product got sharper. Nothing shipped yet — but
# the next build session starts with a Brain that already read the room.
#
# Every session, the Brain gets sharper. The corpus is the team's shared
# memory. The DSL is the ground truth. Ruby is the surface.
#
# ─────────────────────────────────────────────────────────────────────────

meta do
  id             :studio
  type           :graph
  resolves_to    ["ruby system/studio.rb", "/studio on web"]
  entry_files    ["system/studio.rb",
                  "system/data/studio-corpus.yaml",
                  "src/routes/studio/+page.svelte",
                  "src/routes/studio/+page.server.ts",
                  "src/routes/studio/api/+server.ts"]
  reuses         [:nim_client, :kernel, :registry, :all_design_files, :svelte_kit_session_gate]
  infrastructure "local Ruby OR npm run dev + git + NIM_API_KEY (Ruby side) + ANTHROPIC_API_KEY (web side)"
  storage        :yaml                         # corpus is YAML, never JSON
  serialization  "js-yaml on web, stdlib yaml on Ruby — same file, both sides"
  semantics      "Multi-role team productivity surface over the Brain, with a self-learning YAML corpus"
end

module Studio

  # ── The Team ────────────────────────────────────────────────────────────
  # Four roles, one Brain. Each role is a thin mask at the input layer —
  # a role-specific system prompt prefix that primes the Brain for the
  # right craft. Every role consults a fixed set of design/*.rb files;
  # these consultations are HOW the design system stays load-bearing.

  team do

    role :interaction_designer do
      command         :ix
      craft           "flows, affordances, feedback loops, state transitions"
      daily_questions ["does this action feel safe to try",
                       "where is the undo",
                       "what does the error tell me",
                       "how does the cursor know what it can do"]
      consults        ["design/motion.rb",
                       "design/admin.rb",
                       "graphs/controls.rb",
                       "subsystems/keyboard.rb"]
      forbids         "talking about pixels without a state transition to justify them"
    end

    role :production_designer do
      command         :pd
      craft           "form, shape, editorial composition, grid rhythm, measure"
      daily_questions ["is the column ramp breathing",
                       "where does the measure break",
                       "what is the vertical rhythm",
                       "does the caption want a serif"]
      consults        ["design/layout.rb",
                       "design/typography.rb",
                       "design/atomic-hierarchy.rb"]
      forbids         "proposing a new component before a layout ratio justifies it"
    end

    role :industrial_designer do
      command         :ind
      craft           "physical feel, object-ness, tactile weight, material honesty"
      daily_questions ["does this surface feel heavy or light",
                       "what is the apparent material",
                       "where is the edge, where is the shadow",
                       "does the motion respect inertia"]
      consults        ["design/color-system.rb",
                       "design/motion.rb",
                       "subsystems/pixel-engine.rb",
                       "graphs/media.rb"]
      forbids         "gradients without a physical reason"
    end

    role :experience_design_engineer do
      command         :edx
      craft           "the glue — sees all, owns nothing, ships everything"
      daily_questions ["is the DSL still the ground truth",
                       "which store is this decision going to move",
                       "what rolls back if this fails",
                       "who else needs to know"]
      consults        ["index.rb",
                       "graphs/dependencies.rb",
                       "graphs/identity.rb",
                       "graphs/studio.rb",
                       "all of design/",
                       "all of subsystems/"]
      forbids         "nothing — this role is the escape hatch"
    end

  end

  # ── Surfaces ────────────────────────────────────────────────────────────
  # Three Brain surfaces. Same kernel, same NIM client, different audiences
  # and different lifecycles.

  surfaces do

    surface :founder_repl do
      file      "system/repl.rb"
      audience  "s3nik, solo, exploratory"
      stability :stable_since_d135418
      voice     "first-person brain, uncapped creativity"
      use_when  "hunting for something, testing an idea, auditing"
    end

    surface :studio_repl_desktop do
      file      "system/studio.rb"
      audience  "design team on a laptop, exploratory"
      stability :shipped
      inference :nim_llama_via_kernel_rb
      voice     "role-masked brain, corpus-informed, terminal-calm"
      use_when  "deep work at a desk — IRB, full Ruby registry, long sessions"
    end

    surface :studio_web_mobile do
      file      "src/routes/studio/+page.svelte"
      api       "src/routes/studio/api/+server.ts"
      route     "/studio"
      audience  "design team on a phone, quick teach-backs and brief pings"
      stability :shipped_this_session
      inference :anthropic_claude_sonnet_via_direct_fetch
      voice     "role-masked brain, corpus-informed, iA-Writer calm"
      use_when  "morning brief on the bus, teach-back at the coffee shop, handoff from bed"
    end

    surface :progressive_repl do
      file      "system/subsystems/progressive-repl.rb"
      audience  "public visitors to stussysenik.com/play"
      stability :designed_not_built
      voice     "visitor-friendly brain with shop spawning"
      use_when  "the portfolio is the product"
    end

    invariant "All three surfaces must share the same kernel.rb::NIMClient. If they drift, they stop being one Brain."
  end

  # ── Rituals ─────────────────────────────────────────────────────────────
  # Scripted session shapes. Each is a named sequence the team triggers
  # by typing one word. Rituals keep the studio a studio, not a chat.

  rituals do

    ritual :morning_brief, command: :daily do
      reads     [:studio_log_last_24h, :studio_corpus_tail]
      asks      "synthesize what the studio touched yesterday and what is open today"
      outputs   "six lines or fewer — the brief is not a report"
      follows   :none
      time      "once per person per morning"
    end

    ritual :design_review, command: :review do
      argument  :facet    # :layout | :motion | :color | :typography | :hierarchy
      reads     [:all_design_files_in_facet, :relevant_stores]
      asks      "surface three tensions in this facet and ask me to confirm or teach"
      outputs   "tensions list + teach prompts"
      follows   :morning_brief
      time      "12 minutes, weekly or before a ship"
    end

    ritual :handoff, command: :handoff do
      argument  :from_role
      reads     [:studio_corpus_since_last_handoff, :open_decisions]
      asks      "summarize what is safe to act on, what is still undecided, what needs me"
      outputs   "three columns — SAFE, OPEN, NEEDS_ME"
      follows   :design_review
      time      "end of day"
    end

    ritual :retro, command: :retro do
      argument  :week
      reads     [:studio_log_last_7d, :studio_corpus_growth]
      asks      "what did the corpus learn this week, and what decision patterns repeated"
      outputs   "one paragraph + corpus growth stat"
      follows   :handoff
      time      "Friday afternoon"
    end

    ritual :teach, command: :teach do
      argument  :note_string
      writes    :studio_corpus_md
      asks      "confirm and rephrase the note for the corpus header style"
      outputs   "confirmation + appended line"
      follows   :any
      time      "whenever a decision crystallizes"
    end

  end

  # ── Self-Learning Loop ──────────────────────────────────────────────────
  # How sessions teach the next session. The loop is deliberately simple —
  # the whole mechanism is one file append and one file read.

  self_learning do

    step 1, "Team member types a question via a role command (ix/pd/ind/edx)"
    step 2, "studio.rb reads the tail of data/studio-corpus.md (last 40 lines by default)"
    step 3, "Corpus tail is prepended to the user prompt as [CORPUS CONTEXT]"
    step 4, "NIMClient.query runs with the full DSL registry + corpus context + role prefix"
    step 5, "Response streams back; full Q&A appends to data/studio-log.jsonl"
    step 6, "If the session teaches something, `teach` appends a one-line decision to data/studio-corpus.md"
    step 7, "Git commit + push — the corpus is now visible to every Studio on every laptop"
    step 8, "Next query anywhere on the team re-reads the corpus tail; the loop closes"

    corpus do
      path             "system/data/studio-corpus.yaml"
      format           :yaml_single_doc
      schema           ({ decisions: [{ ts: :iso8601, role: :string, text: :string, cites: [:string] }] })
      tail_size        40        # decisions read into context per query
      max_size         2000      # decisions before rotation
      rotation_policy  :weekly_archive_to_data_corpus_archive_yaml
      tracked_in_git   true
      reviewed_by      :retro_ritual
      rationale        "YAML, not JSON — human-ergonomic, mobile-editable, diffable in PRs"
    end

    log :dropped do
      rationale "The corpus is the ground truth. Raw session logs were noise. Rituals read the corpus tail only."
    end
  end

  # ── Dogfooding Contract ────────────────────────────────────────────────
  # The Studio must strengthen the product. If a Studio session in week N
  # doesn't leave the product better than it found it, the Studio failed
  # that session. This is non-negotiable.

  dogfooding do

    rule "Every teach must cite a DSL file path — no floating opinions"
    rule "Every design_review must produce at least one teach or one file edit"
    rule "Every retro must identify one ritual the team skipped and say why"
    rule "If the corpus grows without the product changing, the team is chatting, not designing"
    rule "If the product changes without the corpus growing, the team is flying blind"

    invariant "Studio sessions are diffable — you can grep the corpus and log for any decision"
    invariant "The Brain's voice is the product's voice — if they drift, the kernel.rb system prompt is wrong"
  end

  # ── Deployment (Redesigned) ────────────────────────────────────────────
  # The new deployment model. Zero infrastructure. Ruby + git + one API key.

  deployment do

    # ── Desktop surface (Ruby) ────────────────────────────────────────
    desktop do
      prerequisite :ruby,        version: ">= 3.0"
      prerequisite :nim_api_key, location: ".env.local", var: "NIM_API_KEY"
      install do
        step 1, "clone brain-portfolio-forever"
        step 2, "echo 'NIM_API_KEY=...' >> .env.local"
        step 3, "ruby system/studio.rb"
      end
      runs_where "the team member's laptop"
    end

    # ── Web surface (SvelteKit, mobile-first) ────────────────────────
    web do
      prerequisite :node,             version: ">= 20"
      prerequisite :npm,              version: :any
      prerequisite :anthropic_api_key, location: ".env.local", var: "ANTHROPIC_API_KEY"

      install do
        step 1, "cd brain-portfolio-forever"
        step 2, "echo 'ANTHROPIC_API_KEY=sk-ant-...' >> .env.local"
        step 3, "npm install"
        step 4, "npm run dev"
        step 5, "visit http://localhost:5173/login, enter password, visit /studio"
      end

      mobile_access do
        # The phone needs to reach the laptop. Two ways:
        option 1, "same Wi-Fi: npm run dev -- --host 0.0.0.0, then http://<laptop-ip>:5173/studio"
        option 2, "tunnel:    cloudflared tunnel --url http://localhost:5173 (the tunnel.log in the repo was a prior attempt)"
        auth "both paths require the session cookie from /login"
      end

      gated_by do
        file   "src/hooks.server.ts"
        rule   "session cookie required for /studio and /studio/api; /login and /api/* are public"
        pattern "same gate as the rest of the app — non-destructive, single source of truth"
      end

      inference do
        provider :anthropic
        model    "claude-sonnet-4-20250514"
        method   :direct_fetch       # no @ai-sdk/anthropic, no @anthropic-ai/sdk — just fetch()
        rationale "zero new SDK deps, auditable, matches the Ruby side's direct-HTTP shape"
      end

      prod_path do
        status :not_yet
        why    "Vercel serverless functions have a read-only FS — teach writes would fail in prod"
        v2     "migrate corpus to Convex singleton_config store; keep YAML as the authoring format via a sync script"
        v2_cost "one new Convex table + 2 mutations + 1 query — ~80 LOC of TypeScript"
      end
    end

    # ── Shared ──────────────────────────────────────────────────────────
    sync do
      mechanism      :git
      cadence        :per_decision      # each `teach` → commit → push
      conflict_model :last_write_wins_on_corpus_append
      alternative    :none_needed
    end

    scale do
      team_size    "2–8 people — past that, shard the corpus by facet"
      cost         "Anthropic tokens (web) + NIM tokens (Ruby) — ~$10–20/month for an active 4-person studio"
      failure_mode "if inference is down, Studio degrades to corpus-read-only: teach still works, ask errors gracefully"
    end
  end

  # ── Design-System Integration ──────────────────────────────────────────
  # The load-bearing claim: this is not a chat with an LLM — it is a chat
  # with YOUR design system through a Brain that reads your design system.

  design_system_integration do

    anchor "Every role's `consults` list points at real files in design/*.rb"
    anchor "The NIM system prompt already contains the full registry — every file is already in context"
    anchor "The corpus only accepts decisions that cite a file path — see dogfooding rule 1"

    strengthens do
      strengthens :layout_rb,     "Every review :layout ritual writes back decisions that sharpen grid/measure"
      strengthens :motion_rb,     "Every ix question about affordance writes back decisions about timing/easing"
      strengthens :typography_rb, "Every pd question about measure writes back decisions about scale/rhythm"
      strengthens :color_system,  "Every ind question about material writes back decisions about OKLCH ranges"
      strengthens :pixel_engine,  "Every ind question about physical feel writes back Lua/shader parameters"
    end

    cycle do
      one   "Team asks a question"
      two   "Brain answers grounded in design/*.rb"
      three "Decision is taught back to the corpus"
      four  "Next session's Brain is richer by one decision"
      five  "A design/*.rb file gets a real edit — corpus + code stay coherent"
      six   "Product ships"
    end
  end

  # ── Core Value ─────────────────────────────────────────────────────────
  # Why this is the single most productive Ruby thing you should have.

  core_value do

    pillar :one_surface_one_brain do
      claim    "Four roles stop sharing Slack threads and start sharing a Brain"
      evidence "Every role's output goes through the same kernel.rb — impossible to drift"
      metric   "Zero duplicate decisions across a retro window"
    end

    pillar :ruby_is_the_ide do
      claim    "The DSL you already maintain is the productivity surface — no second tool"
      evidence "repl.rb already works; studio.rb is 200 lines on top of it"
      metric   "Onboarding a new designer = git clone + NIM key"
    end

    pillar :self_learning_in_plain_text do
      claim    "Institutional memory is a markdown file you can grep"
      evidence "corpus is git-tracked, human-readable, reviewable in a PR"
      metric   "Any decision from the last 90 days is retrievable in under 5 seconds"
    end

    pillar :dogfood_or_die do
      claim    "Using the Studio strengthens the product — or you stop using it"
      evidence "Dogfooding rules make untethered chat literally fail the retro"
      metric   "Weekly retro confirms at least one design/*.rb file was sharpened"
    end

    elevator "ruby system/studio.rb — four roles, one Brain, a markdown corpus that gets smarter every morning."
  end

end
