# ─── system/stores/admin-history.rb ──────────────────────────────────────────
#
# Change audit trail — every tracked mutation leaves a trace. Records
# which table and field changed, the old and new values, and when. Used
# by the HistoryPopover admin primitive to show field-level change
# history for audited fields (mode, parallax_speed, hero_name_*,
# view_mode, animation_bg, feature flag toggles, etc.).
#
# This is a write-heavy, read-light store. Mutations append audit
# entries; reads are filtered by table+field and limited to recent
# entries for the history popover UI.

meta do
  id                   :admin_history
  type                 :store
  pattern              :platform
  convex_file          "convex/adminHistory.ts"
  schema_table         "adminHistory"
  indexes              [:by_table_field]
  feeds                [:admin]
  subscribed_globally  false
  semantics            "change audit trail — every tracked mutation leaves a trace"
end

store :admin_history do
  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :audit do
      field :table,     type: :string, required: true   # source table name
      field :field,     type: :string, required: true   # changed field name
      field :old_value, type: :any                      # previous value (JSON)
      field :new_value, type: :any                      # new value (JSON)
      field :timestamp, type: :string, required: true   # ISO timestamp
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_table_field, fields: [:table, :field]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getRecent do
    description  "recent audit entries for a table+field pair"
    returns      "AdminHistoryEntry[]"
    param        :table, type: :string
    param        :field, type: :string
    param        :limit, type: :integer, default: 10
    sort_by      :timestamp, direction: :desc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :record do
    description  "append an audit entry (called by other mutations, not directly)"
    param        :table, type: :string
    param        :field, type: :string
    param        :old_value, type: :any
    param        :new_value, type: :any
  end

  # ── Notes ───────────────────────────────────────────────────────────────
  # Not all mutations audit. Only fields listed in audited_fields on their
  # respective stores trigger audit recording. The recording is done
  # server-side in the mutation handler, not client-side.
end
