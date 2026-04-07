# ─── system/stores/thumbnail-config.rb ───────────────────────────────────────
#
# Per-section thumbnail control — grid density, hover reveals, and aspect
# ratios. Each document targets a section and controls how its content
# previews render: how many columns, whether to show preview on hover,
# and what aspect ratio to enforce.
#
# Used primarily by works and academia sections where visual preview
# density is a design decision controlled by the admin.

meta do
  id                   :thumbnail_config
  type                 :store
  pattern              :platform
  convex_file          "convex/thumbnails.ts"
  schema_table         "thumbnailConfig"
  indexes              [:by_section]
  feeds                [:works, :academia]
  subscribed_globally  false
  semantics            "per-section thumbnail control — grid density, hover reveals, aspect ratios"
end

store :thumbnail_config do
  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :target do
      field :section, type: :string, required: true   # section identifier
    end

    group :layout do
      field :display_mode, type: :string   # grid, list, etc.
      field :columns,      type: :integer  # grid column count
    end

    group :behavior do
      field :show_preview,     type: :boolean, default: true
      field :preview_on_hover, type: :boolean, default: false
      field :aspect_ratio,     type: :string   # e.g. "16/9", "1/1", "4/3"
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_section, fields: [:section]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getBySection do
    description  "thumbnail config for a specific section"
    returns      "ThumbnailConfig | null"
    param        :section, type: :string
  end

  query :getAll do
    description  "all thumbnail configs — admin API"
    returns      "ThumbnailConfig[]"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsertConfig, description: "create-or-update thumbnail config for a section"
end
