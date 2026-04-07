# ─── system/design/atomic-hierarchy.rb ────────────────────────────────────────
#
# Atomic design hierarchy — atoms, molecules, organisms, templates, pages.
#
# Every UI element in the system maps to one of five levels. The hierarchy
# follows Brad Frost's atomic design methodology: atoms are indivisible
# tokens, molecules combine atoms into functional units, organisms compose
# molecules into distinct sections of UI, templates define page-level
# layouts, and pages are concrete route-bound instances.
#
# The admin system has its own parallel hierarchy within each level:
# primitives (molecules), controls (molecules), and previews (organisms).
# These are listed alongside their public counterparts because they share
# the same compositional rules.

meta do
  id           :atomic_hierarchy
  type         :design
  methodology  :brad_frost_atomic_design
  levels       [:atoms, :molecules, :organisms, :templates, :pages]
  semantics    "Atomic design hierarchy — atoms, molecules, organisms, templates, pages"
end

module AtomicHierarchy

  # ── Atoms ───────────────────────────────────────────────────────────────
  # Indivisible design tokens and primitives. These never render on their
  # own — they are consumed by molecules and above.

  atoms do
    tokens       "CSS custom properties: --space-*, --font-size-*, --color-*"
    typography   "h1-h6, p, span, code — fluid clamp() sizing"
    colors       "OKLCH color atoms — bg, text, accent, semantic, category"
    borders      "1px / 1.5px, oklch colors, radius 4/8/12px"
    shadows      "sm/md/lg — hsl(220) based depth layers"
    icons        "Emoji-based section type icons in registry"
    badges       "Category chips: design, technology, art, film"
    highlights   "9-color entry palette: yellow, green, electric, orange, ocean, gold, pink, cloud, red"
  end

  # ── Molecules ───────────────────────────────────────────────────────────
  # Functional units that combine atoms into interactive or display
  # components. Includes public molecules, admin primitives, and admin
  # control cells.

  molecules do

    # ── Public Molecules ──
    molecule :generic_list,    description: "title + items[] with add/edit",
                               file: "src/lib/components/blocks/GenericListBlock.svelte"
    molecule :live_content,    description: "contenteditable wrapper with events",
                               file: "src/lib/components/blocks/LiveContent.svelte"
    molecule :metadata_block,  description: "label + value pair",
                               file: "src/lib/components/blocks/MetadataBlock.svelte"
    molecule :outcome_block,   description: "outcome/result display",
                               file: "src/lib/components/blocks/OutcomeBlock.svelte"
    molecule :toast,           description: "message + type + auto-dismiss (3000ms)",
                               file: "src/lib/components/Toast.svelte"
    molecule :theme_switcher,  description: "pill toggle across 5 themes",
                               file: "src/lib/components/ThemeSwitcher.svelte"
    molecule :font_switcher,   description: "dropdown across 9 fonts",
                               file: "src/lib/components/FontSwitcher.svelte"
    molecule :mux_video,       description: "Mux player wrapper",
                               file: "src/lib/components/MuxVideo.svelte"
    molecule :video_preview,   description: "Video preview with play state",
                               file: "src/lib/components/VideoPreview.svelte"

    # ── Admin Primitives (9) ──
    molecule :admin_toggle,       description: "switch toggle (sm/md, green/blue)",
                                  file: "src/lib/admin/primitives/AdminToggle.svelte"
    molecule :admin_slider,       description: "numeric range input with label + reset",
                                  file: "src/lib/admin/primitives/AdminSlider.svelte"
    molecule :admin_chip_group,   description: "multi/exclusive chip selector (mode, color, layout)",
                                  file: "src/lib/admin/primitives/AdminChipGroup.svelte"
    molecule :admin_modal,        description: "modal dialog with backdrop dismiss",
                                  file: "src/lib/admin/primitives/AdminModal.svelte"
    molecule :bottom_sheet,       description: "mobile-style bottom drawer with drag handle",
                                  file: "src/lib/admin/primitives/BottomSheet.svelte"
    molecule :box_model_diagram,  description: "interactive margin/padding CSS box inspector",
                                  file: "src/lib/admin/primitives/BoxModelDiagram.svelte"
    molecule :change_badge,       description: "status badge showing default/modified state",
                                  file: "src/lib/admin/primitives/ChangeBadge.svelte"
    molecule :history_popover,    description: "floating history browser for field changes",
                                  file: "src/lib/admin/primitives/HistoryPopover.svelte"
    molecule :reset_button,       description: "minimal reset icon button",
                                  file: "src/lib/admin/primitives/ResetButton.svelte"

    # ── Admin Controls (13 composed cells) ──
    molecule :animations_cell,    description: "section animation type + speed/opacity sliders",
                                  file: "src/lib/admin/controls/AnimationsCell.svelte"
    molecule :appearance_cell,    description: "theme + font + palette picker",
                                  file: "src/lib/admin/controls/AppearanceCell.svelte"
    molecule :color_strip,        description: "color distribution visualizer with filter popover",
                                  file: "src/lib/admin/controls/ColorStrip.svelte"
    molecule :config_cell,        description: "site mode + parallax speed controls",
                                  file: "src/lib/admin/controls/ConfigCell.svelte"
    molecule :crop_preview_cell,  description: "single aspect-ratio crop preview with focal point",
                                  file: "src/lib/admin/controls/CropPreviewCell.svelte"
    molecule :crop_truth_table,   description: "multi-ratio crop grid with focal point editor",
                                  file: "src/lib/admin/controls/CropTruthTable.svelte"
    molecule :display_cell,       description: "section viewMode cycler (grid/list toggle)",
                                  file: "src/lib/admin/controls/DisplayCell.svelte"
    molecule :flags_cell,         description: "paginated feature flag toggle with categories",
                                  file: "src/lib/admin/controls/FlagsCell.svelte"
    molecule :focal_point_editor, description: "interactive focal point picker with crosshair",
                                  file: "src/lib/admin/controls/FocalPointEditor.svelte"
    molecule :order_cell,         description: "section reorder up/down with visual list",
                                  file: "src/lib/admin/controls/OrderCell.svelte"
    molecule :particles_cell,     description: "particle animation preset multi-chip selector",
                                  file: "src/lib/admin/controls/ParticlesCell.svelte"
    molecule :position_picker,    description: "9-point grid + slider for object-position",
                                  file: "src/lib/admin/controls/PositionPicker.svelte"
    molecule :streams_cell,       description: "data distribution bar chart (read-only)",
                                  file: "src/lib/admin/controls/StreamsCell.svelte"
  end

  # ── Organisms ───────────────────────────────────────────────────────────
  # Self-contained, composable UI regions. Each organism is meaningful
  # on its own — a command palette, a pixel canvas, an elevator button.

  organisms do

    # ── Public Organisms ──
    organism :command_palette,    description: "vim-keyed nav overlay (g h, g w, ...)",
                                  file: "src/lib/components/CommandPalette.svelte"
    organism :pixel_canvas,       description: "engine + shader full-viewport overlay",
                                  file: "src/lib/components/PixelCanvas.svelte"
    organism :ascii_donut,        description: "spinning 3D torus in ASCII (canvas)",
                                  file: "src/lib/components/AsciiDonut.svelte"
    organism :ascii_wave,         description: "animated sine wave in ASCII",
                                  file: "src/lib/components/AsciiWave.svelte"
    organism :elevator,           description: "back-to-top with music + ding easter egg",
                                  file: "src/lib/components/Elevator.svelte"
    organism :embellishments,     description: "fixed overlay layer, pointer-events:none",
                                  file: "src/lib/components/Embellishments.svelte"
    organism :experiment_loader,  description: "dynamic loader for lab experiments",
                                  file: "src/lib/components/ExperimentLoader.svelte"
    organism :section_component,  description: "any of the 14 section renderers",
                                  file: "src/lib/sections/*.svelte"

    # ── Admin Previews (9 section preview renderers) ──
    organism :blog_preview,          description: "recent posts grid for admin",
                                     file: "src/lib/admin/previews/BlogPreview.svelte"
    organism :desktop_preview,       description: "static OS desktop icon mockup",
                                     file: "src/lib/admin/previews/DesktopPreview.svelte"
    organism :gallery_preview,       description: "3x3 tile grid with gradient overlays",
                                     file: "src/lib/admin/previews/GalleryPreview.svelte"
    organism :generic_list_preview,  description: "auto-detect section type, render rows",
                                     file: "src/lib/admin/previews/GenericListPreview.svelte"
    organism :github_preview,        description: "project list with language dots + toggles",
                                     file: "src/lib/admin/previews/GitHubPreview.svelte"
    organism :process_preview,       description: "static 3-step circle flow mockup",
                                     file: "src/lib/admin/previews/ProcessPreview.svelte"
    organism :terminal_preview,      description: "static terminal lines with blinking cursor",
                                     file: "src/lib/admin/previews/TerminalPreview.svelte"
    organism :timeline_preview,      description: "CV/talks grid or row list by type",
                                     file: "src/lib/admin/previews/TimelinePreview.svelte"
    organism :works_preview,         description: "entry rows with color swatch + visibility",
                                     file: "src/lib/admin/previews/WorksPreview.svelte"
  end

  # ── Templates ───────────────────────────────────────────────────────────
  # Page-level layout structures. Templates define the spatial arrangement
  # of organisms without binding to specific data.

  templates do
    template :one_page_view,    description: "all sections stacked with parallax + lazy load",
                                file: "src/lib/components/OnePageView.svelte"
    template :section_builder,  description: "admin page editor with drag-reorder",
                                file: "src/lib/admin/SectionBuilder.svelte"
    template :bento_grid,       description: "admin dashboard grid layout",
                                file: "src/lib/admin/BentoGrid.svelte"
    template :page_panel,       description: "admin page meta editor",
                                file: "src/lib/admin/PagePanel.svelte"
    template :admin_shell,      description: "top-level admin container",
                                file: "src/lib/admin/AdminShell.svelte"
    template :content_hub,      description: "tabbed content management",
                                file: "src/lib/admin/ContentHub.svelte"
  end

  # ── Pages ───────────────────────────────────────────────────────────────
  # Concrete route-bound instances. Each page renders a template
  # filled with organisms and data from Convex stores.

  pages do
    page :home,             description: "OnePageView with all sections",
                            route: "/"
    page :section_pages,    description: "individual section routes",
                            route: "/<section>"
    page :admin_dashboard,  description: "ContentHub with page list",
                            route: "/admin"
    page :admin_editor,     description: "PagePanel + section editors",
                            route: "/admin/[pageId]"
    page :lab_detail,       description: "ExperimentLoader sandbox",
                            route: "/labs/[slug]"
    page :blog_post,        description: "markdown rendered single post",
                            route: "/blog/[slug]"
    page :scratchpad,       description: "sandbox/notes page",
                            route: "/scratchpad"
  end
end
