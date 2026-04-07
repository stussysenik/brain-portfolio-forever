# ─── system/design/layout.rb ─────────────────────────────────────────────────
#
# Responsive grid, page composer, and site modes.
#
# The layout system has three layers:
#   1. ResponsiveGrid — CSS custom properties that adapt from mobile to 6K
#   2. PageComposer — Convex-driven section composition within pages
#   3. SiteModes — four rendering modes that change the entire site behavior
#
# The grid uses CSS custom properties (--grid-columns, --grid-gap) that
# change at 7 breakpoints. The page composer reads from the pages table
# and renders sections in order with per-section spacing and theme
# overrides. Site modes control whether sections stack (one-page),
# route individually (multi-page), simplify (reader), or shut down
# (disabled).
#
# Defined in: src/app.css (grid), convex/pages.ts (composer),
#             src/lib/stores/siteMode.ts (modes)

meta do
  id           :layout
  type         :design
  depends_on   [:site_config, :pages, :controls]
  semantics    "Responsive grid, page composer, and site modes"
end

module Layout

  # ── Responsive Grid ─────────────────────────────────────────────────────
  # 7 breakpoints from mobile (320px) to 6K (3840px+). Column count,
  # gap, and container padding scale up. At 4K+ the container gets a
  # max-width cap to prevent content from spreading too wide.

  class ResponsiveGrid
    property  "--grid-columns"
    gap       "--grid-gap"

    breakpoints do
      breakpoint :mobile,  max: 479,  columns: 4,  gap: :md,
                           container_padding: :md

      breakpoint :small,   max: 767,  columns: 6,  gap: :md,
                           container_padding: :xl

      breakpoint :tablet,  max: 1023, columns: 8,  gap: :md,
                           container_padding: :_2xl,
                           section_gap: :_3xl

      breakpoint :desktop, max: 1439, columns: 12, gap: :xl,
                           container_padding: :_3xl

      breakpoint :large,   max: 2559, columns: 12, gap: :xl,
                           container_padding: :_4xl,
                           section_gap: :_4xl

      breakpoint :_4k,     max: 3839, columns: 16, gap: :xl,
                           container_padding: :_5xl,
                           container_max: "2200px"

      breakpoint :_6k,     above: 3840, columns: 16,
                           container_max: "3000px",
                           font_size_display: "9rem",
                           font_size_hero: "12rem"
    end

    container do
      max_width  "1600px"    # default, overridden at 4K+
      margin     "0 auto"
      padding    "var(--container-padding)"
    end
  end

  # ── Page Composer ───────────────────────────────────────────────────────
  # Assembles sections into pages — the core composition system.
  # Each page is a document in the Convex pages table. Sections within
  # a page carry their own config, spacing, and theme overrides.

  class PageComposer
    stored_in  :pages, file: "convex/pages.ts"

    per_section do
      field :section_type,    description: "key into sectionTypeRegistry -> resolves to Svelte component"
      field :order,           description: "integer — controls render sequence"
      field :config,          description: "object — section-specific settings (viewMode, particles, etc.)"
      field :data_table,      description: "string — which Convex table to query for content"
      field :spacing_before,  description: "px — margin-top"
      field :spacing_after,   description: "px — margin-bottom"
      field :theme_overrides, description: "object — per-section CSS overrides (padding, accent_color)"
    end

    per_page do
      field :page_id,         description: "unique key: home, works, cv, talks, academia, blog, etc."
      field :route,           description: "URL path"
      field :label,           description: "display name"
      field :nav_label,       description: "navigation label"
      field :nav_order,       description: "integer — position in nav bar"
      field :nav_visible,     description: "boolean — show in nav"
      field :visible,         description: "boolean — page accessible"
      field :archived,        description: "boolean — hidden but not deleted"
      field :theme_overrides, description: "page-level accent color"
      field :meta,            description: "SEO: title, description, ogImage"
    end

    # ── Known Pages ──
    # 14 pages with their nav_order, nav_visible, and archived status.

    known_pages do
      #                      nav_order  nav_visible  archived
      page :home,            [0,        false,       false]
      page :process,         [1,        true,        false]
      page :academia,        [2,        true,        false]     # label: "Re:mix"
      page :cv,              [3,        true,        false]
      page :likes,           [4,        true,        false]
      page :terminal,        [5,        true,        false]
      page :talks,           [6,        true,        false]
      page :gifts,           [7,        true,        false]
      page :blog,            [8,        true,        false]
      page :works,           [9,        true,        false]
      page :labs,            [10,       true,        false]
      page :gallery,         [11,       true,        true]      # archived
      page :minor,           [12,       true,        true]      # archived
      page :os,              [13,       false,       false]
    end

    # ── Rendering Pipeline ──
    # 8 steps from Convex subscription to parallax transform.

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

  # ── Site Modes ──────────────────────────────────────────────────────────
  # Four modes that fundamentally change how the site renders and
  # navigates. Stored in site_config.mode.

  class SiteModes
    stored_in  :site_config, field: :mode

    mode :one_page do
      renders      "OnePageView — all sections stacked vertically"
      navigation   "sticky section nav + IntersectionObserver spy"
      url_pattern  "/#sectionId"
      parallax     true
      keyboard     "j/k to scroll sections"
    end

    mode :multi_page do
      renders      "individual routes — /works, /cv, /talks, etc."
      navigation   "top nav bar from pages.getNavItems()"
      url_pattern  "/sectionRoute"
      parallax     false
    end

    mode :reader do
      renders      "compact text-focused layout"
      navigation   "simplified"
      disables     [:parallax, :pixel_engine, :ascii_visuals]
      toggled_by   "r key or readerOverride store"
    end

    mode :disabled do
      renders      "maintenance page"
    end
  end
end
