# ─── system/stores/feature-flags.rb ──────────────────────────────────────────
#
# Feature toggles — globally subscribed. Each flag has a key, category,
# and enabled boolean. The pixel-engine flag is the most important:
# it controls the entire PixelCanvas subsystem. Other flags gate
# experimental features, archived sections, and UI experiments.
#
# Globally subscribed via +layout.svelte so every page can check
# feature flags without additional queries. The admin manages flags
# through the FlagsCell control in the settings drawer.

meta do
  id                   :feature_flags
  type                 :store
  pattern              :platform
  convex_file          "convex/siteConfig.ts"
  schema_table         "featureFlags"
  indexes              [:by_key]
  feeds                [:all_sections, :pixel_engine, :layout]
  subscribed_globally  true
  semantics            "feature toggles — pixel-engine, experimental features, etc."
end

store :feature_flags do
  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :key,      type: :string, required: true, unique: true
      field :category, type: :string   # grouping for admin UI
    end

    group :toggle do
      field :enabled, type: :boolean, default: false
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_key, fields: [:key]

  # ── Audit tracking ─────────────────────────────────────────────────────

  audited_fields [:enabled]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getFeatureFlags do
    description  "all feature flags — globally subscribed"
    returns      "FeatureFlag[]"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :setFeatureFlag do
    description  "toggle a feature flag by key"
    audits       true, fields: [:enabled]
    param        :key, type: :string
    param        :enabled, type: :boolean
  end

  # ── Global subscription ─────────────────────────────────────────────────
  # Subscribed in +layout.svelte via "siteConfig.getFeatureFlags"
  # Feeds feature_flags_store which exposes isFeatureEnabled(key) helper
  # Most critical flag: "pixel-engine" controls entire PixelCanvas subsystem
end
