# ─── system/sections/hero.rb ─────────────────────────────────────────────────
#
# Composite hero — the landing viewport that stitches together data from
# CV profile, works entries, hero config, and case studies into a single
# above-the-fold experience. Unlike every other section, Hero owns no
# data table. It is a pure composite: a view layer that reads from four
# different Convex tables and renders them as one cohesive unit.
#
# The hero supports four layouts (default, diptych, editorial, stacked),
# optional ASCII visuals (donut, wave), fluid typography with clamp(),
# cycling taglines, and an inline case study carousel. Typography
# changes are audit-tracked in admin_history.

meta do
  id           :hero
  type         :section
  cluster      nil                   # hero is the root — belongs to no cluster
  semantics    "Composite hero from CV profile + case studies + ASCII visuals"
  route        "/"
  data_table   nil                   # no own table — composites from others
  depends_on   [:cv_profile, :works_entries, :hero_config, :hero_case_studies]
  touches      [:pages]
  edited_by    :hero_case_study_admin
  files        component: "src/lib/sections/HeroSection.svelte",
               admin:     "src/lib/admin/HeroCaseStudyAdmin.svelte"
end

class Hero < Section
  section_type :hero

  # ── Data Sources (composited, not owned) ────────────────────────────────
  # Hero reads from four separate tables. It never writes to them directly
  # — it only renders their data. This makes Hero a pure projection.

  depends_on :cv_profile, for: [:name, :taglines, :short_bio, :location, :same_as] do
    note "Primary identity data — name, bio, social links"
  end

  depends_on :works_entries, for: [:featured_works_preview] do
    note "Pulls featured works for the hero visual area"
  end

  depends_on :hero_config, for: [
    :layout,
    :accent_color,
    :show_ascii_donut,
    :show_ascii_wave,
    :show_pixel_art,
    :hero_name_size,
    :hero_name_weight,
    :hero_name_letter_spacing,
    :hero_name_line_height,
    :hero_name_text_wrap
  ] do
    note "Layout selection, ASCII toggles, and fluid typography parameters"
  end

  depends_on :hero_case_studies, for: [
    :title,
    :role,
    :time_to_ship,
    :framework,
    :problem,
    :constraint,
    :result
  ] do
    note "Inline case study cards rendered in the hero visual area"
  end

  # ── Layouts ─────────────────────────────────────────────────────────────
  # The hero supports four distinct layout modes, each changing how the
  # composite data is arranged within the viewport.

  layouts do
    layout :default,    description: "Standard centered hero with name and tagline"
    layout :diptych,    description: "Split layout — text left, visual right"
    layout :editorial,  description: "Magazine-style with case study cards"
    layout :stacked,    description: "Vertically stacked sections, full-width"
  end

  # ── ASCII Visuals ───────────────────────────────────────────────────────
  # Optional animated ASCII art rendered in the hero area. Each visual
  # has an independent toggle in hero_config.

  has_many :ascii_visuals do
    visual :ascii_donut do
      component  "src/lib/components/AsciiDonut.svelte"
      toggle     :show_ascii_donut    # boolean in hero_config
      note       "Rotating 3D donut rendered in ASCII characters"
    end

    visual :ascii_wave do
      component  "src/lib/components/AsciiWave.svelte"
      toggle     :show_ascii_wave     # boolean in hero_config
      note       "Animated sine wave rendered in ASCII characters"
    end
  end

  # ── Admin (case studies CRUD) ───────────────────────────────────────────
  # Hero config itself is edited through a separate admin (HeroConfigAdmin).
  # This edited_by block covers the case studies sub-collection.

  edited_by :hero_case_study_admin, file: "src/lib/admin/HeroCaseStudyAdmin.svelte" do
    create       "heroCaseStudies.createEntry"
    update       "heroCaseStudies.updateEntry"
    delete       "heroCaseStudies.deleteEntry"
    toggle       "heroCaseStudies.toggleVisibility"
    read         "heroCaseStudies.getFull"         # admin: returns all case studies
    public_read  "heroCaseStudies.getVisible"      # public: visible only
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages, as: :section_slot

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with :HeroSection

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :none, note: "Hero fills exactly one viewport height"

    content_count :case_studies, min: 0 do
      rendered_in :hero_visual_area
      note        "Case studies appear as cards within the hero composition"
    end

    content_count :taglines, min: 1, renders: :cycling_or_static do
      note "Single tagline displays statically; multiple taglines cycle with animation"
    end

    typography :fluid do
      name_size "clamp(5rem, 3.5rem + 5.5vw, 12rem)"
      controls  :hero_name_size, :hero_name_weight,
                :hero_name_letter_spacing, :hero_name_line_height,
                :hero_name_text_wrap
      note      "All typography controls are exposed in hero_config and audit-tracked"
    end
  end

  # ── Notes ───────────────────────────────────────────────────────────────

  note "Hero is the only section that composites data from multiple tables"
  note "Hero config typography changes are audit-tracked in admin_history"
end
