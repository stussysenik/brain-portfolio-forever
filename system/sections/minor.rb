# ─── system/sections/minor.rb ─────────────────────────────────────────────────
#
# Small wins and side projects — grouped by category, currently archived.
#
# Minor captures the smaller things: side projects, experiments, one-off
# contributions, and other work that doesn't rise to the level of a full
# portfolio entry. Entries are grouped by category and ordered within each
# group. The section is currently archived but retains its full definition.

meta do
  id           :minor
  type         :section
  cluster      :curatorial
  semantics    "Small wins and side projects (archived)"
  route        "/minor"
  data_table   :minor_entries
  indexes      [:by_category_and_order]
  depends_on   []
  touches      [:pages, :admin_history]
  edited_by    :minor_admin
  files        component: "src/lib/sections/MinorSection.svelte",
               admin:     "src/lib/admin/MinorAdmin.svelte"
end

class Minor < Section
  section_type :minor

  archived true

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :category, type: :string, required: true
      field :text,     type: :string, required: true
      field :year,     type: :integer
    end

    group :content do
      field :note, type: :text
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (CRUD + queries) ──────────────────────────────────────────────

  edited_by :minor_admin, file: "src/lib/admin/MinorAdmin.svelte" do
    create      "minor.createEntry"
    update      "minor.updateEntry"
    delete      "minor.deleteEntry"
    toggle      "minor.toggleVisibility"
    reorder     "minor.reorderEntries"
    read        "minor.getFullMinor"
    public_read "minor.getVisibleMinor"
    query       "minor.getByCategory"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,         as: :section_slot
  touches :admin_history, on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:MinorSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow :grouped_list, grouped_by: :category
  end
end
