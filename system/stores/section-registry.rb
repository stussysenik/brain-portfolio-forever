# ─── system/stores/section-registry.rb ───────────────────────────────────────
#
# Section metadata — bento grid sizing, animation config, view mode
# defaults, and accent colors. Each document represents one section type
# and controls how it appears in the admin bento grid (cell_span,
# cell_aspect, preview_type) and its animation behavior.
#
# Being gradually superseded by the pages store's per-section config,
# but still the authoritative source for admin grid layout and
# animation defaults.

meta do
  id                   :section_registry
  type                 :store
  pattern              :platform
  convex_file          "convex/sectionRegistry.ts"
  schema_table         "sectionRegistry"
  indexes              [:by_section_id, :by_order]
  feeds                [:admin, :layout]
  subscribed_globally  false
  semantics            "section metadata — bento grid sizing, animation config. Being superseded by pages."
end

store :section_registry do
  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :section_id, type: :string, required: true, unique: true
      field :label,      type: :string
      field :route,      type: :string
    end

    group :display do
      field :order,         type: :integer, default: 0
      field :visible,       type: :boolean, default: true
      field :admin_visible, type: :boolean, default: true
      field :view_mode,     type: :string    # grid, list, case-study, etc.
      field :cell_span,     type: :integer   # bento grid column span
      field :cell_aspect,   type: :string    # bento grid aspect ratio
      field :preview_type,  type: :string    # which admin preview to render
    end

    group :animation do
      field :animation_bg,      type: :string    # none, conway, kanagawa, balatro
      field :animation_speed,   type: :float, default: 1.0
      field :animation_opacity, type: :float, default: 1.0
      field :immune,            type: :boolean, default: false   # locks viewMode to grid
    end

    group :data do
      field :data_table,   type: :string   # Convex table name
      field :accent_color, type: :string   # section-specific accent
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_section_id, fields: [:section_id]
  index :by_order,      fields: [:order]

  # ── Audit tracking ─────────────────────────────────────────────────────

  audited_fields [:view_mode, :animation_bg, :animation_speed, :animation_opacity]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getAll do
    description  "all section registry entries — admin API"
    returns      "SectionRegistryEntry[]"
    sort_by      :order, direction: :asc
  end

  query :getBySectionId do
    description  "single entry by section_id"
    returns      "SectionRegistryEntry | null"
    param        :section_id, type: :string
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsert,   description: "create-or-update a section registry entry"
  mutation :reorder,  description: "batch-update order fields"
  mutation :update,   description: "patch a single entry"
end
