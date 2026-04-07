# ─── system/stores/works-entries.rb ──────────────────────────────────────────
#
# Portfolio projects — the core creative output. Each entry represents a
# shipped project with rich preview capabilities (live iframe, static image
# with focal point, or Mux video). Entries carry per-project style overrides
# so the admin can art-direct accent colors and badge treatments without
# touching code.
#
# This is the most field-heavy store in the system. The focal point
# subsystem (focal_x, focal_y, zoom, viewport, cam, object_position)
# exists so thumbnails crop intelligently across every aspect ratio.

meta do
  id                   :works_entries
  type                 :store
  pattern              :crud_section
  convex_file          "convex/works.ts"
  schema_table         "worksEntries"
  indexes              [:by_order]
  feeds                [:works, :hero]
  subscribed_globally  false
  semantics            "each entry is a shipped project — the core of the portfolio's professional identity"
end

store :works_entries do
  includes :CRUDSection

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
      field :preview_mode,    type: :enum, values: [:live, :static, :video]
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
      field :tools,    type: :array, of: :string
      field :year,     type: :integer
      field :month,    type: :integer
      field :featured, type: :boolean, default: false
    end

    group :display do
      field :order,           type: :integer, default: 0
      field :visible,         type: :boolean, default: true
      field :style_overrides, type: :hash, schema: {
        accent_color:   :string,
        badge_style:    :string,
        impact_metrics: :hash
      }
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleWorks do
    description  "visible entries sorted by order — public API"
    returns      "WorksEntry[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullWorks do
    description  "ALL entries including hidden — admin API"
    returns      "WorksEntry[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createEntry do
    description  "insert new project with next available order"
    audits       true
  end

  mutation :updateEntry do
    description  "patch entry by ID (uses stripUndefined helper)"
    audits       true
  end

  mutation :deleteEntry do
    description  "remove entry by ID"
    audits       true
  end

  mutation :toggleVisibility do
    description  "flip visible boolean"
    audits       true
  end

  mutation :reorderEntries do
    description  "batch-update order fields [{id, order}]"
    audits       true
  end
end
