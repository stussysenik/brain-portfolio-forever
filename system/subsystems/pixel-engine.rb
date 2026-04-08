# ─── system/subsystems/pixel-engine.rb ───────────────────────────────────────
#
# WebGL + Lua particle system rendering behind all sections.
#
# The pixel engine is NOT a section — it is a rendering layer that lives
# behind every section at z-index 100 with pointer-events: none. It
# composites a canvas2D sprite layer with a WebGL shader post-processing
# pass to create a living particle system that reacts to scroll, mouse
# movement, and section visibility.
#
# Architecture:
#   1. Engine (engine.ts) runs at 30fps, managing up to 50 entities
#   2. Lua runtime (lua-runtime.ts) executes per-entity behavior scripts
#   3. Shader pipeline (shader-pipeline.ts) applies 5 WebGL post-effects
#   4. PixelCanvas.svelte orchestrates the two-pass rendering pipeline
#
# The engine depends on three external capabilities:
#   - fengari-web (0.1.4) for Lua scripting in the browser
#   - Canvas 2D API for sprite rendering (hidden pass)
#   - WebGL for shader post-processing (visible pass)
#
# Performance is hardware-aware: devices with low memory, coarse pointer,
# save-data preference, or small viewports get a reduced entity count
# and minimal shader effects. The entire subsystem is gated behind the
# "pixel-engine" feature flag and respects prefers-reduced-motion.

meta do
  id              :pixel_engine
  type            :subsystem
  location        "src/lib/pixel-engine/"
  component       "src/lib/components/PixelCanvas.svelte"
  feature_flag    "pixel-engine"
  depends_on      [:fengari_web, :canvas_2d, :webgl, :feature_flags, :controls]
  semantics       "WebGL + Lua particle system rendering behind all sections"
end

class PixelEngine < Subsystem

  # ── Engine Core ─────────────────────────────────────────────────────────
  # File: src/lib/pixel-engine/engine.ts
  #
  # The engine runs a fixed-timestep loop at 30fps. Each frame it:
  #   1. Reads scroll/mouse/viewport context
  #   2. Culls entities not in visible sections
  #   3. Calls each entity's Lua update function (if present)
  #   4. Applies velocity integration: e.x += e.vx * dt
  #   5. Handles viewport wrapping (bounce at edges)
  #   6. Renders sprites to hidden canvas2D
  #   7. Passes canvas texture through WebGL shader pipeline

  has_one :engine, file: "src/lib/pixel-engine/engine.ts" do
    fps            30
    max_entities   50
    physics        :velocity_integration   # e.x += e.vx * dt

    entity_shape do
      field :id,          type: :string
      field :type,        type: :string     # "electron", "wanderer", "card"
      field :x,           type: :number
      field :y,           type: :number
      field :vx,          type: :number     # velocity x
      field :vy,          type: :number     # velocity y
      field :width,       type: :number
      field :height,      type: :number
      field :frame,       type: :number     # current sprite frame
      field :frame_count, type: :number     # total frames in sprite sheet
      field :frame_timer, type: :number     # time accumulator for animation
      field :frame_interval, type: :number  # ms between frame advances
      field :color,       type: :string     # CSS color
      field :visible,     type: :boolean
      field :lua_update,  type: :function, optional: true   # per-entity Lua behavior
    end

    context_shape do
      field :scroll_y,         type: :number
      field :scroll_velocity,  type: :number
      field :mouse_x,          type: :number
      field :mouse_y,          type: :number
      field :viewport_w,       type: :number
      field :viewport_h,       type: :number
      field :visible_sections, type: :set     # Set<string> of visible section IDs
    end

    culling   :section_visibility    # only render if visibleSections.has(e.section)
    wrapping  :viewport_bounce       # entities bounce at viewport edges
  end

  # ── Lua Runtime ─────────────────────────────────────────────────────────
  # File: src/lib/pixel-engine/lua-runtime.ts
  #
  # Each entity type has a Lua script that defines its per-frame behavior.
  # The runtime exposes three variables to each script:
  #   dt   — delta time in seconds
  #   self — the entity (x, y, vx, vy, etc.)
  #   ctx  — the global context (scrollY, mouseX, viewportW, etc.)
  #
  # Scripts return {x, y, vx, vy} to update entity position/velocity.
  # The Lua VM is provided by fengari-web (Lua 5.3 compiled to JS).

  has_one :lua_runtime, file: "src/lib/pixel-engine/lua-runtime.ts" do
    vm          :fengari_web    # Lua 5.3 in browser via fengari-web 0.1.4
    api_exposed [:dt, :self, :ctx]
    returns     ({ x: :number, y: :number, vx: :number, vy: :number })
  end

  # ── Shader Pipeline ────────────────────────────────────────────────────
  # File: src/lib/pixel-engine/shader-pipeline.ts
  #
  # ALL shaders are INLINE in the fragment shader source code. The shaders/
  # directory exists but is empty — effects are composed as uniforms within
  # a single fragment shader pass. The pipeline reads from the canvas2D
  # texture and writes to a WebGL framebuffer that covers the viewport.
  #
  # Five effects, each controlled by a float uniform:

  has_one :shader_pipeline, file: "src/lib/pixel-engine/shader-pipeline.ts" do

    effect :crt_barrel do
      uniform   "u_crt"
      type      :float
      range     0.0..1.0
      default   0.6
      effect    "quadratic barrel distortion — CRT monitor curvature"
    end

    effect :chromatic_aberration do
      uniform   "u_chromatic"
      type      :float
      range     0.0..5.0
      default   1.5
      effect    "RGB channel split — red/blue offset from center"
    end

    effect :scanlines do
      uniform   nil    # automatic when CRT is enabled
      trigger   :crt_enabled
      effect    "sinusoidal brightness modulation — horizontal scan lines"
    end

    effect :holographic_shimmer do
      uniform   "u_holographic"
      type      :float
      range     0.0..1.0
      default   0.8
      trigger   :mouse_proximity
      effect    "rainbow hue shift with distance falloff from cursor"
    end

    effect :bloom do
      uniform   "u_bloom"
      type      :float
      range     0.0..1.0
      default   0.4
      effect    "5x5 box blur with brightness weighting — soft glow"
    end

    defaults ({
      crt:          0.6,
      chromatic:    1.5,
      bloom:        0.4,
      holographic:  0.8
    })
  end

  # ── Lua Scripts ─────────────────────────────────────────────────────────
  # Location: src/lib/pixel-engine/scripts/
  #
  # Three entity behavior scripts define the visual character of the
  # particle system. Each script runs per-frame for each entity of
  # its type, receiving dt/self/ctx and returning position updates.

  has_many :lua_scripts, location: "src/lib/pixel-engine/scripts/" do

    script :electron, file: "electron.lua" do
      physics        :parametric_orbit
      behavior       "orbital sine drift"
      description    "Electrons orbit in elliptical paths with viewport-relative radii"

      forces do
        force :mouse_repulsion do
          radius    120   # px — repel within this distance
          strength  :inverse_square
        end
      end

      orbit do
        shape   :elliptical
        radii   :viewport_relative   # scales with viewport width/height
        motion  :sine_parametric     # x = cx + rx * sin(t), y = cy + ry * cos(t)
      end
    end

    script :wanderer, file: "wanderer.lua" do
      physics        :random_walk
      behavior       "random walk with sprite frames"
      description    "Wanderers meander with random velocity changes, pushed by scroll"

      forces do
        force :scroll_push do
          source    :scroll_velocity
          axis      :y
        end
        force :damping do
          factor    0.98   # 2% velocity decay per frame
        end
      end

      velocity_clamp  60   # px/s — maximum speed

      sprite do
        frame_count    4
        frame_interval 200   # ms between frame advances
      end
    end

    script :card, file: "card.lua" do
      physics        :sine_drift
      behavior       "slow drift float"
      description    "Cards float gently with sine-wave position modulation"

      forces do
        force :gravity do
          effect    "vy += 5 per frame"
          axis      :y
        end
        force :light_damping do
          factor    0.99
        end
      end

      motion :sine_wave do
        amplitude   :position_based
        frequency   :slow
      end
    end
  end

  # ── Night-Vision Override ───────────────────────────────────────────────
  # When the theme matrix is set to "night-vision" (controls store),
  # shader parameters are overridden to create a surveillance-camera
  # aesthetic. Holographic shimmer is killed to preserve the green wash.

  night_vision_override do
    condition   "controls.isNightVision === true"
    forces ({
      crt:          1.0,    # maximum barrel distortion
      chromatic:    2.0,    # aggressive color fringing
      bloom:        0.3,    # subtle glow
      holographic:  0.0     # disabled — conflicts with green wash
    })
  end

  # ── Performance Profiles ────────────────────────────────────────────────
  # The engine detects hardware capability and selects a performance
  # profile. Detection uses navigator.deviceMemory, hardwareConcurrency,
  # pointer type, viewport width, and the save-data HTTP header.

  performance_profiles do

    profile :reduced do
      condition do
        any [
          "navigator.deviceMemory <= 4",
          "navigator.hardwareConcurrency <= 4",
          "matchMedia('(pointer: coarse)').matches",
          "window.innerWidth < 768",
          "navigator.connection?.saveData === true"
        ]
      end

      entities do
        electrons  3
        wanderers  2
        cards      1
      end

      shaders    :minimal   # reduced effect intensity or disabled
    end

    profile :full do
      condition  :default   # when no reduced-mode triggers match

      entities do
        electrons  6
        wanderers  4
        cards      3
      end

      shaders    :all       # all 5 shader effects at configured strength
    end
  end

  # ── Rendering Pipeline ──────────────────────────────────────────────────

  rendering :two_pass do
    pass 1, "Canvas 2D sprites rendered to HIDDEN canvas (offscreen)"
    pass 2, "WebGL shader pipeline reads canvas texture, outputs to VISIBLE overlay"
  end

  # ── UI Behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    z_index          100
    pointer_events   :none    # clicks pass through to sections below

    accessibility do
      disabled_if    "prefers-reduced-motion: reduce"
      aria_hidden    true
    end

    hardware do
      reduced_mode_if  :low_memory
      reduced_mode_if  :coarse_pointer
      reduced_mode_if  :save_data
      reduced_mode_if  :narrow_viewport, threshold: 768
    end
  end

  # ── Feature Flag Gate ───────────────────────────────────────────────────
  # The entire subsystem is wrapped in an {#if isFeatureEnabled('pixel-engine')}
  # block in the root layout. When disabled, no canvas elements mount,
  # no Lua VM initializes, and no WebGL context is created.

  gated_by "pixel-engine" do
    when_disabled  "no canvas, no Lua VM, no WebGL context — zero overhead"
    when_enabled   "full two-pass rendering pipeline with hardware-aware profiles"
  end
end
