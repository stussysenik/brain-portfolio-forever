# ─── system/stores/talks-entries.rb ──────────────────────────────────────────
#
# Speaking engagements and interviews — the professional voice in public.
# Each entry carries an entry_type distinguishing talks from interviews,
# a timeline (year, month), and an optional links array for slides,
# recordings, and related resources.

meta do
  id                   :talks_entries
  type                 :store
  pattern              :crud_section
  convex_file          "convex/talks.ts"
  schema_table         "talksEntries"
  indexes              [:by_order]
  feeds                [:talks]
  subscribed_globally  false
  semantics            "speaking engagements and interviews — professional voice in public"
end

store :talks_entries do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,      type: :string,  required: true
      field :entry_type, type: :enum,    values: [:talk, :interview]
      field :category,   type: :string
    end

    group :timeline do
      field :year,  type: :integer
      field :month, type: :integer
    end

    group :content do
      field :description, type: :text
      field :links,       type: :array, of: :hash, schema: {
        label: :string,
        url:   :string
      }
      field :featured, type: :boolean, default: false
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleTalks do
    description  "visible entries sorted by order — public API"
    returns      "TalksEntry[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullTalks do
    description  "ALL entries including hidden — admin API"
    returns      "TalksEntry[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry,       description: "insert new talk/interview with next order"
  mutation :updateEntry,       description: "patch entry by ID"
  mutation :deleteEntry,       description: "remove entry by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
  mutation :reorderEntries,    description: "batch-update order fields [{id, order}]"
end
