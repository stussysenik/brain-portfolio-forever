# ─── system/stores/themes.rb ─────────────────────────────────────────────────
#
# Theme definitions — 5 built-in themes, supports custom themes. Each
# theme stores a complete set of design tokens (colors, fonts, spacing,
# borders) and metadata (type: light/dark, default flag).
#
# Themes are applied via data-theme attribute on <html> and switched
# with the "t" keyboard shortcut. All 5 built-in themes use OKLCH
# colors for perceptual uniformity.
#
# Built-in themes:
#   minimal    — light, warm neutrals, electric blue accent (DEFAULT)
#   studio     — light, achromatic, true neutral accent
#   terminal   — dark, GitHub Dark palette, cyan accent
#   darkroom   — dark, SMPTE reference black, cyan accent
#   accessible — light, WCAG AAA compliant, bold weights

meta do
  id                   :themes
  type                 :store
  pattern              :platform
  convex_file          "convex/themes.ts"
  schema_table         "themes"
  indexes              [:by_theme_id]
  feeds                [:layout, :design_system]
  subscribed_globally  false
  semantics            "theme definitions — 5 built-in, supports custom themes"
end

store :themes do
  # ── Built-in themes ─────────────────────────────────────────────────────

  BUILT_IN = [:minimal, :studio, :terminal, :darkroom, :accessible].freeze

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :theme_id, type: :string, required: true, unique: true
      field :label,    type: :string
      field :type,     type: :enum, values: [:light, :dark]
    end

    group :tokens do
      field :colors,  type: :hash   # bg, text, accent, border, etc.
      field :fonts,   type: :hash   # sans, mono stacks
      field :spacing, type: :hash   # scale overrides
      field :borders, type: :hash   # radius, width overrides
    end

    group :meta do
      field :is_built_in, type: :boolean, default: false
      field :is_default,  type: :boolean, default: false
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_theme_id, fields: [:theme_id]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getAll do
    description  "all themes — public API"
    returns      "Theme[]"
  end

  query :getByThemeId do
    description  "single theme by ID"
    returns      "Theme | null"
    param        :theme_id, type: :string
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsert, description: "create-or-update a theme"
  mutation :delete, description: "remove a custom theme (cannot delete built-in)"
end
