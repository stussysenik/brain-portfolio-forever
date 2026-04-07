# ─── system/graphs/controls.rb ───────────────────────────────────────────────
#
# Client-side stores — controls, site mode, toast, convex client.
#
# Four client-side Svelte stores drive the runtime behavior of the
# portfolio. The controls store is the most complex: it exposes three
# "axes of self-expression" (depth, theme matrix, physics) plus an
# embellishments toggle. Each axis produces derived booleans that
# components consume for conditional rendering.
#
# The site mode store mirrors the Convex site_config into a client-side
# writable with helpers for reader mode and one-page redirects. The toast
# store is a custom store with auto-dismiss. The convex client is a
# singleton factory.
#
# Defined in: src/lib/stores/

meta do
  id           :controls
  type         :graph
  location     "src/lib/stores/"
  depends_on   [:site_config, :feature_flags]
  semantics    "Client-side stores — controls, site mode, toast, convex client"
end

module Stores

  # ── Controls Store ─────────────────────────────────────────────────────
  # File: src/lib/stores/controls.ts
  #
  # Three axes of self-expression + embellishments toggle. Each writable
  # produces derived booleans consumed by components.

  store :controls, file: "src/lib/stores/controls.ts" do

    # ── Depth Controller ──
    # Progressive disclosure — how much of the portfolio to show.
    writable :depth_controller do
      type         '"5-min" | "15-min" | "full"'
      default      '"full"'
      consumed_by  [:OnePageView, :WorksSection, :CvSection]
      utility      "src/lib/utils/depth-filter.ts"

      derived do
        is_screen_pass   "depth === '5-min'"
        is_deep_dive     "depth === '15-min'"
        is_full_archive  "depth === 'full'"
      end
    end

    # ── Theme Matrix ──
    # Visual override layer — dramatic mood shifts.
    writable :theme_matrix do
      type         '"minimalist" | "brutalist" | "night-vision"'
      default      '"minimalist"'
      consumed_by  ["+layout.svelte", :PixelCanvas, "src/app.css"]
      attribute    "data-matrix"
      persisted    :local_storage, key: "matrix"

      derived do
        is_night_vision  "matrix === 'night-vision'"
        is_brutalist     "matrix === 'brutalist'"
      end
    end

    # ── Physics Engine ──
    # Scroll behavior in one-page mode.
    writable :physics_engine do
      type         '"frictionless" | "spring" | "string"'
      default      '"spring"'
      consumed_by  [:OnePageView]
      utility      "src/lib/utils/scroll-physics.ts"

      derived do
        is_fluid_string  "physics === 'string'"
        is_frictionless  "physics === 'frictionless'"
      end
    end

    # ── Embellishments ──
    # Toggle for ASCII art overlay.
    writable :embellishments_enabled do
      type         "boolean"
      default      "false"
      consumed_by  [:Embellishments]
    end
  end

  # ── Site Mode Store ────────────────────────────────────────────────────
  # File: src/lib/stores/siteMode.ts
  #
  # Mirrors Convex site_config into client-side writables. Provides
  # helpers for reader mode detection and one-page redirect logic.

  store :site_mode, file: "src/lib/stores/siteMode.ts" do
    writable :site_mode,        type: '"one-page" | "multi-page" | "reader" | "disabled"'
    writable :reader_override,  type: "boolean"
    derived  :is_reader_mode,   from: "override ?? (mode === 'reader')"

    writable :site_config,      type: '{ sectionOrder?: string[], parallaxSpeed?: number }'
    writable :feature_flags,    type: "Map<string, boolean>"

    helpers do
      helper :is_feature_enabled,    "(key: string) => boolean"
      helper :redirect_if_one_page,  "(sectionId: string) => void"
    end
  end

  # ── Toast Store ────────────────────────────────────────────────────────
  # File: src/lib/stores/toast.ts
  #
  # Custom Svelte store for ephemeral notifications. Messages auto-dismiss
  # after 3 seconds unless manually dismissed.

  store :toast, file: "src/lib/stores/toast.ts" do
    custom :toast do
      method :add,     "add a toast with type and message"
      method :success, "green success toast"
      method :error,   "red error toast"
      method :info,    "blue info toast"
      method :dismiss, "remove a toast by ID"
    end

    auto_dismiss  "3000ms"
  end

  # ── Convex Client ──────────────────────────────────────────────────────
  # File: src/lib/convex.ts
  #
  # Singleton factory for the Convex client. Used by all Convex
  # subscriptions and mutations throughout the application.

  store :convex_client, file: "src/lib/convex.ts" do
    singleton "getConvexClient() -> ConvexClient"
    url       "PUBLIC_CONVEX_URL"
  end
end
