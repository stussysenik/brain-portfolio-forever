# ─── system/sections/labs.rb ──────────────────────────────────────────────────
#
# WebGPU/WASM experiments — a sandboxed playground for GPU-accelerated demos,
# audio worklets, and fluid simulations. Each experiment declares its required
# browser features (WebGPU, WASM, SharedArrayBuffer, etc.) and a memory budget.
# The feature detection system hides unsupported experiments gracefully, and
# the memory guard kills experiments that exceed their allocation.
#
# Labs is the creative cluster's proving ground: experiments graduate from
# :experimental -> :beta -> :stable, or get :archived when superseded.
# Each experiment runs in a sandboxed iframe via ExperimentLoader.
#
# There are 6 known experiments spanning WebGPU raymarching, GPU particle
# physics, WASM fluid dynamics, audio visualization, fractal rendering,
# and ASCII art. The detail route /labs/[slug] is planned but not yet built.

meta do
  id           :labs
  type         :section
  cluster      :creative
  semantics    "WebGPU/WASM experiments with feature detection and sandboxed iframes"
  route        "/labs"
  data_table   :lab_entries
  indexes      [:by_order]
  touches      [:pages, :section_registry, :admin_history]
  edited_by    :labs_admin
  files        component: "src/lib/sections/LabsSection.svelte",
               admin:     "src/lib/admin/LabsAdmin.svelte",
               loader:    "src/lib/components/ExperimentLoader.svelte"
end

class Labs < Section
  section_type :labs

  # ── Status Enum ─────────────────────────────────────────────────────────
  # Experiments progress through a lifecycle. Status determines both the
  # badge color in the UI and the experiment's position in listings.

  statuses do
    status :stable,       badge_color: "var(--color-success)",  badge_label: "Stable",       sort_weight: 0
    status :beta,         badge_color: "var(--color-warning)",  badge_label: "Beta",         sort_weight: 1
    status :experimental, badge_color: "var(--color-accent)",   badge_label: "Experimental", sort_weight: 2
    status :archived,     badge_color: "var(--color-muted)",    badge_label: "Archived",     sort_weight: 3
  end

  # ── Feature Detection System ────────────────────────────────────────────
  # Before rendering an experiment, the loader checks for required browser
  # capabilities. If any feature is missing, the experiment card is hidden
  # and a "not supported" tooltip explains why.

  feature_detection do
    feature :webgpu do
      check       "'gpu' in navigator"
      fallback    "WebGPU is not supported in this browser"
      browsers    [:chrome_113, :edge_113, :firefox_nightly]
    end

    feature :webgl2 do
      check       "!!document.createElement('canvas').getContext('webgl2')"
      fallback    "WebGL 2 is required for this experiment"
      browsers    [:chrome_56, :firefox_51, :safari_15]
    end

    feature :wasm do
      check       "typeof WebAssembly !== 'undefined'"
      fallback    "WebAssembly is not supported"
      browsers    [:chrome_57, :firefox_52, :safari_11]
    end

    feature :shared_array_buffer do
      check       "typeof SharedArrayBuffer !== 'undefined'"
      fallback    "SharedArrayBuffer requires cross-origin isolation headers"
      requires    :cross_origin_isolation
    end

    feature :audio_worklet do
      check       "'audioWorklet' in AudioContext.prototype"
      fallback    "AudioWorklet is not supported"
      browsers    [:chrome_66, :firefox_76, :safari_14_1]
    end
  end

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title,  type: :string,  required: true
      field :slug,   type: :string,  required: true, unique: true
      field :status, type: :enum,    values: [:stable, :beta, :experimental, :archived]
      field :date,   type: :string                                # ISO date string
    end

    group :content do
      field :description, type: :text
      field :tags,        type: :array, of: :string               # e.g. ["webgpu", "raymarching", "3d"]
    end

    group :runtime do
      field :entry_point,        type: :string                    # URL or path to experiment entry
      field :memory_budget,      type: :integer, unit: :megabytes # max memory before kill
      field :required_features,  type: :array,   of: :enum,
            values: [:webgpu, :webgl2, :wasm, :shared_array_buffer, :audio_worklet]
    end

    group :media do
      field :source_url,     type: :string   # live experiment URL
      field :fallback_image, type: :string   # static screenshot for unsupported browsers
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Known Experiments ───────────────────────────────────────────────────
  # These are the 6 experiments currently in the lab. Each declares its
  # required features, status, and memory budget. This serves as both
  # documentation and a seed data reference.

  experiments do
    experiment :raymarch_wgsl do
      title             "GPU Raymarcher"
      slug              "raymarch-wgsl"
      status            :stable
      description       "Real-time signed distance field raymarching on the GPU"
      tags              ["webgpu", "raymarching", "3d", "sdf"]
      required_features [:webgpu]
      memory_budget     256   # MB
      entry_point       "/labs/raymarch-wgsl"
    end

    experiment :particle_physics do
      title             "Particle Physics"
      slug              "particle-physics"
      status            :stable
      description       "GPU-accelerated particle system with shared-memory physics"
      tags              ["webgpu", "particles", "physics", "shared-memory"]
      required_features [:webgpu, :shared_array_buffer]
      memory_budget     512   # MB — shared memory is expensive
      entry_point       "/labs/particle-physics"
    end

    experiment :wasm_fluid do
      title             "WASM Fluid Sim"
      slug              "wasm-fluid"
      status            :beta
      description       "Navier-Stokes fluid dynamics compiled to WebAssembly"
      tags              ["wasm", "fluid", "simulation", "webgl2"]
      required_features [:wasm, :webgl2]
      memory_budget     384   # MB
      entry_point       "/labs/wasm-fluid"
    end

    experiment :audio_visualizer do
      title             "Audio Visualizer"
      slug              "audio-visualizer"
      status            :stable
      description       "Real-time audio analysis via AudioWorklet with WebGL2 rendering"
      tags              ["audio", "visualizer", "webgl2", "worklet"]
      required_features [:audio_worklet, :webgl2]
      memory_budget     128   # MB
      entry_point       "/labs/audio-visualizer"
    end

    experiment :fractal_zoom do
      title             "Fractal Zoom"
      slug              "fractal-zoom"
      status            :experimental
      description       "Infinite Mandelbrot zoom with GPU compute shaders"
      tags              ["webgpu", "fractal", "mandelbrot", "compute"]
      required_features [:webgpu]
      memory_budget     256   # MB
      entry_point       "/labs/fractal-zoom"
    end

    experiment :ascii_render do
      title             "ASCII Renderer"
      slug              "ascii-render"
      status            :archived
      description       "3D-to-ASCII rendering pipeline using WebGL2 readback"
      tags              ["ascii", "3d", "webgl2", "rendering"]
      required_features [:webgl2]
      memory_budget     128   # MB
      entry_point       "/labs/ascii-render"
    end
  end

  # ── Admin (standard CRUD) ───────────────────────────────────────────────

  edited_by :labs_admin, file: "src/lib/admin/LabsAdmin.svelte" do
    create       "labs.createEntry"
    update       "labs.updateEntry"
    delete       "labs.deleteEntry"
    toggle       "labs.toggleVisibility"
    reorder      "labs.reorderEntries"
    read         "labs.getFullLabs"         # admin: returns all entries
    public_read  "labs.getVisibleLabs"      # public: visible only
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,            as: :section_slot
  touches :section_registry, via: :section_id
  touches :admin_history,    on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with :LabsSection

  has_detail "/labs/[slug]", planned: true do
    loader   :ExperimentLoader, file: "src/lib/components/ExperimentLoader.svelte"
    note     "Detail route is planned but does not exist yet — slug resolution is ready"
  end

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :wrap, css_class: ".labs-grid"

    content_count :entries, min: 0, empty_message: "No experiments yet"

    status_badge do
      renders  :per_card
      values   [:stable, :beta, :experimental, :archived]
      colors   ({ stable: "var(--color-success)", beta: "var(--color-warning)",
                  experimental: "var(--color-accent)", archived: "var(--color-muted)" })

    end

    memory_guard do
      field            :memory_budget
      unit             :megabytes
      kills_if_exceeded true
      note             "Monitors iframe memory via performance.measureUserAgentSpecificMemory()"
    end

    feature_check do
      field               :required_features
      hides_if_unsupported true
      shows_fallback_image true
      tooltip              "Shows which features are missing and in which browsers they work"
    end
  end
end
