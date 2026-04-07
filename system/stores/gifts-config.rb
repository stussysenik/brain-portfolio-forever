# ─── system/stores/gifts-config.rb ───────────────────────────────────────────
#
# Creative exchange manifesto — generosity as identity. A singleton
# document containing the gifts section's title, manifesto text,
# call to action, and contact email. Rendered as long-form prose
# in a scrollable manifesto container.

meta do
  id                   :gifts_config
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/gifts.ts"
  schema_table         "giftsConfig"
  indexes              []
  feeds                [:gifts]
  subscribed_globally  false
  semantics            "creative exchange manifesto — generosity as identity"
end

store :gifts_config do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :title,          type: :string
      field :manifesto,      type: :text     # long-form prose
      field :call_to_action, type: :text
      field :contact_email,  type: :string
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getGiftsConfig do
    description  "returns the gifts config document (first() or null)"
    returns      "GiftsConfig | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsertGiftsConfig do
    description  "create-or-update the gifts config singleton"
  end
end
