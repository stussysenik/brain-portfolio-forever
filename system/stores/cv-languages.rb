# ─── system/stores/cv-languages.rb ───────────────────────────────────────────
#
# Language proficiencies displayed in the CV section. Each entry pairs a
# spoken language with a proficiency level. Ordered and toggleable like
# other CRUD section entries.

meta do
  id                   :cv_languages
  type                 :store
  pattern              :crud_section
  convex_file          "convex/languages.ts"
  schema_table         "cvLanguages"
  indexes              [:by_order]
  feeds                [:cv]
  subscribed_globally  false
  semantics            "language proficiencies displayed in CV section"
end

store :cv_languages do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :name,  type: :string, required: true
      field :level, type: :string    # e.g. "native", "fluent", "intermediate"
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
    description  "visible languages sorted by order — public API"
    returns      "CvLanguage[]"
  end

  query :getFull do
    description  "ALL languages including hidden — admin API"
    returns      "CvLanguage[]"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :create,  description: "add a language entry"
  mutation :update,  description: "patch language by ID"
  mutation :delete,  description: "remove language by ID"
  mutation :toggle,  description: "flip visible boolean"
  mutation :reorder, description: "batch-update order fields"
end
