# ─── system/design/admin.rb ──────────────────────────────────────────────────
#
# Admin shell, bookmark tabs, global editors, and admin design tokens.
#
# The admin system is a full CMS built into the portfolio. It uses a
# sidebar + panel + drawer layout with tabbed bookmark navigation
# within each page panel. The admin has its own design token set
# (fixed px, not fluid) because it prioritizes density and precision
# over responsive aesthetics.
#
# Structure:
#   AdminShell
#     +-- PageSidebar       (left nav — page list)
#     +-- PageBar           (top tabs — keyboard 1-9, arrows)
#     +-- PagePanel          (main content — section editors)
#     +--   ContentBookmark  (Content tab — dispatches to section editors)
#     +--   LayoutBookmark   (Layout tab — visibility, spacing, position)
#     +--   StyleBookmark    (Style tab — typography, accent, animations)
#     +-- PreviewDrawer     (right preview panel)
#     +-- SettingsDrawer    (UI settings)
#
# Defined in: src/lib/admin/

meta do
  id           :admin
  type         :design
  component    "src/lib/admin/AdminShell.svelte"
  auth         :clerk
  depends_on   [:all_stores]
  touches      [:admin_history]
  semantics    "Admin shell, bookmark tabs, global editors, and admin design tokens"
end

class AdminLayout
  component  "src/lib/admin/AdminShell.svelte"

  # ── Admin Design Primitives ─────────────────────────────────────────────
  # Standardized components for the admin UI. High density, mono fonts,
  # 2px border radius. Every control supports Reset-to-Defaults.

  primitives do
    component :AdminChipGroup, semantics: "Categorized selection dots / chips"
    component :AdminToggle,    semantics: "Binary state switch with micro-interactions"
    component :AdminSlider,    semantics: "Precision numeric range with scrubbable input"
    component :ChangeBadge,    semantics: "Field-level oldValue → newValue indicator"
    component :HistoryPopover, semantics: "Deep audit trail for specific fields"
    component :ResetButton,    semantics: "↺ dashed button; visible only when diffing from DEFAULTS"
  end

  # ── Structure ───────────────────────────────────────────────────────────
  # The admin shell is a 3-pane responsive grid: Sidebar, Builder, Preview.

  structure do
    page_sidebar      file: "src/lib/admin/PageSidebar.svelte",
                      description: "left nav — Home card pinned at top"
    page_panel        file: "src/lib/admin/PagePanel.svelte",
                      description: "main workspace — section editor rollout"
    preview_drawer    file: "src/lib/admin/PreviewDrawer.svelte",
                      description: "right iframe — pro-level orientation toggles"
  end

  # ── Detailed Logic ─────────────────────────────────────────────────────

  logic :orientation_logic do
    description  "Pro-level dimension swapping (390px, 768px, 1440px)"
    behavior     "iframe scale-to-fit with dashed viewport border"
  end

  logic :change_tracking do
    description  "Wire admin_history into all mutations"
    tracking     [:old_value, :new_value, :timestamp]
    ui_trigger   :ChangeBadge
  end

  logic :reset_to_defaults do
    description  "Compare Convex state against siteConfig.DEFAULTS"
    ui_trigger   :ResetButton
  end

  # ── Bookmark Tabs ───────────────────────────────────────────────────────
  # Inside PagePanel. Each tab dispatches to a different concern:
  # content editing, layout tuning, or style configuration.

  bookmark_tabs do
    tab :content_bookmark do
      description  "dispatches to section-specific editors"
      file         "src/lib/admin/bookmarks/ContentBookmark.svelte"
      behavior     "resolves section_type -> loads matching editor component"
    end

    tab :layout_bookmark do
      description  "visibility, spacing before/after, box model, position"
      file         "src/lib/admin/bookmarks/LayoutBookmark.svelte"
      controls     [:spacing_before, :spacing_after, :visible, :box_model, :position]
    end

    tab :style_bookmark do
      description  "typography, accent color, animations, particles"
      file         "src/lib/admin/bookmarks/StyleBookmark.svelte"
      controls     [:accent_color, :animation_bg, :animation_speed, :particles]
    end

    tab :hero_content_editor do
      description  "hero profile + layout + case studies editor"
      file         "src/lib/admin/bookmarks/HeroContentEditor.svelte"
      manages      [:cv_profile, :hero_config, :hero_case_studies]
    end
  end

  # ── Global Editors ─────────────────────────────────────────────────────
  # Cross-section admin tools that manage site-wide configuration.

  global_editors do

    editor :feature_flags_admin do
      description  "feature flag toggle UI"
      file         "src/lib/admin/FeatureFlagsAdmin.svelte"
      mutates      "api.siteConfig.setFeatureFlag"
      manages      :feature_flags
    end

    editor :section_order_admin do
      description  "drag-reorder section list"
      file         "src/lib/admin/SectionOrderAdmin.svelte"
      mutates      "api.siteConfig.upsert"
      manages      :site_config, field: :section_order
    end

    editor :site_config_admin do
      description  "site mode + parallax controls"
      file         "src/lib/admin/SiteConfigAdmin.svelte"
      mutates      "api.siteConfig.upsert"
      manages      :site_config, fields: [:mode, :parallax_speed]
    end

    editor :thumbnail_admin do
      description  "thumbnail display per section"
      file         "src/lib/admin/ThumbnailAdmin.svelte"
      mutates      "api.thumbnails.upsertConfig"
      manages      :thumbnail_configs
    end
  end

  # ── Admin Design Tokens ─────────────────────────────────────────────────
  # The admin uses fixed-px sizing, not the fluid clamp() system. This
  # is intentional: admin UI prioritizes density and predictability
  # over responsive beauty.

  # ── Admin Design Tokens (Glyph Light Spec) ───────────────────────────────
  # Inspired by iA Writer, Things, and Heron Preston.
  # Ruby is the MOAT: Design tokens are architectural constants.

  admin_tokens do
    # Colors (Light Spec)
    canvas           "#FFFFFF"
    surface          "#F7F7F7"
    surface_alt      "#EBEBEB"
    accent           "#39FF14"       # Electric Green
    text_primary     "#1A1A1A"
    text_secondary   "#6B6B6B"
    text_tertiary    "#B0B0B0"
    border           "#E0E0E0"

    # Spacing (4pt Grid)
    xs               "4px"
    sm               "8px"
    md               "12px"
    lg               "16px"
    xl               "24px"
    xxl              "32px"

    # Radius
    radius_sm        "6px"
    radius_md        "10px"
    radius_lg        "14px"
    radius_xl        "20px"

    # Typography
    font_mono        "JetBrains Mono, SF Mono, monospace"
    text_base        "13px"
  end
end
