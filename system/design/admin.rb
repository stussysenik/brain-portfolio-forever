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

  # ── Structure ───────────────────────────────────────────────────────────
  # The admin shell is a fixed-position layout with a sidebar, top bar,
  # main panel, and two drawers (preview + settings).

  structure do
    page_sidebar      file: "src/lib/admin/PageSidebar.svelte",
                      description: "left nav — page list"
    page_bar          file: "src/lib/admin/PageBar.svelte",
                      description: "top tabs — keyboard 1-9, arrows"
    page_panel        file: "src/lib/admin/PagePanel.svelte",
                      description: "main content — section editors"
    preview_drawer    file: "src/lib/admin/PreviewDrawer.svelte",
                      description: "right preview panel"
    settings_drawer   file: "src/lib/admin/SettingsDrawer.svelte",
                      description: "UI settings"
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

  admin_tokens do
    # Colors
    blue             "#2563EB"       # primary admin accent
    green            "#44D62C"       # success / enabled states

    # Layout dimensions
    sidebar_width    "220px"
    topbar_height    "44px"

    # Touch targets
    touch_min        "44px"          # WCAG minimum touch target
    touch_compact    "28px"          # compact mode (desktop only)

    # Transitions
    transition       "120ms ease"    # fast admin transitions
    transition_slow  "240ms ease"    # drawer open/close

    # Typography
    text_base        "13px"          # admin uses fixed px, not fluid
  end
end
