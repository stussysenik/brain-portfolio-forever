# ─── system/sections/talks.rb ────────────────────────────────────────────────
#
# Conference talks and interviews — a chronological timeline of public
# speaking engagements with video and slide links.
#
# Talks uses a two-column layout with dates on the left and content on the
# right, rendered as a vertical stack. Each entry can be a "talk" or an
# "interview", and carries structured links (label + URL pairs) for
# slides, recordings, and related materials.

meta do
  id           :talks
  type         :section
  cluster      :professional
  semantics    "Conference talks with video and slides"
  route        "/talks"
  data_table   :talks_entries
  indexes      [:by_order]
  depends_on   []
  touches      [:pages, :section_registry, :admin_history]
  edited_by    :talks_admin
  files        component: "src/lib/sections/TalksSection.svelte",
               admin:     "src/lib/admin/TalksAdmin.svelte"
end

class Talks < Section
  section_type :timeline

  # ── Entry types ─────────────────────────────────────────────────────────

  ENTRY_TYPES = [:talk, :interview].freeze

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,      type: :string, required: true
      field :entry_type, type: :enum,   values: ENTRY_TYPES, default: :talk
      field :category,   type: :string
    end

    group :timeline do
      field :year,  type: :integer
      field :month, type: :integer
    end

    group :content do
      field :description, type: :text
      field :links,       type: :array, of: {
        label: :string,
        url:   :string
      }
      field :featured, type: :boolean, default: false
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (standard CRUD) ───────────────────────────────────────────────

  edited_by :talks_admin, file: "src/lib/admin/TalksAdmin.svelte" do
    create      "talks.createEntry"
    update      "talks.updateEntry"
    delete      "talks.deleteEntry"
    toggle      "talks.toggleVisibility"
    reorder     "talks.reorderEntries"
    read        "talks.getFullTalks"
    public_read "talks.getVisibleTalks"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,            as: :section_slot
  touches :section_registry, via: :section_id
  touches :admin_history,    on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:TalksSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :vertical_stack, css_class: ".talks-list"
    content_count :entries, min: 0

    layout :two_column do
      date_left true
    end
  end
end
