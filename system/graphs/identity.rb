# ─── system/graphs/identity.rb ───────────────────────────────────────────────
#
# Identity facets — professional, creative, curatorial, presentation.
#
# This isn't a website. It's a programmable identity. stussysenik.com.
#
# The portfolio expresses identity through four facets, each composed
# of different sections and data structures. Every field in every store
# encodes something about who the person is — career history (professional),
# aesthetic taste (creative), intellectual interests (curatorial), or
# self-presentation choices (presentation).
#
# The admin layer lets the identity be reshaped without touching code.
# The result resolves to stussysenik.com, a living system where every
# piece of data is a facet of identity made visible.

meta do
  id           :identity
  type         :graph
  resolves_to  "stussysenik.com"
  semantics    "Identity facets — professional, creative, curatorial, presentation"
end

module Identity

  # ── Professional Facet ──────────────────────────────────────────────────
  # "What have you built? Where have you worked? What do you know?"

  facet :professional do
    composed_from  [:works, :cv, :talks, :academia, :github]
    answers        "What have you built? Where have you worked? What do you know?"
    expressed_via  :structured_data

    metaprogrammed do
      note "CV types (work|education|award|publication|project) define career ontology"
      note "Works categories define practice domains"
      note "Talk entry_types (talk|interview) distinguish voice from conversation"
      note "Academia venues + authors encode intellectual network"
      note "GitHub repos prove the work exists — synced, not self-reported"
    end
  end

  # ── Creative Facet ─────────────────────────────────────────────────────
  # "How do you think? What do you play with? What's your aesthetic?"

  facet :creative do
    composed_from  [:terminal, :os, :labs, :pixel_engine, :ascii_visuals]
    answers        "How do you think? What do you play with? What's your aesthetic?"
    expressed_via  :interactive_experience

    metaprogrammed do
      note "Terminal commands define a virtual self (whoami, neofetch)"
      note "OS icons + windows define a nostalgic digital workspace"
      note "Lab statuses (stable|beta|experimental|archived) show thinking in progress"
      note "Pixel entity types + Lua scripts define a living visual signature"
    end
  end

  # ── Curatorial Facet ───────────────────────────────────────────────────
  # "What do you value? What do you think about? How do you give?"

  facet :curatorial do
    composed_from  [:likes, :blog, :gallery, :minor, :gifts, :process]
    answers        "What do you value? What do you think about? How do you give?"
    expressed_via  :collected_artifacts

    metaprogrammed do
      note "Likes categories define taste taxonomy"
      note "Blog tags define intellectual interests"
      note "Process phases define methodology as identity"
      note "Gifts manifesto defines generosity philosophy"
    end
  end

  # ── Presentation Facet ─────────────────────────────────────────────────
  # "How do you want to be perceived? What mood? What fidelity?"

  facet :presentation do
    composed_from  [:themes, :site_modes, :typography, :motion, :layout]
    answers        "How do you want to be perceived? What mood? What fidelity?"
    expressed_via  :design_system

    metaprogrammed do
      note "5 themes = 5 moods (minimal, studio, terminal, darkroom, accessible)"
      note "9 fonts = 9 voices"
      note "3 site modes = 3 depths of engagement"
      note "Motion toggles = respect for the viewer's preferences"
      note "Depth controller (5min/15min/full) = respect for the viewer's time"
      note "9 entry highlight colors = per-project emotional coding"
    end
  end

  # ── Admin Meta-Facet ───────────────────────────────────────────────────
  # The admin is the mechanism for reshaping identity without code.

  meta :admin do
    purpose        "reshape any facet of identity without touching code"
    authenticated  :clerk, allowed: ["stussysenik", "s3nik"]

    capabilities do
      capability :compose_pages,       "arrange sections into page compositions"
      capability :reorder_sections,    "change the order sections appear"
      capability :toggle_visibility,   "show or hide any section or entry"
      capability :tune_typography,     "adjust hero name size, weight, spacing, line height"
      capability :switch_themes,       "select from 5 built-in themes"
      capability :control_animations,  "toggle and configure background animations"
      capability :curate_content,      "create, edit, delete entries in any section"
      capability :sync_github,         "pull latest repo data from GitHub"
      capability :preview_live,        "see changes in real-time via preview drawer"
      capability :audit_changes,       "browse change history for any tracked field"
    end

    audit_trail  :admin_history
  end

  # ── Resolution ─────────────────────────────────────────────────────────
  # All four facets resolve to a single URL: stussysenik.com.

  resolves_to "stussysenik.com" do
    source_of_truth  :convex
    shaped_by        :admin
    rendered_by      :sveltekit
    deployed_on      :vercel
    proven_by        :github
    tracked_by       :posthog
    guarded_by       :sentry
    scripted_by      :lua
  end
end
