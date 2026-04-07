# ─── system/stores/cv-sections.rb ────────────────────────────────────────────
#
# Controls which CV subsections render and in what order. Each entry
# represents a named subsection (e.g. "Experience", "Education", "Skills")
# that can be toggled visible or reordered within the CV layout.

meta do
  id                   :cv_sections
  type                 :store
  pattern              :crud_section
  convex_file          "convex/sections.ts"
  schema_table         "cvSections"
  indexes              [:by_order]
  feeds                [:cv]
  subscribed_globally  false
  semantics            "controls which CV subsections render and in what order"
end

store :cv_sections do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :name, type: :string, required: true
      field :type, type: :string    # maps to CV entry type grouping
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisible do
    description  "visible sections sorted by order — public API"
    returns      "CvSection[]"
  end

  query :getFull do
    description  "ALL sections including hidden — admin API"
    returns      "CvSection[]"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :create,  description: "add a CV subsection"
  mutation :update,  description: "patch subsection by ID"
  mutation :delete,  description: "remove subsection by ID"
  mutation :toggle,  description: "flip visible boolean"
  mutation :reorder, description: "batch-update order fields"
end
