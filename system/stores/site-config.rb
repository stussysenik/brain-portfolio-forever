# ─── system/stores/site-config.rb ────────────────────────────────────────────
#
# The master control panel. Globally subscribed — every page loads this
# via +layout.svelte. Controls the site mode (one-page, multi-page,
# reader, disabled), section ordering, parallax speed, nav behavior,
# hero visual, and footer metadata.
#
# Changing the mode field reorganizes the entire site layout. This is
# one of the most dangerous mutations in the system — changing mode
# from "one-page" to "multi-page" changes routing, navigation, and
# section rendering behavior across every page.

meta do
  id                   :site_config
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/siteConfig.ts"
  schema_table         "siteConfig"
  indexes              []
  feeds                [:layout, :nav, :all_sections]
  subscribed_globally  true
  semantics            "the master control panel — mode switch changes entire site behavior"
end

store :site_config do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :mode do
      field :mode, type: :enum, values: [:one_page, :multi_page, :reader, :disabled],
            default: :one_page
    end

    group :layout do
      field :section_order,  type: :array, of: :string   # ordered section IDs
      field :parallax_speed, type: :float, default: 0.5
    end

    group :nav do
      field :nav_mode, type: :string
    end

    group :hero do
      field :hero_visual, type: :string
    end

    group :footer do
      field :footer_edition, type: :string
      field :footer_year,    type: :integer
    end

    group :reader do
      field :reader_mode_route, type: :string
    end
  end

  # ── Audit tracking ─────────────────────────────────────────────────────

  audited_fields [:mode, :parallax_speed]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :get do
    description  "returns the site config document (first() or null)"
    returns      "SiteConfig | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsert do
    description  "create-or-update the site config singleton"
    audits       true, fields: [:mode, :parallax_speed]
  end

  # ── Global subscription ─────────────────────────────────────────────────
  # Subscribed in +layout.svelte — feeds site_mode and site_config_store
  # to every page. Mode changes cascade: one-page enables parallax and
  # stacked rendering; multi-page enables individual routes; reader
  # strips decoration; disabled shows maintenance page.
end
