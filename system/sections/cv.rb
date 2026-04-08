# ─── system/sections/cv.rb ───────────────────────────────────────────────────
#
# Career timeline — experience, education, skills, structured by type.
#
# CV is special among sections: its profile data (name, job_title, summary,
# social links) feeds the global navigation via +layout.svelte. The section
# itself renders a grouped list of entries organized by career ontology
# types: work, education, award, publication, project.
#
# Two separate admin editors exist: CvAdmin for entries, ProfileAdmin for
# the profile singleton that powers the site-wide identity bar.

meta do
  id           :cv
  type         :section
  cluster      :professional
  semantics    "Career timeline — experience, education, skills, structured by type"
  route        "/cv"
  data_table   :cv_entries
  indexes      [:by_type, :by_type_order]
  depends_on   [:cv_profile, :cv_languages, :cv_sections]
  touches      [:pages, :section_registry, :admin_history]
  edited_by    [:cv_admin, :profile_admin]
  files        component: "src/lib/sections/CvSection.svelte",
               admin:     "src/lib/admin/CvAdmin.svelte",
               profile_admin: "src/lib/admin/ProfileAdmin.svelte"
end

class Cv < Section
  section_type :cv

  # ── Admin UI Configuration ──────────────────────────────────────────────
  # The CV admin uses high-density AdminChipGroups for entry_type and
  # entry_status filtering, and AdminSliders for skill level tuning.

  admin_ui do
    editor :entry_editor do
      controls do
        type_toggle   component: :AdminChipGroup, options: [:work, :education, :award, :publication, :project]
        status_toggle component: :AdminChipGroup, options: [:active, :archived, :featured]
        reset         component: :ResetButton
      end
    end

    editor :skill_tuner do
      controls do
        level_slider  component: :AdminSlider, range: 1..10, step: 1
        reset         component: :ResetButton
      end
    end
  end

  # ── Entry types (career ontology) ───────────────────────────────────────

  ENTRY_TYPES = [:work, :education, :award, :publication, :project].freeze

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,        type: :string,  required: true
      field :type,         type: :enum,    values: ENTRY_TYPES, required: true
      field :organization, type: :string
      field :location,     type: :string
    end

    group :timeline do
      field :start_date, type: :string   # ISO date or partial (e.g. "2019-03")
      field :end_date,   type: :string   # nil means "present"
    end

    group :content do
      field :description,   type: :text
      field :highlights,    type: :array, of: :string   # bullet points
      field :tools,         type: :array, of: :string   # technologies used
      field :collaborators, type: :array, of: :string
      field :url,           type: :string
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Dependencies ────────────────────────────────────────────────────────
  #
  # cv_profile is a singleton that stores the owner's professional identity.
  # It feeds the global nav (name, social links) via +layout.svelte — this
  # is the only section whose dependency leaks outside its own route.

  depends_on :cv_profile, for: [
    :name, :job_title, :summary, :same_as,
    :knows_about, :taglines, :short_bio,
    :location, :email, :available, :edition
  ]

  depends_on :cv_languages, for: [:language_proficiencies]
  depends_on :cv_sections,  for: [:section_ordering]

  # ── Admin (entries) ─────────────────────────────────────────────────────

  edited_by :cv_admin, file: "src/lib/admin/CvAdmin.svelte" do
    create      "cv.createEntry"
    update      "cv.updateEntry"
    delete      "cv.deleteEntry"
    toggle      "cv.toggleVisibility"
    reorder     "cv.reorderEntries"
    read        "cv.getFullCV"
    public_read "cv.getVisibleCV"
  end

  # ── Admin (profile singleton) ───────────────────────────────────────────

  edited_by :profile_admin, file: "src/lib/admin/ProfileAdmin.svelte" do
    update "cv.updateProfile"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,            as: :section_slot
  touches :section_registry, via: :section_id
  touches :admin_history,    on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:CvSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :grouped_list, grouped_by: :type
    content_count :entries, min: 0
  end

  # ── Notes ───────────────────────────────────────────────────────────────
  #
  # CV is special — cv_profile feeds global nav with profile name and social
  # links via +layout.svelte. The profile singleton is the only data that
  # escapes its section boundary to influence site-wide chrome.
  #
  # CV types define the career ontology: work, education, award, publication,
  # project. Each type gets its own visual treatment and grouping header in
  # the rendered output.
end
