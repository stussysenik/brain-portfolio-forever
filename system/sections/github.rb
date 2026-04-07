# ─── system/sections/github.rb ───────────────────────────────────────────────
#
# Synced GitHub repos — external code as portfolio evidence.
#
# GitHub is the only external data source that writes INTO Convex.
# Everything else in the system is Convex-native. Repos are pulled from
# the GitHub API, categorized by language into design engineering,
# research, creative, and tools buckets, then curated (enabled/featured)
# by the admin. The synced data feeds into terminal commands, works
# project URLs, and labs source links.

meta do
  id           :github
  type         :external_source
  cluster      :professional
  semantics    "Synced GitHub repos — external code as portfolio evidence"
  data_table   :github_projects
  indexes      [:by_repo_name, :by_order]
  depends_on   []
  touches      []
  edited_by    nil
  files        convex: "convex/github.ts"
end

class GitHub < ExternalSource
  # ── Sync configuration ─────────────────────────────────────────────────

  sync do
    source    "GitHub API",
              endpoint: "https://api.github.com/users/stussysenik/repos"
    action    "github.syncRepos"
    frequency :on_demand
  end

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :repo_name,   type: :string, required: true
      field :description, type: :string
      field :language,    type: :string   # primary language from GitHub
      field :url,         type: :string   # full GitHub URL
    end

    group :curation do
      field :category, type: :enum, values: [:design_eng, :research, :creative, :tools]
      field :enabled,  type: :boolean, default: false
      field :featured, type: :boolean, default: false
    end

    group :sync do
      field :last_synced, type: :datetime
    end

    group :display do
      field :order, type: :integer, default: 0
    end
  end

  # ── Language → category mapping ─────────────────────────────────────────
  #
  # Repos are auto-categorized by their primary language. The admin can
  # override by setting category directly.

  LANGUAGE_CATEGORIES = {
    design_eng: %w[C C++ Zig],
    research:   %w[Python],
    creative:   %w[Elixir Ruby],
    tools:      %w[TypeScript JavaScript Lua Swift]
  }.freeze

  DEFAULT_CATEGORY = :tools   # anything not in the map above

  categorize_by :language do |lang|
    LANGUAGE_CATEGORIES.find { |_cat, langs| langs.include?(lang) }
                       &.first || DEFAULT_CATEGORY
  end

  # ── Downstream feeds ───────────────────────────────────────────────────
  #
  # GitHub data flows outward to other sections. These are read-only
  # references — GitHub never mutates these targets directly.

  feeds_into :terminal, as: "commands reference repos"
  feeds_into :works,    as: "project URLs"
  feeds_into :labs,     as: "source URLs"

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow :grid_or_list

    badge :language do
      colored_by :github_language_colors   # standard GitHub color map
    end

    badge :featured do
      style :accent_highlight
    end
  end

  # ── Notes ───────────────────────────────────────────────────────────────
  #
  # GitHub is the only external data source that writes INTO Convex —
  # everything else is Convex-native. The sync action pulls repos on
  # demand, normalizes them into the github_projects table, and applies
  # the language-based categorization. The admin then curates which repos
  # are enabled and which are featured.
end
