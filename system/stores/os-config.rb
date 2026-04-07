# ─── system/stores/os-config.rb ──────────────────────────────────────────────
#
# Windows 95 simulator config — the nostalgic playground identity. Stores
# desktop icons (with labels, icons, content, actions, and order) and
# initial windows (with title, content, x, y positions) that populate the
# virtual desktop environment.
#
# The OS section renders a draggable, resizable windowing system on top
# of a retro desktop with customizable background color.

meta do
  id                   :os_config
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/os.ts"
  schema_table         "osConfig"
  indexes              []
  feeds                [:os]
  subscribed_globally  false
  semantics            "Windows 95 simulator config — nostalgic playground identity"
end

store :os_config do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :icons, type: :array, of: :hash, schema: {
        label:   :string,
        icon:    :string,
        content: :string,   # optional HTML or text content
        action:  :string,   # optional action identifier
        order:   :integer
      }

      field :initial_windows, type: :array, of: :hash, schema: {
        title:   :string,
        content: :string,
        x:       :integer,
        y:       :integer
      }

      field :desktop_color, type: :string   # CSS color for desktop background
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getOsConfig do
    description  "returns the OS config document (first() or null)"
    returns      "OsConfig | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsertOsConfig do
    description  "create-or-update the OS config singleton"
  end
end
