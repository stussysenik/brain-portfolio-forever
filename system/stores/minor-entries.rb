# ─── system/stores/minor-entries.rb ──────────────────────────────────────────
#
# Small life updates grouped by category — currently archived. Each entry
# is a short text note with a category, year, and optional longer note.
# Indexed by category_and_order for efficient grouped rendering. Unlike
# most CRUD stores, minor also exposes a getByCategory query for
# filtered access.

meta do
  id                   :minor_entries
  type                 :store
  pattern              :crud_section
  convex_file          "convex/minor.ts"
  schema_table         "minorEntries"
  indexes              [:by_category_and_order]
  feeds                [:minor]
  subscribed_globally  false
  semantics            "small life updates grouped by category — currently archived"
end

store :minor_entries do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :category, type: :string, required: true
      field :text,     type: :string, required: true
      field :year,     type: :integer
    end

    group :content do
      field :note, type: :text
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_category_and_order, fields: [:category, :order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleMinor do
    description  "visible entries sorted by order — public API"
    returns      "MinorEntry[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullMinor do
    description  "ALL entries including hidden — admin API"
    returns      "MinorEntry[]"
    sort_by      :order, direction: :asc
  end

  query :getByCategory do
    description  "entries filtered by category — used for grouped rendering"
    returns      "MinorEntry[]"
    param        :category, type: :string
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry,       description: "insert new minor entry with next order"
  mutation :updateEntry,       description: "patch entry by ID"
  mutation :deleteEntry,       description: "remove entry by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
  mutation :reorderEntries,    description: "batch-update order fields [{id, order}]"
end
