# ─── system/stores/pages.rb ──────────────────────────────────────────────────
#
# The page composer — sections plug into pages, pages compose the site.
# This is the most mutation-heavy store in the system. Each page document
# contains a sections array where each element defines a section type,
# its config, data table, render order, spacing, and theme overrides.
#
# The rendering pipeline: Convex subscription -> sort sections by order
# -> resolveComponentKey -> componentMap lookup -> IntersectionObserver
# lazy-load -> apply inline styles -> apply parallax -> section mounts.
#
# 14 known pages exist, each with a stable pageId. The pages store also
# handles nav ordering, archival state, and per-page SEO metadata.

meta do
  id                   :pages
  type                 :store
  pattern              :platform
  convex_file          "convex/pages.ts"
  schema_table         "pages"
  indexes              [:by_page_id, :by_nav_order, :by_route]
  feeds                [:layout, :nav, :all_sections]
  subscribed_globally  true
  semantics            "the page composer — sections plug into pages, pages compose the site"
end

store :pages do
  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :page_id, type: :string, required: true, unique: true
      field :label,   type: :string
      field :route,   type: :string
    end

    group :nav do
      field :nav_label,   type: :string
      field :nav_order,   type: :integer
      field :nav_visible, type: :boolean, default: true
    end

    group :sections do
      field :sections, type: :array, of: :hash, schema: {
        section_type:    :string,   # key into sectionTypeRegistry
        config:          :hash,     # section-specific settings (viewMode, particles, etc.)
        data_table:      :string,   # which Convex table to query
        order:           :integer,  # render sequence
        theme_overrides: :hash,     # per-section CSS overrides
        spacing_before:  :integer,  # margin-top in px
        spacing_after:   :integer   # margin-bottom in px
      }
    end

    group :display do
      field :visible,  type: :boolean, default: true
      field :archived, type: :boolean, default: false
    end

    group :style do
      field :theme_overrides, type: :hash   # page-level accent color
    end

    group :seo do
      field :meta, type: :hash, schema: {
        title:       :string,
        description: :string,
        og_image:    :string
      }
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_page_id,   fields: [:page_id]
  index :by_nav_order, fields: [:nav_order]
  index :by_route,     fields: [:route]

  # ── Known pages ─────────────────────────────────────────────────────────

  known_pages ({
    # page_id       nav_order  nav_visible  archived
    home:            [0,        false,       false],
    process:         [1,        true,        false],
    academia:        [2,        true,        false],     # label: "Re:mix"
    cv:              [3,        true,        false],
    likes:           [4,        true,        false],
    terminal:        [5,        true,        false],
    talks:           [6,        true,        false],
    gifts:           [7,        true,        false],
    blog:            [8,        true,        false],
    works:           [9,        true,        false],
    labs:            [10,       true,        false],
    gallery:         [11,       true,        true],      # archived
    minor:           [12,       true,        true],      # archived
    os:              [13,       false,       false]
  })

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getByPageId do
    description  "page document by pageId — main page loader"
    returns      "Page | null"
    param        :page_id, type: :string
  end

  query :getNavItems do
    description  "nav-visible pages sorted by nav_order — navigation bar"
    returns      "NavItem[]"
    filters      nav_visible: true, archived: false
    sort_by      :nav_order, direction: :asc
  end

  query :getAll do
    description  "all pages — admin page list"
    returns      "Page[]"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsert,                     description: "create-or-update a page"
  mutation :update_sections,            description: "replace entire sections array"
  mutation :reorder_sections,           description: "reorder sections within a page"
  mutation :update_section_config,      description: "patch a single section's config"
  mutation :update_section_spacing,     description: "update spacing before/after"
  mutation :update_section_theme_overrides, description: "update per-section theme"
  mutation :set_archived,               description: "archive or unarchive a page"
  mutation :delete_page,                description: "remove a page entirely"
  mutation :ensure_seeded,              description: "seed default pages if none exist"
  mutation :apply_nav_order,            description: "batch-update nav ordering"

  # ── Rendering pipeline ─────────────────────────────────────────────────

  rendering_pipeline do
    step 1, "Convex subscription: api.pages.getByPageId({ pageId })"
    step 2, "Sort sections by order, filter visible !== false"
    step 3, "resolveComponentKey(sectionType) -> component lookup"
    step 4, "componentMap[key] -> Svelte component class"
    step 5, "IntersectionObserver: lazy-load when approaching viewport"
    step 6, "Apply inline styles: spacing, padding, accent color"
    step 7, "Apply parallax transform if one-page mode"
    step 8, "Section mounts -> subscribes to its own Convex table"
  end
end
