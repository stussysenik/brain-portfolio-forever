# ─── system/stores/terminal-config.rb ────────────────────────────────────────
#
# Terminal emulator content — the hacker identity layer. Stores the data
# that powers the terminal section's command outputs: fortune messages,
# ASCII logo, neofetch fields, whoami output, project URLs, skills, and
# packages.
#
# The terminal hot-swaps its command registry when Convex data arrives,
# falling back to hardcoded defaults in commands.ts if the config is null.
# This means the terminal always works even without database content.

meta do
  id                   :terminal_config
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/terminal.ts"
  schema_table         "terminalConfig"
  indexes              []
  feeds                [:terminal]
  subscribed_globally  false
  semantics            "terminal emulator content — the hacker identity layer"
end

store :terminal_config do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :fortunes,       type: :array, of: :string   # random fortune messages
      field :ascii_logo,     type: :text                  # multi-line ASCII art
      field :neofetch_fields, type: :hash                 # key-value pairs for neofetch
      field :whoami_output,  type: :text                  # whoami command response
    end

    group :data do
      field :project_urls, type: :array, of: :string   # URLs for `projects` command
      field :skills,       type: :array, of: :string   # skills for `skills` command
      field :packages,     type: :array, of: :string   # packages for `packages` command
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getTerminalConfig do
    description  "returns the terminal config document (first() or null)"
    returns      "TerminalConfig | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :upsertTerminalConfig do
    description  "create-or-update the terminal config singleton"
  end

  # ── Notes ───────────────────────────────────────────────────────────────
  # The terminal reads cv_profile for neofetch data and github_projects
  # for the `repos` command, but those are runtime dependencies in the
  # section — not stored here. This config stores only the editable
  # terminal-specific content.
end
