# ─── system/sections/works.rb ────────────────────────────────────────────────
#
# Portfolio projects — the primary showcase grid with live/static/video
# previews, focal point editing, and per-entry style overrides.
#
# This section is the centerpiece of the portfolio. It supports four view
# modes (grid, case-study, minimal-list, pixel-universe) and three preview
# modes (live, static, video). Each entry carries its own focal point
# coordinates so the admin can art-direct how thumbnails crop at every
# viewport size.

meta do
  id           :works
  type         :section
  cluster      :professional
  semantics    "Portfolio projects with live/static/video previews and focal point system"
  route        "/works"
  data_table   :works_entries
  indexes      [:by_order]
  depends_on   [:display_config, :thumbnail_config, :mux]
  touches      [:pages, :section_registry, :admin_history]
  edited_by    :works_admin
  files        component: "src/lib/sections/WorksSection.svelte",
               admin:     "src/lib/admin/WorksAdmin.svelte"
end

class Works < Section
  section_type :works_grid

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,       type: :string,  required: true
      field :url,         type: :string
      field :category,    type: :string
      field :description, type: :text
    end

    group :media do
      field :preview,         type: :string   # static image URL
      field :preview_mode,    type: :enum,   values: [:live, :static, :video]
      field :video_preview,   type: :string   # video file URL
      field :mux_playback_id, type: :string   # Mux-hosted video
    end

    group :focal do
      field :focal_x,         type: :float,  default: 0.5
      field :focal_y,         type: :float,  default: 0.5
      field :zoom,            type: :float,  default: 1.0
      field :viewport,        type: :string
      field :cam,             type: :string
      field :object_position, type: :string  # CSS object-position shorthand
    end

    group :metadata do
      field :tools,    type: :array, of: :string   # e.g. ["Figma", "Svelte", "Zig"]
      field :year,     type: :integer
      field :month,    type: :integer
      field :featured, type: :boolean, default: false
    end

    group :display do
      field :order,           type: :integer, default: 0
      field :visible,         type: :boolean, default: true
      field :style_overrides, type: :hash,   schema: {
        accent_color:   :string,
        badge_style:    :string,
        impact_metrics: :hash
      }
    end
  end

  # ── Dependencies ────────────────────────────────────────────────────────

  depends_on :display_config,   for: [:view_mode, :animation_bg]
  depends_on :thumbnail_config, for: [:display_mode, :columns, :aspect_ratio]
  depends_on :mux,              for: [:video_previews]

  # ── Admin (CRUD + queries) ──────────────────────────────────────────────

  edited_by :works_admin, file: "src/lib/admin/WorksAdmin.svelte" do
    create           "works.createEntry"
    update           "works.updateEntry"
    delete           "works.deleteEntry"
    toggle           "works.toggleVisibility"
    reorder          "works.reorderEntries"
    read             "works.getFullWorks"        # admin: returns all entries
    public_read      "works.getVisibleWorks"     # public: visible only
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,            as: :section_slot
  touches :section_registry, via: :section_id
  touches :admin_history,    on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:WorksSection, :WorksCaseStudy, :WorksMinimalList]

  view_modes do
    mode :grid,            component: :WorksSection
    mode :case_study,      component: :WorksCaseStudy
    mode :minimal_list,    component: :WorksMinimalList
    mode :pixel_universe   # handled by PixelEngine, no dedicated component
  end

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :grid_wrap, css_class: ".works-grid"
    content_count :entries, min: 0, empty_message: "No works entries"

    preview_modes [:live, :static, :video]

    focal_point do
      coordinates :focal_x, :focal_y
      editor      "src/lib/admin/FocalPointEditor.svelte"
    end

    style_overrides :per_entry do
      option :accent_color,   type: :color
      option :badge_style,    type: :enum, values: [:default, :outlined, :filled]
      option :impact_metrics, type: :hash
    end
  end
end
