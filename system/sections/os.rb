# ─── system/sections/os.rb ───────────────────────────────────────────────────
#
# Desktop OS simulation — a draggable windowed environment with app icons,
# desktop grid layout, and window management. Users interact with a virtual
# desktop: double-clicking icons to open windows, dragging windows freely
# within the viewport, and using minimize/maximize/close controls.
#
# The OS section is a singleton config — one desktop per site, configured
# through OsAdmin. Icons carry optional content or action payloads.
# Windows are freely positioned with z-index stacking.

meta do
  id           :os
  type         :section
  cluster      :creative
  semantics    "Draggable desktop windows with app icons"
  route        "/os"
  data_table   :os_config
  singleton    true
  embeddable   true
  touches      [:pages, :admin_history]
  edited_by    :os_admin
  files        component: "src/lib/sections/OsSection.svelte",
               admin:     "src/lib/admin/OsAdmin.svelte"
end

class OS < Section
  section_type :os

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :icons, type: :array, of: :hash, schema: {
        label:   :string,    # display name under icon
        icon:    :string,    # icon identifier or emoji
        content: :string?,   # optional: content shown when opened
        action:  :string?,   # optional: action to execute on open
        order:   :integer    # grid position
      }

      field :initial_windows, type: :array, of: :hash, schema: {
        title:   :string,    # window title bar text
        content: :string,    # window body content
        x:       :integer,   # initial x position (px)
        y:       :integer    # initial y position (px)
      }

      field :desktop_color, type: :string   # CSS color for desktop background
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (singleton upsert + query) ────────────────────────────────────

  edited_by :os_admin, file: "src/lib/admin/OsAdmin.svelte" do
    update  "os.upsertOsConfig"    # singleton — upsert, not create
    read    "os.getOsConfig"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,          as: :section_slot
  touches :admin_history,  on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with :OsSection
  embeddable   true    # can render inside OnePageView with embedded=true prop

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :free_position, css_class: ".desktop", bounds: :viewport

    content_count :icons, min: 0, renders: :desktop_grid do
      note "Icons snap to a grid layout on the desktop surface"
    end

    content_count :initial_windows, min: 0, renders: :draggable_stack do
      note "Windows are freely positioned; z-index managed by focus order"
    end

    interaction :drag do
      target     ".window"
      constraint :viewport_bounds   # windows cannot be dragged off-screen
    end

    interaction :minimize do
      note "Window collapses to taskbar/dock"
    end

    interaction :maximize do
      note "Window expands to fill viewport"
    end

    interaction :close do
      note "Window removed from stack"
    end

    interaction :double_click_open do
      target  ".desktop-icon"
      action  "Opens a new window with the icon's content or executes its action"
    end
  end
end
