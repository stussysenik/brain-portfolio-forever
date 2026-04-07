# ─── system/stores/hero-config.rb ────────────────────────────────────────────
#
# Hero section visual tuning — typography controls, ASCII art toggles,
# layout variant selection, and accent color. The hero_name_* fields
# control the massive hero typography and are audit-tracked because
# changing them has high visual impact.
#
# This config works alongside hero_case_studies and cv_profile to compose
# the hero section. The config controls HOW things look; the other stores
# control WHAT is shown.

meta do
  id                   :hero_config
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/hero.ts"
  schema_table         "heroConfig"
  indexes              []
  feeds                [:hero]
  subscribed_globally  false
  semantics            "hero section visual tuning — typography, ASCII toggles, layout variant"
end

store :hero_config do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :visuals do
      field :show_velocity,    type: :boolean, default: false
      field :show_ascii_donut, type: :boolean, default: true
      field :show_ascii_wave,  type: :boolean, default: true
      field :show_pixel_art,   type: :boolean, default: true
    end

    group :layout do
      field :layout, type: :enum, values: [:default, :diptych, :editorial, :stacked],
            default: :default
    end

    group :style do
      field :accent_color,            type: :string
      field :hero_name_size,          type: :string   # CSS font-size value
      field :hero_name_weight,        type: :integer  # font-weight
      field :hero_name_letter_spacing, type: :string  # CSS letter-spacing
      field :hero_name_line_height,   type: :string   # CSS line-height
      field :hero_name_text_wrap,     type: :string   # CSS text-wrap value
    end
  end

  # ── Audit tracking ─────────────────────────────────────────────────────

  audited_fields [
    :hero_name_size,
    :hero_name_weight,
    :hero_name_letter_spacing,
    :hero_name_line_height,
    :hero_name_text_wrap
  ]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :get do
    description  "returns the hero config document (first() or null)"
    returns      "HeroConfig | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsert do
    description  "create-or-update the hero config singleton"
    audits       true, fields: [:hero_name_size, :hero_name_weight,
                                :hero_name_letter_spacing, :hero_name_line_height,
                                :hero_name_text_wrap]
  end
end
