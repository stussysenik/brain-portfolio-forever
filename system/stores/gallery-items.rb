# ─── system/stores/gallery-items.rb ──────────────────────────────────────────
#
# Visual collection — images and videos organized by category (design,
# technology, art, film). Currently archived but retains full CRUD
# capability. Each item can reference a Mux-hosted video via
# mux_playback_id for inline playback.

meta do
  id                   :gallery_items
  type                 :store
  pattern              :crud_section
  convex_file          "convex/gallery.ts"
  schema_table         "galleryItems"
  indexes              [:by_order]
  feeds                [:gallery]
  subscribed_globally  false
  semantics            "visual collection — images and videos, currently archived"
end

store :gallery_items do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,    type: :string, required: true
      field :category, type: :enum, values: [:design, :technology, :art, :film]
      field :year,     type: :integer
    end

    group :media do
      field :thumbnail_url,   type: :string   # preview image
      field :full_url,        type: :string   # full-resolution image
      field :mux_playback_id, type: :string   # Mux-hosted video
    end

    group :content do
      field :description, type: :text
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleGallery do
    description  "visible items sorted by order — public API"
    returns      "GalleryItem[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullGallery do
    description  "ALL items including hidden — admin API"
    returns      "GalleryItem[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry,       description: "insert new gallery item with next order"
  mutation :updateEntry,       description: "patch item by ID"
  mutation :deleteEntry,       description: "remove item by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
  mutation :reorderEntries,    description: "batch-update order fields [{id, order}]"
end
