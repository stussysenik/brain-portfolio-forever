# ─── system/sections/process.rb ───────────────────────────────────────────────
#
# Methodology phases visualization — a singleton SVG cycle diagram.
#
# Process is a single-document section that stores an ordered list of
# methodology phases. Each phase has a label, optional description, and
# an order index. The public page renders them as a circular SVG diagram
# with directional arrows connecting each phase in a cycle.

meta do
  id           :process
  type         :section
  cluster      :curatorial
  semantics    "Methodology phases visualization"
  route        "/process"
  data_table   :process_config
  depends_on   []
  touches      [:pages, :admin_history]
  edited_by    :process_admin
  files        component: "src/lib/sections/ProcessSection.svelte",
               admin:     "src/lib/admin/ProcessAdmin.svelte"
end

class ProcessSection < Section
  section_type :process

  singleton true

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :phases, type: :array, of: :hash, schema: {
        label:       :string,    # required
        description: :string,    # optional
        order:       :integer
      }
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (singleton upsert) ────────────────────────────────────────────

  edited_by :process_admin, file: "src/lib/admin/ProcessAdmin.svelte" do
    upsert "process.upsertProcessConfig"
    read   "process.getProcessConfig"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,         as: :section_slot
  touches :admin_history, on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:ProcessSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :cycle_view, css_class: ".process-phases"
    content_count :phases, min: 1, renderer: :svg_cycle_diagram

    visualization :svg do
      arrows   true
      circular true
    end
  end
end
