# ─── system/index.rb ─────────────────────────────────────────────────────────
# portfolio-forever system index
# Read this first. Drill into specific files for detail.
#
# This is the entry point for the multi-file Ruby DSL.
# Every agent session starts here, then navigates to specific files.
# ─────────────────────────────────────────────────────────────────────────────

system :portfolio_forever do
  live           "stussysenik.com"
  deployment     "grandiose-skunk-977"
  stack          :sveltekit_5, :convex, :vercel_static, :bun

  versions do
    svelte           "5.45.6"
    sveltekit        "2.49.1"
    typescript       "5.9.3"
    vite             "7.2.6"
    convex           "1.34.1"
    clerk_js         "6.3.3"
    posthog_js       "1.364.1"
    sentry_sveltekit "10.46.0"
    mux_player       "3.11.7"
    fengari_web      "0.1.4"
    playwright       "1.57.0"
    vitest           "4.1.2"
    storybook        "10.3.3"
  end

  integrations do
    authenticates_with  :clerk,    guards: "/admin/**"
    tracks_with         :posthog,  records: [:page_views, :sessions, :heatmaps]
    reports_to          :sentry,   traces: 1.0, replays: 0.1
    hosts_video_on      :mux,      used_by: [:works, :academia, :gallery]
    deploys_to          :vercel,   adapter: :static, builds_with: :bun
  end

  modes  :one_page, :multi_page, :reader, :disabled

  # ─── Builder Goals (Founder's Punch List) ──────────────────────────────────

  goals do
    goal "Aesthetic: McMaster-Carr / CW&T 'Surgical Utility' — high density, 0px radius, mono-fonts"
    goal "Core Architecture: 3-pane responsive grid (Sidebar, Builder, Preview)"
    goal "Paginated Feature Flags: Visual, Layout, and System groups"
    goal "Standardized Primitives: AdminChipGroup, AdminToggle, AdminSlider rollout"
    goal "Orientation Logic: Pro-level iframe dimension swapping"
    goal "Change Tracking: Wire adminHistory table into all Convex mutations"
    goal "Reset to Defaults: Integrate ResetButton with Convex DEFAULTS constant"
    goal "Surgical Polish: Replace CvAdmin/AcademicAdmin organic HTML with primitives"
  end

  # ─── Sections ──────────────────────────────────────────────────────────────

  sections do
    # cluster: professional — "What have you built?"
    works         "sections/works.rb",       semantics: "Portfolio projects with live/static/video previews"
    cv            "sections/cv.rb",          semantics: "Career timeline — experience, education, skills"
    talks         "sections/talks.rb",       semantics: "Conference talks with video and slides"
    academia      "sections/academia.rb",    semantics: "Research papers with Mux video demos"
    github        "sections/github.rb",     semantics: "Synced GitHub repos — external code as evidence"

    # cluster: creative — "How do you think?"
    terminal      "sections/terminal.rb",    semantics: "Interactive CLI with 30+ commands and virtual fs"
    os            "sections/os.rb",          semantics: "Draggable desktop windows with app icons"
    labs          "sections/labs.rb",        semantics: "WebGPU/WASM experiments with feature detection"
    hero          "sections/hero.rb",        semantics: "Composite hero from CV profile + case studies"

    # cluster: curatorial — "What do you value?"
    blog          "sections/blog.rb",        semantics: "Markdown posts with slug routing"
    gallery       "sections/gallery.rb",     semantics: "Visual grid with lightbox (archived)"
    likes         "sections/likes.rb",       semantics: "Categorized bookmarks and recommendations"
    minor         "sections/minor.rb",       semantics: "Small wins and side projects (archived)"
    gifts         "sections/gifts.rb",       semantics: "Manifesto, CTA, and contact"
    process       "sections/process.rb",     semantics: "Methodology phases visualization"
  end

  # ─── Data Layer ────────────────────────────────────────────────────────────

  stores do
    # content (CRUDSection pattern)
    works_entries       "stores/works-entries.rb",      pattern: :crud_section
    cv_entries          "stores/cv-entries.rb",          pattern: :crud_section
    cv_profile          "stores/cv-profile.rb",          pattern: :singleton_config, global: true
    cv_languages        "stores/cv-languages.rb",        pattern: :crud_section
    cv_sections         "stores/cv-sections.rb",         pattern: :crud_section
    talks_entries       "stores/talks-entries.rb",       pattern: :crud_section
    academic_entries    "stores/academic-entries.rb",     pattern: :crud_section
    blog_posts          "stores/blog-posts.rb",          pattern: :crud_section
    gallery_items       "stores/gallery-items.rb",       pattern: :crud_section
    likes_categories    "stores/likes-categories.rb",    pattern: :crud_section
    minor_entries       "stores/minor-entries.rb",       pattern: :crud_section
    lab_entries         "stores/lab-entries.rb",          pattern: :crud_section
    hero_case_studies   "stores/hero-case-studies.rb",   pattern: :crud_section
    github_projects     "stores/github-projects.rb",     pattern: :crud_section

    # config (SingletonConfig pattern)
    site_config         "stores/site-config.rb",         pattern: :singleton_config, global: true
    hero_config         "stores/hero-config.rb",         pattern: :singleton_config
    terminal_config     "stores/terminal-config.rb",     pattern: :singleton_config
    process_config      "stores/process-config.rb",      pattern: :singleton_config
    os_config           "stores/os-config.rb",           pattern: :singleton_config
    gifts_config        "stores/gifts-config.rb",        pattern: :singleton_config

    # platform
    pages               "stores/pages.rb",               pattern: :platform
    section_registry    "stores/section-registry.rb",    pattern: :platform
    display_config      "stores/display-config.rb",      pattern: :platform
    thumbnail_config    "stores/thumbnail-config.rb",    pattern: :platform
    themes              "stores/themes.rb",              pattern: :platform
    feature_flags       "stores/feature-flags.rb",       pattern: :platform, global: true
    admin_history       "stores/admin-history.rb",       pattern: :platform
  end

  # ─── Systems ───────────────────────────────────────────────────────────────

  subsystems do
    pixel_engine     "subsystems/pixel-engine.rb",     semantics: "WebGL + Lua particle system behind sections"
    keyboard         "subsystems/keyboard.rb",         semantics: "Vim-style keyboard navigation"
    progressive_repl "subsystems/progressive-repl.rb", semantics: "Text REPL frontend to the Brain — questions unlock procedurally-generated shops", status: :proposed
  end

  # ─── Visual Language ───────────────────────────────────────────────────────

  design do
    color_system       "design/color-system.rb",       semantics: "OKLCH themes, categories, highlights"
    typography         "design/typography.rb",          semantics: "Fluid clamp() with 9 switchable fonts"
    atomic_hierarchy   "design/atomic-hierarchy.rb",    semantics: "Atoms → molecules → organisms → templates"
    motion             "design/motion.rb",              semantics: "Timing, easing, keyframes, controls"
    layout             "design/layout.rb",              semantics: "Responsive grid, page composer, modes"
    admin              "design/admin.rb",               semantics: "Admin shell, editors, tokens"
  end

  # ─── Cross-Cutting Views ───────────────────────────────────────────────────

  graphs do
    dependencies  "graphs/dependencies.rb",  semantics: "Full data flow — reads, writes, critical paths"
    identity      "graphs/identity.rb",      semantics: "4 facets of programmable identity"
    media         "graphs/media.rb",         semantics: "Preview pipeline, focal points, Mux, images"
    controls      "graphs/controls.rb",      semantics: "Depth, theme matrix, physics, embellishments"
    studio        "graphs/studio.rb",        semantics: "Multi-role team productivity surface over the Brain — 4 roles, self-learning corpus, zero infra"
  end
end
