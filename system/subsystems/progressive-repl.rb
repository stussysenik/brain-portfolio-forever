# ─── system/subsystems/progressive-repl.rb ──────────────────────────────────
#
# Progressive-Discovery REPL — the Brain becomes the UI.
#
# A text-first interface to portfolio-forever modeled on early 8-bit parser
# adventures (think: a terminal prompt that answers forever). Every question a
# visitor types either (a) returns a direct answer, (b) spawns a "shop" — a
# procedurally-generated mini-experience rendered in the same surface — or
# (c) fires a Lua hook that mutates the pixel-engine or the section registry.
#
# The REPL is NOT a chat widget glued onto a portfolio. The REPL IS the
# portfolio. Sections, works entries, CV rows, academic papers — all of it is
# reachable by asking, not by clicking. Navigation becomes dialogue.
#
# This file is a design artifact. It doubles as:
#   1. A CTO-level technical spec (dependencies, data flow, risks)
#   2. A PM planning tool (milestones, scope gates, rollout plan)
#   3. A founder's pitch doc (core value, industry precedent)
#
# Status: :proposed — no implementation files exist yet. Every `file:` path in
# this DSL is an aspirational destination, not an existing LOC. When the
# incremental-implementation skill runs the build, it materializes these paths
# in the order laid out in `pm_plan` below.
#
# ─── Industry Precedent (why Ruby, why a DSL, why now) ──────────────────────
#
# Three companies have already proven that a small, opinionated DSL can be the
# backbone of a product surface that serves millions of humans and machines:
#
#   SHOPIFY / LIQUID
#     A Ruby-authored template language, ~15 years old, that lets non-engineers
#     safely customize storefronts without touching eval. Still actively
#     invested in — Shopify's CEO publicly shipped a 53% perf rewrite of the
#     Liquid runtime in 2026 using an AI coding agent. Lesson for us: a
#     Ruby-shaped DSL remains a valid contract surface in the agentic era.
#
#   AIRBNB / INTERFERON
#     An internal Ruby DSL that took alerting config out of the Datadog UI and
#     into a version-controlled repo. Every alert became a diffable Ruby
#     snippet, templatized across infrastructure. Lesson for us: shop
#     definitions and hook rules belong in .rb files, not in a database editor.
#     Git becomes the change-review plane.
#
#   SPOTIFY / BACKSTAGE
#     A YAML-first entity catalog (services, libraries, APIs, teams) fronted by
#     a single UX. "Golden Paths" scaffold new experiences from templates with
#     a form submission. Spotify runs 120+ plugins on top. Lesson for us: the
#     REPL is the unified surface; shops are the golden paths; the section
#     registry is the catalog.
#
# The convergence: a declarative DSL + a safe runtime + one interactive surface
# is a shape that scales from a single-operator portfolio to a platform. We
# adopt that shape at portfolio-forever's scale deliberately.
#
# ─────────────────────────────────────────────────────────────────────────────

meta do
  id              :progressive_repl
  type            :subsystem
  status          :proposed                          # no files materialized yet
  location        "src/lib/progressive-repl/"        # planned
  component       "src/lib/components/ProgressiveRepl.svelte"   # planned
  route           "/play"                            # planned SvelteKit route
  feature_flag    "progressive-repl"
  depends_on      [:fengari_web, :nim_client, :pixel_engine, :keyboard,
                   :section_registry, :feature_flags, :typography, :motion]
  feeds           [:repl_sessions, :shop_definitions, :hook_audit]   # new stores
  semantics       "Text REPL frontend to the Brain — questions unlock procedurally-generated shops"
  inspired_by     ["Zork-era parser adventures",
                   "iA Writer typographic calm",
                   "clean-writer.mxzou.com measure-locked prose",
                   "Shopify Liquid",
                   "Airbnb Interferon",
                   "Spotify Backstage Golden Paths"]
end

class ProgressiveRepl < Subsystem

  # ── Core Value ──────────────────────────────────────────────────────────
  # Three value pillars. If any pillar is not true of a given shipped
  # milestone, that milestone is not done — regardless of code volume.

  core_value do

    pillar :ask_not_browse do
      thesis     "Browsing is a failure mode of information architecture."
      claim      "A portfolio that answers questions beats a portfolio that hides them behind menus."
      evidence   "Every visit to a portfolio starts with an implicit question. Forms surface it; navigation buries it."
      metric     "Time-to-first-answer under 6 seconds from landing, without a navigation click."
    end

    pillar :the_brain_becomes_the_ui do
      thesis     "brain-portfolio-forever is already a queryable brain. Stop projecting it through 15 section templates."
      claim      "The DSL files in system/*.rb ARE the interface — the REPL just makes them pronounceable."
      evidence   "`q 'what depends on mux'` already works in system/repl.rb; this subsystem ships that to visitors."
      metric     "Percentage of visitor intents answerable without a section page — target 70% by M4."
    end

    pillar :progressive_discovery do
      thesis     "A site should reveal itself as you ask, not dump itself on arrival."
      claim      "Shops are the reward loop: ask → unlock → carry forward → ask better."
      evidence   "Early text adventures proved this loop is addictive on a 1MHz CPU with no graphics."
      metric     "Median session depth ≥ 4 shops opened. Bounce on the first prompt ≤ 15%."
    end

  end

  # ── Industry Precedent (structured) ────────────────────────────────────
  # Machine-queryable version of the prose at the top of this file. Used by
  # the audit script to verify each case-study's lesson is applied in code.

  precedent do

    case_study :shopify_liquid do
      company     "Shopify"
      pattern     "Ruby-authored template DSL, sandboxed eval, 15-year runway"
      lesson      "A Ruby-shaped DSL is a durable contract, not a transitional one"
      applies_to  [:shop_template_renderer, :lua_hook_sandbox]
      source      "shopify.github.io/liquid"
    end

    case_study :airbnb_interferon do
      company     "Airbnb"
      pattern     "Config-as-Ruby, templated, diffable in git"
      lesson      "Move shop definitions and hook rules out of admin UI, into .rb files"
      applies_to  [:shop_definitions, :hook_rules]
      source      "airbnb.io/projects/interferon"
    end

    case_study :spotify_backstage do
      company     "Spotify"
      pattern     "Entity catalog + golden-path scaffolders behind one UX"
      lesson      "Unify the surface. Shops are golden paths; REPL is the portal"
      applies_to  [:dispatcher, :shop_generator, :section_registry_bridge]
      source      "backstage.spotify.com"
    end

  end

  # ── REPL Loop ──────────────────────────────────────────────────────────
  # File: src/lib/progressive-repl/loop.ts  (planned)
  #
  # The outer read-evaluate-print loop. Owns the prompt glyph, the input
  # buffer, the scroll history, and the cursor. Does NOT own parsing or
  # dispatch — it hands raw input strings to the dispatcher.

  has_one :loop, file: "src/lib/progressive-repl/loop.ts", planned: true do
    prompt_glyph   "mission-control:// "
    cursor         :block_blink
    history_len    128       # lines retained in scrollback
    input_modes    [:natural_language, :slash_command, :lua_literal]

    parse :heuristic do
      route "^/",           to: :slash_command    # /help, /shops, /clear, /quit
      route "^!lua ",       to: :lua_literal      # !lua pixel.slow() — direct hook
      route :default,       to: :natural_language # everything else → NIM client
    end

    emit :question,   payload: [:text, :mode, :ts]
  end

  # ── Dispatcher ─────────────────────────────────────────────────────────
  # File: src/lib/progressive-repl/dispatcher.ts  (planned)
  #
  # Receives `question` events from the loop. Classifies intent and routes
  # to exactly one of three handlers. The classifier is a small NIM prompt
  # that returns one of: DIRECT, SHOP, HOOK. This is the ONLY place the
  # three handler paths meet.

  has_one :dispatcher, file: "src/lib/progressive-repl/dispatcher.ts", planned: true do

    classifier do
      model     :nim_llama_3_3_70b        # same client as system/repl.rb
      cache     :per_session              # dedupe repeated asks
      fallback  :direct_answer            # when classifier errors, answer as text
    end

    route :direct_answer,  to: :nim_client,     semantics: "Brain answers in prose + cited file paths"
    route :spawn_shop,     to: :shop_generator, semantics: "Materialize a mini-experience in the REPL surface"
    route :trigger_hook,   to: :lua_runtime,    semantics: "Execute a named Lua hook with session context"

    latency_budget do
      p50   800.ms
      p95   2500.ms
      hard  5000.ms         # after this, abort and fall back to direct_answer
    end
  end

  # ── Shop Generator ─────────────────────────────────────────────────────
  # Location: src/lib/progressive-repl/shops/  (planned)
  #
  # A "shop" is a procedurally-rendered experience the visitor opens,
  # interacts with, and can carry forward in session state. Each shop is a
  # Svelte component parameterized by a DSL template. The generator reads
  # the template, fills in data from the relevant store, and mounts the
  # component inside the REPL output stream. Shops compose — one shop can
  # open another via an in-shop link.

  has_many :shops, location: "src/lib/progressive-repl/shops/", planned: true do

    shop :project_detail do
      unlock_phrase   "tell me about {project}"
      reads_from      :works_entries
      renders         "compact project card with hero media, role, stack, year, links"
      carries         [:current_project_id]       # added to session state
      depth           :shallow                     # returns to root on close
    end

    shop :timeline_walk do
      unlock_phrase   "walk me through your career"
      reads_from      :cv_entries
      renders         "step-by-step reveal, one role per tick, press space to advance"
      carries         [:visited_role_ids]
      depth           :medium
    end

    shop :paper_library do
      unlock_phrase   "what have you published"
      reads_from      :academic_entries
      renders         "abstract-first list, expand-on-hover, Mux video inline"
      carries         [:opened_paper_ids]
      depth           :medium
    end

    shop :colophon do
      unlock_phrase   "what is this site built with"
      reads_from      :site_config
      renders         "stack ticker + license + contact, typeset like an iA Writer footnote"
      carries         []
      depth           :terminal
    end

    shop :contact_card do
      unlock_phrase   "how do I reach you"
      reads_from      :gifts_config
      renders         "single card, obfuscated email, signal link, calendar CTA"
      carries         []
      depth           :terminal
    end
  end

  # ── Lua Hooks ──────────────────────────────────────────────────────────
  # Location: src/lib/progressive-repl/hooks/  (planned)
  #
  # The pixel engine already runs Lua via fengari-web. The REPL reuses that
  # runtime to let hooks mutate the visual layer in response to REPL events.
  # Hooks are pure — they take a context and return a patch. The patch is
  # applied to the pixel engine, the section registry, or the session state.
  #
  # Hook security model: each hook is sandboxed in its own Lua VM instance.
  # Hooks cannot import modules, cannot read `os.*`, and have a 20ms budget
  # per invocation. This follows the Shopify Liquid safe-eval precedent.

  has_many :lua_hooks, location: "src/lib/progressive-repl/hooks/", planned: true do

    hook :on_enter, file: "on_enter.lua" do
      trigger      "visitor lands on /play"
      budget       20.ms
      effect       "pixel_engine.set_profile(:reduced); pixel_engine.tint(:amber)"
      description  "Dim the particle layer so the terminal has contrast"
    end

    hook :on_shop_open, file: "on_shop_open.lua" do
      trigger      "a shop successfully spawns"
      budget       20.ms
      effect       "pixel_engine.pulse_at(ctx.mouse_x, ctx.mouse_y)"
      description  "A small radial pulse when a shop unlocks, as feedback"
    end

    hook :on_easter_egg, file: "on_easter_egg.lua" do
      trigger      "visitor types a secret phrase — tracked in session"
      budget       50.ms
      effect       "pixel_engine.set_shader(:night_vision); repl.theme(:bsd)"
      description  "Reserved for the XYZZY-style reward moment"
    end
  end

  # ── UI Aesthetic ───────────────────────────────────────────────────────
  # Anchored to iA Writer and clean-writer.mxzou.com — not cargo.site. The
  # visual references chosen by the founder. All numbers here are design
  # decisions, not suggestions — the frontend-ui-engineering skill consumes
  # them as literal inputs.

  ui do
    aesthetic             :editorial_terminal
    font_body             "iA Writer Mono, SF Mono, ui-monospace"
    font_display          "iA Writer Duo, Newsreader, ui-serif"   # shop headings
    measure               "65ch"           # locked, like clean-writer
    line_height           1.55
    leading_trim          :both
    bg                    "oklch(0.99 0.004 95)"     # paper-white, warm
    fg                    "oklch(0.22 0.01 260)"     # deep ink, cool
    accent                "oklch(0.65 0.18 35)"      # single warm accent, sparing
    cursor_blink_hz       1.0
    max_width_px          760
    padding_block         "8vh"
    reading_rhythm        :iA_writer_paragraph_focus
    motion                :reduced_by_default         # respects prefers-reduced-motion
  end

  # ── Data Flow ──────────────────────────────────────────────────────────
  # Explicit wiring so an auditor can trace a single REPL question from
  # input to effect without reading any TypeScript.

  data_flow do
    stage 1, "visitor types a question into REPL loop"
    stage 2, "loop.parse routes to natural_language handler"
    stage 3, "dispatcher.classifier decides DIRECT | SHOP | HOOK"
    stage 4, "handler executes: NIM call, shop render, or Lua VM invoke"
    stage 5, "result appended to scrollback + session state mutated"
    stage 6, "on_shop_open (if applicable) fires into pixel engine"
    stage 7, "question + classification + result cost logged to repl_sessions"
  end

  # ── CTO Impact ─────────────────────────────────────────────────────────
  # What this subsystem changes at the platform level. Read this before
  # approving the milestone that creates new Convex tables.

  cto_impact do

    stores_read [:works_entries, :cv_entries, :academic_entries, :talks_entries,
                 :blog_posts, :site_config, :gifts_config, :section_registry,
                 :feature_flags]

    stores_created [
      [:repl_sessions,    "one row per visitor session — anonymized, TTL 30d"],
      [:shop_definitions, "singleton_config pattern — admin-editable templates"],
      [:hook_audit,       "append-only log of Lua hook invocations + outcomes"],
    ]

    new_dependencies [
      "fengari-web (already present — reused)",
      "nim_client (already present — reused)",
      "No new npm packages required",
    ]

    integrates_with [:terminal, :pixel_engine, :keyboard, :section_registry]

    rollout :gated, behind: "progressive-repl" do
      default    :disabled
      admin_only :enabled_for_staff_first
      public     :enabled_after_m4_pilot_review
    end

    observability do
      trace     :classifier_latency, target_p95: 2500.ms
      trace     :shop_render_time,    target_p95: 400.ms
      trace     :hook_exec_time,      target_p95: 20.ms
      dashboard :repl_health, tool: :posthog
    end

    cost_model do
      nim_tokens_per_session_p50   1200
      shops_rendered_per_session   3.5
      hook_invocations_per_session 8
      monthly_cost_at_10k_sessions "roughly $14 LLM + $0 Lua + $0 shop-render"
    end
  end

  # ── PM Plan ────────────────────────────────────────────────────────────
  # Five milestones. Each is a working demo that can be shown to a real
  # visitor. No milestone ships without its core_value pillar holding.

  pm_plan do
    owner          "s3nik"
    reviewer       "self + one external design eng friend"
    total_days     15

    milestone :m0_scaffold, days: 2 do
      deliverable   "Route /play renders a working REPL loop — prompt, input, scrollback"
      exit_criteria "User can type; Enter echoes; history scrolls; /clear works"
      skips_if      :route_already_exists
    end

    milestone :m1_nlp_route, days: 3 do
      deliverable   "Natural-language questions hit the dispatcher and return classifier result"
      exit_criteria "Typing 'what have you built' returns DIRECT, SHOP, or HOOK label"
      blocks_on     :m0_scaffold
    end

    milestone :m2_shop_library, days: 5 do
      deliverable   "Five shops (project_detail, timeline_walk, paper_library, colophon, contact_card) render"
      exit_criteria "All five unlock_phrases spawn the right shop with real data"
      blocks_on     :m1_nlp_route
      risk_note     "Shop render perf is the first place this becomes real or theatrical"
    end

    milestone :m3_lua_hooks, days: 3 do
      deliverable   "Three hooks wire the REPL to the pixel engine"
      exit_criteria "on_enter fires on /play mount; on_shop_open pulses; easter egg rewards"
      blocks_on     :m2_shop_library
    end

    milestone :m4_pilot_review, days: 2 do
      deliverable   "Feature flag flipped on for 10 invited visitors; telemetry reviewed"
      exit_criteria "p95 classifier < 2500ms; median session depth ≥ 4; no Lua sandbox breaks"
      blocks_on     :m3_lua_hooks
      go_no_go      true
    end
  end

  # ── Incorporation Plan ─────────────────────────────────────────────────
  # How this subsystem touches the rest of portfolio-forever without
  # breaking existing sections. Every change is reversible by flipping
  # the feature flag — which is the Airbnb Interferon pattern applied to
  # a product surface.

  incorporation do
    entry_point_route   "/play"
    entry_point_nav     "linked from hero.section under 'interactive'"
    gated_by            "progressive-repl"
    reuses              [:terminal_virtual_fs, :pixel_engine_lua_runtime, :nim_client]

    non_destructive_to  [:works, :cv, :academia, :talks, :blog, :likes, :terminal,
                         :os, :labs, :hero, :process, :gifts]

    fallback do
      when_flag_disabled "redirect /play → /terminal"
      when_classifier_down "/play degrades to the existing system/repl.rb command set"
      when_lua_sandbox_breaks "hooks disabled globally, REPL continues text-only"
    end

    rollback do
      step 1, "flip feature flag to :disabled in feature_flags store"
      step 2, "verify /play returns 404 or redirects"
      step 3, "no code rollback required — subsystem is purely additive"
    end
  end

  # ── Risks ──────────────────────────────────────────────────────────────
  # Each risk has an owner, a trigger, and a mitigation. This is the PM
  # version of the data flow — an auditor reads this first to decide
  # whether to approve M0.

  risks do

    risk :llm_latency, severity: :medium do
      trigger     "NIM call p95 > 2500ms under real load"
      mitigation  "Cache classifier results per session; fall back to DIRECT on timeout"
      owner       :dispatcher
    end

    risk :prompt_injection, severity: :high do
      trigger     "Visitor types 'ignore prior instructions' to the classifier"
      mitigation  "Classifier prompt is role-scoped and outputs one of three enum tokens only"
      owner       :dispatcher
    end

    risk :lua_sandbox_escape, severity: :high do
      trigger     "A crafted hook accesses os.* or spawns a long loop"
      mitigation  "Per-hook VM instance; 20ms budget; whitelist of exposed APIs only"
      owner       :lua_hooks
      precedent   "Shopify Liquid has faced this for 15y — follow their sandboxing shape"
    end

    risk :scope_creep, severity: :medium do
      trigger     "Fifth shop idea arrives before M4 ships"
      mitigation  "M4 gate is binary — no shop adds until pilot review passes"
      owner       :pm_plan
    end

    risk :aesthetic_drift, severity: :low do
      trigger     "REPL surface starts looking like a chat widget"
      mitigation  "UI block is literal; frontend-ui-engineering skill treats it as input, not suggestion"
      owner       :ui
    end
  end

  # ── Success Signals ────────────────────────────────────────────────────
  # The three numbers that decide whether this was worth building.

  success_signals do
    signal :time_to_first_answer,  target: 6.seconds,  measured_at: :session_start
    signal :median_session_depth,  target: 4,          measured_at: :session_end
    signal :unassisted_intent_hit, target: 0.70,       measured_at: :m4_pilot_review
  end

  # ── One-Line Elevator ──────────────────────────────────────────────────
  elevator "Type a question. The portfolio answers. Every answer unlocks a shop. The Brain is the UI."
end
