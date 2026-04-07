# ─── system/sections/academia.rb ─────────────────────────────────────────────
#
# Research papers with Mux video demos — the intellectual network.
#
# Academia encodes authorship, venues, and reimplementations. Each entry
# can carry multiple media types: a thumbnail image, a hosted paper PDF,
# a code repository link, a live demo URL, and a Mux-hosted video demo.
# The section renders as a grid, and its label in navigation is "Re:mix"
# rather than the literal "Academia".

meta do
  id           :academia
  type         :section
  cluster      :professional
  semantics    "Research papers with Mux video demos"
  route        "/academia"
  label        "Re:mix"
  data_table   :academic_entries
  indexes      [:by_order]
  depends_on   [:mux, :thumbnail_config]
  touches      [:pages, :section_registry, :admin_history]
  edited_by    :academia_admin
  files        component: "src/lib/sections/AcademiaSection.svelte",
               admin:     "src/lib/admin/AcademiaAdmin.svelte"
end

class Academia < Section
  section_type :academia

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,   type: :string, required: true
      field :authors, type: :array,  of: :string   # ordered author list
      field :venue,   type: :string                 # conference or journal
      field :year,    type: :integer
    end

    group :content do
      field :description, type: :text
    end

    group :media do
      field :thumbnail_url,   type: :string   # preview image
      field :paper_url,       type: :string   # hosted PDF
      field :code_url,        type: :string   # GitHub / source repo
      field :demo_url,        type: :string   # live demo link
      field :mux_playback_id, type: :string   # Mux-hosted video demo
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Dependencies ────────────────────────────────────────────────────────

  depends_on :mux,              for: [:video_demos]
  depends_on :thumbnail_config, for: [:display_mode]

  # ── Admin (standard CRUD) ───────────────────────────────────────────────

  edited_by :academia_admin, file: "src/lib/admin/AcademiaAdmin.svelte" do
    create      "academia.createEntry"
    update      "academia.updateEntry"
    delete      "academia.deleteEntry"
    toggle      "academia.toggleVisibility"
    reorder     "academia.reorderEntries"
    read        "academia.getFullAcademia"
    public_read "academia.getVisibleAcademia"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,            as: :section_slot
  touches :section_registry, via: :section_id
  touches :admin_history,    on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:AcademiaSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :grid_wrap, css_class: ".academia-grid"
    content_count :entries, min: 0

    media_types [:image, :video, :paper_link, :code_link, :demo_link]
  end

  # ── Notes ───────────────────────────────────────────────────────────────
  #
  # Academia encodes the intellectual network — authors, venues,
  # reimplementations. Each entry is a node in a web of citations and
  # collaborations. The multi-media support (paper + code + demo + video)
  # ensures every research output can be presented with full context.
end
