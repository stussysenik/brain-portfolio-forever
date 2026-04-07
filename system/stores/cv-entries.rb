# ─── system/stores/cv-entries.rb ─────────────────────────────────────────────
#
# Career timeline entries — experience, education, awards, publications,
# and projects. Each entry is typed using a five-value career ontology
# (work, education, award, publication, project) that determines its
# visual grouping and ordering within the CV section.
#
# Two indexes exist: by_type for filtering and by_type_order for sorted
# rendering within each career category.

meta do
  id                   :cv_entries
  type                 :store
  pattern              :crud_section
  convex_file          "convex/cv.ts"
  schema_table         "cvEntries"
  indexes              [:by_type, :by_type_order]
  feeds                [:cv]
  subscribed_globally  false
  semantics            "the structured career narrative — typed entries compose into a living resume"
end

store :cv_entries do
  includes :CRUDSection

  # ── Entry types (career ontology) ───────────────────────────────────────

  ENTRY_TYPES = [:work, :education, :award, :publication, :project].freeze

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,        type: :string,  required: true
      field :type,         type: :enum,    values: ENTRY_TYPES, required: true
      field :organization, type: :string
      field :location,     type: :string
    end

    group :timeline do
      field :start_date, type: :string   # ISO date or partial (e.g. "2019-03")
      field :end_date,   type: :string   # nil means "present"
    end

    group :content do
      field :description,   type: :text
      field :highlights,    type: :array, of: :string   # bullet points
      field :tools,         type: :array, of: :string   # technologies used
      field :collaborators, type: :array, of: :string
      field :url,           type: :string
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_type,       fields: [:type]
  index :by_type_order, fields: [:type, :order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleCV do
    description  "visible entries sorted by order — public API"
    returns      "CvEntry[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullCV do
    description  "ALL entries including hidden — admin API"
    returns      "CvEntry[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry do
    description  "insert new CV entry with type and next order"
    audits       true
  end

  mutation :updateEntry do
    description  "patch entry by ID"
    audits       true
  end

  mutation :deleteEntry do
    description  "remove entry by ID"
    audits       true
  end

  mutation :toggleVisibility do
    description  "flip visible boolean"
    audits       true
  end

  mutation :reorderEntries do
    description  "batch-update order fields [{id, order}]"
    audits       true
  end
end
