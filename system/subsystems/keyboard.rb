# ─── system/subsystems/keyboard.rb ───────────────────────────────────────────
#
# Vim-style keyboard navigation and command palette.
#
# The keyboard subsystem provides two interaction layers:
#   1. CommandPalette — a modal overlay opened with "?" that shows
#      available commands and accepts chord sequences (g+h, g+w, etc.)
#   2. Global key bindings — single-key shortcuts available everywhere
#      (t for theme, f for fonts, r for reader mode, j/k for scrolling)
#   3. Admin key bindings — number keys and arrows for page navigation
#
# The command palette is rendered in +layout.svelte so it is available
# on every page. It listens for keydown events on the document and
# manages a chord state machine (first key "g" arms, second key
# dispatches to the target section).

meta do
  id              :keyboard
  type            :subsystem
  component       "src/lib/components/CommandPalette.svelte"
  depends_on      [:site_mode, :pages, :nav]
  semantics       "Vim-style keyboard navigation and command palette"
end

class Keyboard < Subsystem

  # ── Command Palette ─────────────────────────────────────────────────────
  # File: src/lib/components/CommandPalette.svelte
  #
  # The palette is a floating overlay that appears when the user presses
  # "?". It displays a searchable list of available commands and their
  # key bindings. The palette captures keyboard focus and dismisses on
  # Escape or clicking outside.

  has_one :command_palette, file: "src/lib/components/CommandPalette.svelte" do
    trigger  "?"   # opens the palette overlay

    # ── Navigation chords ─────────────────────────────────────────────
    # Press "g" first (arms the chord), then a second key to navigate.
    # The chord times out after ~1 second if no second key is pressed.

    chord "g", "h", action: :goto, target: :home,     route: "/"
    chord "g", "w", action: :goto, target: :works,    route: "/works"
    chord "g", "c", action: :goto, target: :cv,       route: "/cv"
    chord "g", "t", action: :goto, target: :talks,    route: "/talks"
    chord "g", "b", action: :goto, target: :blog,     route: "/blog"
    chord "g", "a", action: :goto, target: :academia, route: "/academia"
    chord "g", "l", action: :goto, target: :likes,    route: "/likes"
    chord "g", "m", action: :goto, target: :minor,    route: "/minor"
    chord "g", "g", action: :goto, target: :gallery,  route: "/gallery"
    chord "g", "p", action: :goto, target: :process,  route: "/process"
    chord "g", "x", action: :goto, target: :labs,     route: "/labs"
    chord "g", "i", action: :goto, target: :gifts,    route: "/gifts"
    chord "g", "o", action: :goto, target: :os,       route: "/os"
    chord "g", "e", action: :goto, target: :terminal, route: "/terminal"
  end

  # ── Global Key Bindings ─────────────────────────────────────────────────
  # Available on every page. These are single-key shortcuts that do not
  # require the command palette to be open. They are registered as
  # document-level keydown listeners.

  global_keys do
    key "t", action: :cycle_theme do
      description  "cycle through themes: minimal -> studio -> terminal -> darkroom -> accessible"
      cycles       [:minimal, :studio, :terminal, :darkroom, :accessible]
    end

    key "f", action: :open_font_switcher do
      description  "open the font switcher dropdown"
      component    "src/lib/components/FontSwitcher.svelte"
    end

    key "r", action: :toggle_reader_mode do
      description  "toggle reader mode on/off"
      toggles      :reader_override, in: :site_mode_store
    end

    key "j", action: :next_section do
      description  "scroll to next section (OnePageView only)"
      context      :one_page_mode
    end

    key "k", action: :prev_section do
      description  "scroll to previous section (OnePageView only)"
      context      :one_page_mode
    end
  end

  # ── Admin Key Bindings ──────────────────────────────────────────────────
  # Available only in /admin routes. Number keys select pages by index;
  # arrow keys navigate between pages sequentially.

  admin_keys do
    key "1", action: :select_page, index: 0
    key "2", action: :select_page, index: 1
    key "3", action: :select_page, index: 2
    key "4", action: :select_page, index: 3
    key "5", action: :select_page, index: 4
    key "6", action: :select_page, index: 5
    key "7", action: :select_page, index: 6
    key "8", action: :select_page, index: 7
    key "9", action: :select_page, index: 8

    key "ArrowLeft",  action: :prev_page
    key "ArrowRight", action: :next_page
    key "ArrowUp",    action: :prev_page
    key "ArrowDown",  action: :next_page
  end

  # ── Event Handling ──────────────────────────────────────────────────────
  # The keyboard system ignores keystrokes when:
  #   - An input, textarea, or contenteditable element has focus
  #   - A modal dialog is open (except the command palette itself)
  #   - The terminal section has keyboard focus (it has its own handler)

  event_handling do
    ignores_when  :input_focused
    ignores_when  :textarea_focused
    ignores_when  :contenteditable_focused
    ignores_when  :modal_open, except: :command_palette
    ignores_when  :terminal_focused

    listener      :keydown, on: :document
    prevents_default_for [:t, :f, :r, :j, :k, "?"]
  end
end
