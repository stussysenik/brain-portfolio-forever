# ─── system/stores/process-config.rb ─────────────────────────────────────────
#
# Methodology phases — how you work, rendered as an SVG cycle diagram.
# The phases array contains ordered objects with label, description, and
# order fields that compose into a circular process visualization with
# arrows between steps.

meta do
  id                   :process_config
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/process.ts"
  schema_table         "processConfig"
  indexes              []
  feeds                [:process]
  subscribed_globally  false
  semantics            "methodology phases — how you work, shown as SVG cycle"
end

store :process_config do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :phases, type: :array, of: :hash, schema: {
        label:       :string,
        description: :string,
        order:       :integer
      }
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getProcessConfig do
    description  "returns the process config document (first() or null)"
    returns      "ProcessConfig | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsertProcessConfig do
    description  "create-or-update the process config singleton"
  end
end
