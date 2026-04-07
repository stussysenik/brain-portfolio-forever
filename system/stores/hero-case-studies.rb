# ─── system/stores/hero-case-studies.rb ──────────────────────────────────────
#
# Flagship project narratives shown on the hero section. Each case study
# tells the "why" behind a project: the problem, the constraint, the
# result, the time to ship, the framework, and the role. These are the
# stories that make the portfolio more than a grid of screenshots.
#
# Unlike works_entries which are about WHAT was built, case studies are
# about WHY and HOW — the narrative spine of the hero visual area.

meta do
  id                   :hero_case_studies
  type                 :store
  pattern              :crud_section
  convex_file          "convex/heroCaseStudies.ts"
  schema_table         "heroCaseStudies"
  indexes              [:by_order]
  feeds                [:hero]
  subscribed_globally  false
  semantics            "flagship project narratives — the 'why' behind the work, shown on hero"
end

store :hero_case_studies do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,     type: :string, required: true
      field :role,      type: :string
      field :framework, type: :string
    end

    group :content do
      field :problem,      type: :text
      field :constraint,   type: :text
      field :result,       type: :text
      field :time_to_ship, type: :string   # e.g. "3 weeks", "2 months"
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
    description  "visible case studies sorted by order — public API"
    returns      "HeroCaseStudy[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFull do
    description  "ALL case studies including hidden — admin API"
    returns      "HeroCaseStudy[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry,       description: "insert new case study with next order"
  mutation :updateEntry,       description: "patch case study by ID"
  mutation :deleteEntry,       description: "remove case study by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
end
