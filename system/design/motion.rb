# ─── system/design/motion.rb ─────────────────────────────────────────────────
#
# Motion system — timing, easing, keyframes, animation presets, controls.
#
# Nothing moves without purpose, and everything can be turned off. The
# motion system is layered: OS-level (prefers-reduced-motion), feature
# flags (pixel-engine), stores (embellishmentsEnabled), per-section
# (displayConfig.animationBg), and per-hero-visual toggles.
#
# Background animations are section-level choices stored in display_config.
# ASCII animations are hero-level toggles. View transitions use the
# View Transitions API. Interaction motion uses CSS transitions.
#
# Defined in: src/app.css (keyframes), various Svelte components
# Controlled by: multiple layers of motion controls

meta do
  id           :motion
  type         :design
  location     "src/app.css"
  depends_on   [:controls, :display_config, :hero_config, :feature_flags, :site_config]
  semantics    "Motion system — timing, easing, keyframes, animation presets, controls"
end

module Motion

  # ── Timing ──────────────────────────────────────────────────────────────
  # Five duration tiers. Each maps to a specific interaction category.
  # prefers-reduced-motion: reduce kills all animation-duration to 0.01ms.

  class Timing
    instant   "50ms"       # micro-feedback: checkbox, toggle, focus ring
    fast      "120ms"      # hover states, focus rings, toast exit
    normal    "220ms"      # panel opens, card transitions, theme switch
    slow      "400ms"      # page transitions, section reveals
    slower    "600ms"      # parallax easing, complex orchestrations
  end

  # ── Easing ──────────────────────────────────────────────────────────────
  # Three curves covering the full range of motion character.

  class Easing
    default   "cubic-bezier(0.25, 0.1, 0.25, 1)"       # smooth general purpose
    out       "cubic-bezier(0.16, 1, 0.3, 1)"           # decelerating — enters/reveals
    bounce    "cubic-bezier(0.34, 1.56, 0.64, 1)"       # playful overshoot
  end

  # ── Keyframes ───────────────────────────────────────────────────────────
  # CSS @keyframes defined in app.css. Used by view transitions,
  # section reveals, and component animations.

  class Keyframes
    keyframe :fade_in,          "opacity: 0 -> 1"
    keyframe :slide_up,         "opacity: 0, translateY(10px) -> 1, translateY(0)"
    keyframe :slide_in,         "opacity: 0, translateX(-10px) -> 1, translateX(0)"
    keyframe :fade_out,         "opacity -> 0"
    keyframe :slide_to_left,    "translateX -> -20px"
    keyframe :slide_from_right, "translateX(20px) -> 0"

    stagger  "animation-delay: calc(var(--stagger, 0) * 50ms)"
  end

  # ── Background Animations ──────────────────────────────────────────────
  # Per-section animation presets. Stored in display_config with
  # section-level toggle, speed, and opacity controls.

  class BackgroundAnimations
    toggle          :animation_bg,      on: :display_config
    speed_control   :animation_speed
    opacity_control :animation_opacity
    immunity        :immune             # if true, viewMode forced to grid, animation locked

    presets do
      preset :none,      description: "static background"
      preset :conway,    description: "Conway's Game of Life cellular automaton"
      preset :kanagawa,  description: "Hokusai wave-inspired generative motion"
      preset :balatro,   description: "card-game inspired ambient particle effects"
    end

    stored_in  :display_config, index: :by_section
    also_in    :section_registry
    also_in    :pages, nested: "sections[].config"
  end

  # ── ASCII Animations ───────────────────────────────────────────────────
  # Hero-level toggles for ASCII art visuals. Both use
  # requestAnimationFrame for smooth rendering.

  class ASCIIAnimations
    ascii_donut do
      toggle     "heroConfig.showAsciiDonut"
      mechanism  :request_animation_frame
      component  "src/lib/components/AsciiDonut.svelte"
    end

    ascii_wave do
      toggle     "heroConfig.showAsciiWave"
      mechanism  :request_animation_frame
      component  "src/lib/components/AsciiWave.svelte"
    end
  end

  # ── View Transitions ───────────────────────────────────────────────────
  # SvelteKit view transitions using the View Transitions API.
  # Parallax, lazy loading, and section reveal all use
  # IntersectionObserver for scroll-driven behavior.

  class ViewTransitions
    mechanism  :view_transitions_api

    old_root   "90ms fade-out + 200ms slide-to-left"
    new_root   "150ms fade-in (60ms delay) + 200ms slide-from-right"

    parallax do
      enabled_in   :one_page_mode
      disabled_in  :reader_mode
      speed        "siteConfig.parallaxSpeed (default 0.5)"
      formula      "translateY((scrollY - sectionOffsetTop) * speed * 0.1)"
      will_change  :transform
    end

    lazy_loading do
      mechanism    :intersection_observer
      root_margin  "100%"     # preload one viewport ahead
      behavior     :once      # once rendered, stays forever
    end

    section_reveal do
      mechanism    :intersection_observer
      threshold    0.4        # 40% visible triggers active state
      updates      [:active_section, :nav_highlight, :url_hash]
    end
  end

  # ── Interaction Motion ─────────────────────────────────────────────────
  # CSS transition durations and easings for interactive elements.

  class InteractionMotion
    hover_states      duration: :fast,    easing: :default
    focus_rings       duration: :instant, easing: :default
    toast_enter       duration: :normal,  easing: :out
    toast_exit        duration: :fast,    easing: :default
    command_palette   duration: :normal,  easing: :out
    theme_switch      duration: :normal,  easing: :default
  end

  # ── Motion Controls ────────────────────────────────────────────────────
  # Layered control system. Higher-priority controls override lower ones.
  # The user always has the final say via OS-level preferences.

  class MotionControls
    control :os_level,      "prefers-reduced-motion: reduce -> kills all animation-duration to 0.01ms",
                            priority: :highest

    control :feature_flag,  "'pixel-engine' -> kills entire PixelCanvas subsystem",
                            priority: :high

    control :store,         "embellishmentsEnabled (controls.ts) -> ASCII art toggle",
                            priority: :medium

    control :per_section,   "displayConfig.animationBg = 'none' -> kills section animation",
                            priority: :section

    control :per_section,   "displayConfig.immune = true -> locks viewMode to grid",
                            priority: :section

    control :hero_config,   "showAsciiDonut / showAsciiWave / showPixelArt -> per-visual toggle",
                            priority: :section

    control :reader_mode,   "isReaderMode -> disables parallax, simplifies layout",
                            priority: :medium

    control :depth_control, "depthController (5min/15min/full) -> progressive disclosure",
                            priority: :medium
  end
end
