# ─── system/stores/academic-entries.rb ───────────────────────────────────────
#
# Research papers and academic reimplementations — the Re:mix intellectual
# identity. Each entry captures a paper's metadata (title, authors, venue,
# year) alongside multiple media links (thumbnail, paper PDF, source code,
# live demo, Mux video). This is where the portfolio intersects with
# academic work and creative reimagination of published research.

meta do
  id                   :academic_entries
  type                 :store
  pattern              :crud_section
  convex_file          "convex/academia.ts"
  schema_table         "academicEntries"
  indexes              [:by_order]
  feeds                [:academia]
  subscribed_globally  false
  semantics            "research papers and academic reimplementations — the Re:mix intellectual identity"
end

store :academic_entries do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,   type: :string,  required: true
      field :authors, type: :string
      field :venue,   type: :string
      field :year,    type: :integer
    end

    group :content do
      field :description, type: :text
    end

    group :media do
      field :thumbnail_url,   type: :string   # static preview image
      field :paper_url,       type: :string   # link to PDF
      field :code_url,        type: :string   # link to source code
      field :demo_url,        type: :string   # link to live demo
      field :mux_playback_id, type: :string   # Mux-hosted video demo
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleAcademia do
    description  "visible entries sorted by order — public API"
    returns      "AcademicEntry[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullAcademia do
    description  "ALL entries including hidden — admin API"
    returns      "AcademicEntry[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry,       description: "insert new academic entry with next order"
  mutation :updateEntry,       description: "patch entry by ID"
  mutation :deleteEntry,       description: "remove entry by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
  mutation :reorderEntries,    description: "batch-update order fields [{id, order}]"
end
