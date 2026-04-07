# ─── system/stores/github-projects.rb ────────────────────────────────────────
#
# Synced GitHub repos — external code as portfolio evidence. This is the
# only store that receives data from an EXTERNAL source (GitHub API).
# A Convex action (github.syncRepos) pulls repos on demand, categorizes
# them by language, and writes them into Convex.
#
# Repos can be curated: enabled/disabled, featured, manually categorized.
# The sync writes identity + sync fields; the admin curates everything else.
# GitHub data feeds into terminal commands, works URLs, and lab source links.

meta do
  id                   :github_projects
  type                 :store
  pattern              :crud_section
  convex_file          "convex/github.ts"
  schema_table         "githubProjects"
  indexes              [:by_repo_name, :by_order]
  feeds                [:github, :terminal, :works, :labs]
  subscribed_globally  false
  semantics            "synced GitHub repos — external code as portfolio evidence"
end

store :github_projects do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :repo_name,   type: :string, required: true
      field :description, type: :text
      field :language,    type: :string
      field :url,         type: :string   # GitHub repo URL
    end

    group :curation do
      field :category, type: :string    # manually assigned or auto-categorized
      field :enabled,  type: :boolean, default: true
      field :featured, type: :boolean, default: false
    end

    group :sync do
      field :last_synced, type: :string   # ISO timestamp of last sync
    end

    group :display do
      field :order, type: :integer, default: 0
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_repo_name, fields: [:repo_name]
  index :by_order,     fields: [:order]

  # ── Sync action ─────────────────────────────────────────────────────────

  action :syncRepos do
    description  "pull repos from GitHub API and upsert into Convex"
    source       "GitHub API -> /users/stussysenik/repos"
    frequency    :on_demand
    categorizes  :by_language do
      design_eng  ["C", "C++", "Zig"]
      research    ["Python"]
      creative    ["Elixir", "Ruby"]
      tools       ["TypeScript", "JavaScript", "Lua", "Swift", :other]
    end
  end

  # ── Cross-system feeds ──────────────────────────────────────────────────

  feeds_into do
    terminal  "terminal commands reference GitHub repos via src/lib/terminal/github.ts"
    works     "project URLs can point to GitHub repos"
    labs      "lab experiments link sourceUrl to repos"
  end

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getAll do
    description  "all repos sorted by order — admin API"
    returns      "GitHubProject[]"
    sort_by      :order, direction: :asc
  end

  query :getEnabled do
    description  "enabled repos sorted by order — public API"
    returns      "GitHubProject[]"
    filters      enabled: true
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :updateProject,  description: "patch repo curation fields by ID"
  mutation :toggleEnabled,  description: "flip enabled boolean"
  mutation :reorderProjects, description: "batch-update order fields [{id, order}]"

  # ── Notes ───────────────────────────────────────────────────────────────
  # GitHub is the only external data source that writes INTO Convex.
  # Everything else in the system is Convex-native CRUD.
end
