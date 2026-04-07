# ─── system/stores/lab-entries.rb ────────────────────────────────────────────
#
# Experimental projects — sandboxed, status-tagged, memory-budgeted. Each
# lab entry is a self-contained experiment with a slug (for /labs/[slug]
# routing), a four-value status lifecycle (stable, beta, experimental,
# archived), and runtime constraints (entry_point, memory_budget,
# required_features).
#
# The runtime group is unique to labs: it defines what the experiment
# needs to load (entry point script), how much memory it may consume
# (memory_budget), and which browser features it requires
# (required_features) so the UI can hide unsupported experiments.

meta do
  id                   :lab_entries
  type                 :store
  pattern              :crud_section
  convex_file          "convex/labs.ts"
  schema_table         "labEntries"
  indexes              [:by_order]
  feeds                [:labs]
  subscribed_globally  false
  semantics            "experimental projects — sandboxed, status-tagged, memory-budgeted"
end

store :lab_entries do
  includes :CRUDSection

  # ── Status lifecycle ────────────────────────────────────────────────────

  STATUSES = [:stable, :beta, :experimental, :archived].freeze

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,  type: :string,  required: true
      field :slug,   type: :string,  required: true, unique: true
      field :status, type: :enum,    values: STATUSES, default: :experimental
      field :date,   type: :string   # ISO date
    end

    group :content do
      field :description, type: :text
      field :tags,        type: :array, of: :string
    end

    group :runtime do
      field :entry_point,        type: :string   # script path within experiment
      field :memory_budget,      type: :integer   # bytes — kills if exceeded
      field :required_features,  type: :array, of: :string   # browser feature checks
    end

    group :media do
      field :source_url,     type: :string   # link to source code
      field :fallback_image, type: :string   # shown when experiment cannot load
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleLabs do
    description  "visible experiments sorted by order — public API"
    returns      "LabEntry[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullLabs do
    description  "ALL experiments including hidden — admin API"
    returns      "LabEntry[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry,       description: "insert new experiment with next order"
  mutation :updateEntry,       description: "patch experiment by ID"
  mutation :deleteEntry,       description: "remove experiment by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
  mutation :reorderEntries,    description: "batch-update order fields [{id, order}]"
end
