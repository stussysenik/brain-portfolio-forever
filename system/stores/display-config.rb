# ─── system/stores/display-config.rb ─────────────────────────────────────────
#
# Per-section display overrides — how a section renders its content.
# Each document targets a section by ID and controls its view mode
# (grid, list, case-study, etc.) and background animation settings.
#
# The immune flag is special: when true, the section's viewMode is
# locked to "grid" and its animation cannot be changed. This prevents
# accidental visual breakage on sections that require grid layout.

meta do
  id                   :display_config
  type                 :store
  pattern              :platform
  convex_file          "convex/display.ts"
  schema_table         "displayConfig"
  indexes              [:by_section]
  feeds                [:works, :all_sections]
  subscribed_globally  false
  semantics            "per-section display overrides — how a section renders its content"
end

store :display_config do
  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :target do
      field :section, type: :string, required: true   # section identifier
    end

    group :view do
      field :view_mode, type: :string   # grid, list, case-study, minimal-list, etc.
    end

    group :animation do
      field :animation_bg,      type: :enum, values: [:none, :conway, :kanagawa, :balatro],
            default: :none
      field :animation_speed,   type: :float, default: 1.0
      field :animation_opacity, type: :float, default: 1.0
      field :immune,            type: :boolean, default: false
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_section, fields: [:section]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getBySection do
    description  "display config for a specific section"
    returns      "DisplayConfig | null"
    param        :section, type: :string
  end

  query :getAll do
    description  "all display configs — admin API"
    returns      "DisplayConfig[]"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsert, description: "create-or-update display config for a section"
end
