# ─── system/sections/gallery.rb ───────────────────────────────────────────────
#
# Visual grid with lightbox — images and videos organized by category.
#
# Gallery is currently archived but retains its full DSL definition for
# future reactivation. It supports both static images and Mux-hosted video
# playback, with category-based filtering across design, technology, art,
# and film. Entries are ordered manually via drag-and-drop in the admin.

meta do
  id           :gallery
  type         :section
  cluster      :curatorial
  semantics    "Visual grid with lightbox (archived)"
  route        "/gallery"
  data_table   :gallery_items
  indexes      [:by_order]
  depends_on   [:mux]
  touches      [:pages, :admin_history]
  edited_by    :gallery_admin
  files        component: "src/lib/sections/GallerySection.svelte",
               admin:     "src/lib/admin/GalleryAdmin.svelte"
end

class Gallery < Section
  section_type :gallery

  archived true

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,    type: :string, required: true
      field :category, type: :string
      field :year,     type: :integer
    end

    group :media do
      field :thumbnail_url,   type: :string
      field :full_url,        type: :string
      field :mux_playback_id, type: :string
    end

    group :content do
      field :description, type: :text
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Dependencies ────────────────────────────────────────────────────────

  depends_on :mux, for: [:video_playback]

  # ── Admin (CRUD + queries) ──────────────────────────────────────────────

  edited_by :gallery_admin, file: "src/lib/admin/GalleryAdmin.svelte" do
    create      "gallery.createItem"
    update      "gallery.updateItem"
    delete      "gallery.deleteItem"
    toggle      "gallery.toggleVisibility"
    reorder     "gallery.reorderItems"
    read        "gallery.getFullGallery"
    public_read "gallery.getVisibleGallery"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,         as: :section_slot
  touches :admin_history, on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:GallerySection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow    :grid_wrap, css_class: ".gallery-grid"
    media_types [:image, :video]
    filter_by   :category, values: [:design, :technology, :art, :film]
  end
end
