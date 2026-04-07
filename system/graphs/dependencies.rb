# ─── system/graphs/dependencies.rb ───────────────────────────────────────────
#
# Full data dependency graph — reads, writes, critical paths.
#
# This file maps every data relationship in the system: which sections
# read from which stores, which stores feed which sections, what the
# controls store affects, and where writes go. If you touch a store,
# this graph tells you what else might break.
#
# The dependency graph has three categories:
#   1. Section reads — what data each section subscribes to
#   2. Cross-cutting reads — layout, controls, admin
#   3. Critical paths — stores where changes ripple widely
#
# Used by: verification scripts, impact analysis, refactoring planning

meta do
  id           :dependencies
  type         :graph
  semantics    "Full data dependency graph — reads, writes, critical paths"
end

module DependencyGraph

  # ── Section Reads ───────────────────────────────────────────────────────
  # Each section subscribes to one or more Convex stores. This is the
  # primary data flow: Convex store -> Svelte component via useQuery().

  section_reads do
    hero        reads: [:cv_profile, :works_entries, :hero_config, :hero_case_studies]
    works       reads: [:works_entries, :display_config, :thumbnail_config]
    cv          reads: [:cv_entries, :cv_profile, :cv_languages, :cv_sections]
    talks       reads: [:talks_entries]
    academia    reads: [:academic_entries, :thumbnail_config]
    blog        reads: [:blog_posts]
    gallery     reads: [:gallery_items]
    likes       reads: [:likes_categories]
    minor       reads: [:minor_entries]
    gifts       reads: [:gifts_config]
    process     reads: [:process_config]
    terminal    reads: [:terminal_config]
    os          reads: [:os_config]
    labs        reads: [:lab_entries]
    pixel_engine reads: [:feature_flags, :controls]
  end

  # ── Controls Store ─────────────────────────────────────────────────────
  # The controls store is a client-side Svelte store that drives three
  # axes of self-expression. Changes here affect rendering, layout,
  # scroll behavior, and the pixel engine.

  controls do
    source   :controls_store, file: "src/lib/stores/controls.ts"

    affects do
      component :one_page_view,    via: [:depth_controller, :physics_engine]
      component :works_section,    via: [:depth_controller]
      component :cv_section,       via: [:depth_controller]
      component :pixel_canvas,     via: [:theme_matrix]
      component :layout,           via: [:theme_matrix]
      component :app_css,          via: [:theme_matrix]
    end
  end

  # ── Global Reads ────────────────────────────────────────────────────────
  # These stores are subscribed to in +layout.svelte and available to
  # every page in the application.

  global_reads do
    layout reads: [:site_config, :pages, :feature_flags, :cv_profile, :controls]
  end

  # ── Admin ───────────────────────────────────────────────────────────────
  # The admin reads from and writes to every store. Every tracked
  # mutation leaves an audit trail in admin_history.

  admin do
    writes_to   :all_stores
    reads       :all_stores
    audits_to   :admin_history
  end

  # ── Critical Paths ─────────────────────────────────────────────────────
  # Stores where changes have wide blast radius. If you modify these,
  # verify everything downstream.

  critical_paths do

    path :cv_profile do
      description  "feeds hero, nav, terminal neofetch — changing name/taglines ripples everywhere"
      feeds        [:hero, :nav, :terminal_neofetch]
      impact       :global
    end

    path :site_config do
      description  "mode change reorganizes entire layout — one-page vs multi-page vs reader"
      controls     [:mode, :section_order, :parallax_speed]
      impact       :global
    end

    path :pages do
      description  "section composition — adding/removing sections changes what renders"
      controls     [:sections, :nav_order, :visible, :archived]
      impact       :global
    end

    path :feature_flags do
      description  "pixel-engine flag controls entire PixelCanvas subsystem"
      key_flags    ["pixel-engine"]
      impact       :subsystem
    end

    path :themes do
      description  "color system — all 5 themes must be kept consistent"
      count        5
      impact       :visual
    end

    path :controls do
      description  "depth/theme/physics changes affect section visibility, visual layer, scroll behavior"
      axes         [:depth_controller, :theme_matrix, :physics_engine]
      impact       :rendering
    end
  end
end
