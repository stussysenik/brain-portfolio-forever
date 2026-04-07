# ─── system/sections/terminal.rb ─────────────────────────────────────────────
#
# Interactive CLI — a fully functional terminal emulator with 30+ commands,
# a virtual filesystem, GitHub integration, and Convex-backed config that
# hot-swaps at runtime. The terminal is the creative cluster's flagship
# interaction surface: keyboard-driven, embeddable, and endlessly extensible.
#
# The command registry is tiered by purpose: navigation (cd, ls, pwd, cat),
# system info (neofetch, whoami, fortune), project showcase (projects, skills,
# packages), visual effects (matrix, pipes), and meta-commands (help, clear,
# exit, vim). Commands can produce four output types: plain text, embedded
# iframes, canvas animations, and images.

meta do
  id           :terminal
  type         :section
  cluster      :creative
  semantics    "Interactive CLI with 30+ commands and virtual filesystem"
  route        "/terminal"
  data_table   :terminal_config
  singleton    true
  embeddable   true
  touches      [:pages, :admin_history]
  edited_by    :terminal_admin
  files        component: "src/lib/sections/TerminalSection.svelte",
               admin:     "src/lib/admin/TerminalAdmin.svelte"
end

class Terminal < Section
  section_type :terminal

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :fortunes,       type: :array,  of: :string, min: 1   # random_on_load
      field :ascii_logo,     type: :text                           # displayed on boot / neofetch
      field :neofetch_fields, type: :hash                          # key-value pairs for neofetch output
      field :whoami_output,  type: :text                           # custom whoami response
    end

    group :data do
      field :project_urls,   type: :array, of: :string             # fed to `projects` command
      field :skills,         type: :array, of: :string             # fed to `skills` command
      field :packages,       type: :array, of: :string             # fed to `packages` command
    end

    group :display do
      field :visible,        type: :boolean, default: true
    end
  end

  # ── Associations ────────────────────────────────────────────────────────

  has_one  :virtual_filesystem, file: "src/lib/terminal/filesystem.ts" do
    note "In-memory tree of directories and files; supports cd, ls, pwd, cat"
  end

  has_many :commands, file: "src/lib/terminal/commands.ts", count: "30+" do
    note "Each command is a function (args, ctx) => CommandOutput"
  end

  has_many :github_commands, file: "src/lib/terminal/github.ts" do
    note "Commands that fetch live data from GitHub API"
  end

  # ── Command Tiers ───────────────────────────────────────────────────────
  # Commands are organized into tiers by purpose. Each tier groups related
  # commands that share a common interaction pattern.

  command_tiers do
    tier :navigation, purpose: "Filesystem traversal" do
      command :cd,   description: "Change directory"
      command :ls,   description: "List directory contents"
      command :pwd,  description: "Print working directory"
      command :cat,  description: "Display file contents"
    end

    tier :system, purpose: "System information and personality" do
      command :neofetch, description: "Display system info with ASCII art"
      command :whoami,   description: "Print current user identity"
      command :fortune,  description: "Random fortune from Convex config"
      command :uname,    description: "Print system name and version"
    end

    tier :projects, purpose: "Portfolio data showcase" do
      command :projects, description: "List portfolio projects"
      command :skills,   description: "Display skill inventory"
      command :packages,  description: "Show installed packages"
    end

    tier :effects, purpose: "Visual effects and demos" do
      command :matrix,   description: "Matrix digital rain animation"
      command :pipes,    description: "Animated pipe screensaver"
    end

    tier :meta, purpose: "Terminal control" do
      command :help,     description: "Show available commands"
      command :clear,    description: "Clear terminal output"
      command :exit,     description: "Close terminal session"
      command :vim,      description: "Open vim (easter egg)"
    end
  end

  # ── Output Types ────────────────────────────────────────────────────────

  output_types do
    format :text,      description: "Plain text lines"
    format :iframe,    description: "Embedded webpage in output area"
    format :animation, description: "Canvas-based animation (matrix, pipes)"
    format :image,     description: "Inline image rendering"
  end

  # ── Admin (singleton upsert + query) ────────────────────────────────────

  edited_by :terminal_admin, file: "src/lib/admin/TerminalAdmin.svelte" do
    update  "terminal.upsertTerminalConfig"    # singleton — upsert, not create
    read    "terminal.getTerminalConfig"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,          as: :section_slot
  touches :admin_history,  on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with :TerminalSection
  embeddable   true    # can render inside OnePageView with embedded=true prop

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :scroll, css_class: ".terminal-output", max_height: "70vh"

    content_count :fortunes, min: 1, renders: :random_on_load

    empty_state   "Falls back to hardcoded defaults in commands.ts"

    interaction :keyboard do
      input     ".terminal-input"
      history   :arrow_keys          # up/down cycles through command history
      tab       :autocomplete        # tab-completes commands and paths
    end
  end

  # ── Notes ───────────────────────────────────────────────────────────────

  note "Terminal hot-swaps its command registry when Convex data arrives — no page reload needed"
end
