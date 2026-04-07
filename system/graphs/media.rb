# ─── system/graphs/media.rb ──────────────────────────────────────────────────
#
# Media pipeline — preview modes, focal points, Mux integration, image handling.
#
# Every portfolio entry can have a visual preview. The preview system
# resolves which mode to use based on what data is available: Mux video
# takes priority, then static image with focal point, then live iframe,
# then placeholder. This cascade means the admin just fills in fields
# and the system picks the best rendering automatically.
#
# The focal point system lets the admin art-direct how images crop at
# every viewport size by setting a percentage-based anchor point.
# This is critical for responsive design: a face in a portrait should
# stay centered regardless of whether the container is 16:9 or 1:1.

meta do
  id           :media
  type         :graph
  depends_on   [:works_entries, :academic_entries, :gallery_items]
  semantics    "Media pipeline — preview modes, focal points, Mux integration, image handling"
end

module Media

  # ── Preview System ─────────────────────────────────────────────────────
  # Mode resolution pipeline — for each entry, the first matching mode wins.

  class PreviewSystem

    resolution_pipeline do
      step 1, "mux_playback_id present?  -> video mode"
      step 2, "preview URL present?      -> static mode (image + focal point)"
      step 3, "url present + live config? -> live mode (sandboxed iframe)"
      step 4, "none                       -> placeholder / empty state"
    end

    modes do

      mode :live do
        mechanism    :iframe
        sandbox      true
        fidelity     :highest
        cost         :heavy
        description  "Sandboxed iframe rendering of the actual project URL"

        config do
          field :viewport, description: "iframe viewport dimensions"
          field :cam,      description: "camera/scroll position within iframe"
        end
      end

      mode :static do
        mechanism    :image
        fidelity     :high
        cost         :light
        description  "Static image with focal point positioning"

        config do
          field :focal_x,    type: :float, range: "0-100%", description: "horizontal anchor"
          field :focal_y,    type: :float, range: "0-100%", description: "vertical anchor"
          field :zoom,       type: :float, default: 1.0
          field :object_fit, default: :cover
        end

        editor  "src/lib/admin/controls/FocalPointEditor.svelte"
      end

      mode :video do
        mechanism    :mux_player
        fidelity     :highest
        cost         :medium
        description  "Mux-hosted adaptive video with intersection-based autoplay"

        config do
          autoplay  :on_intersection, threshold: 0.3
          muted     true
          loop      true
          controls  :on_hover
        end
      end
    end
  end

  # ── Focal Point System ─────────────────────────────────────────────────
  # Percentage-based image anchoring. The admin places a crosshair on
  # the preview image; the coordinates translate to CSS object-position.

  class FocalPointSystem
    editor    "src/lib/admin/controls/FocalPointEditor.svelte"

    fields do
      field :focal_x, type: :float, range: "0-100%", description: "horizontal anchor percentage"
      field :focal_y, type: :float, range: "0-100%", description: "vertical anchor percentage"
    end

    display    "object-position: focalX% focalY%; object-fit: cover"

    related do
      crop_preview    file: "src/lib/admin/controls/CropPreviewCell.svelte",
                      description: "single aspect-ratio crop preview with focal point"
      crop_truth      file: "src/lib/admin/controls/CropTruthTable.svelte",
                      description: "multi-ratio crop grid with focal point editor + zoom"
    end

    used_by    [:works_entries]
    semantics  "Repositions preview images within cover-fit containers without cropping the source"
  end

  # ── Image Handling ─────────────────────────────────────────────────────
  # Current state: minimal optimization. Images are served at original
  # resolution with only lazy loading via IntersectionObserver.

  class ImageHandling
    lazy_loading   :intersection_observer    # OnePageView rootMargin: "100% 0px"
    responsive     :none                     # no srcset, no <picture>, no format variants
    compression    :none                     # images served as-is from URLs
    formats        [:jpg, :png, :gif, :webp] # whatever the source provides
    optimization   :planned                  # no resize/compress pipeline yet

    semantics  "Images are served at original resolution; only optimization is lazy loading via IntersectionObserver"
  end

  # ── Mux Integration ────────────────────────────────────────────────────
  # Mux provides adaptive video streaming. Each entry with a
  # mux_playback_id gets a Mux player component with autoplay,
  # muted, loop, and hover controls.

  class MuxIntegration
    package    "@mux/mux-player@3.11.7"
    component  "src/lib/components/MuxVideo.svelte"

    used_by do
      section :works,    via: :mux_playback_id
      section :academia, via: :mux_playback_id
      section :gallery,  via: :mux_playback_id
    end

    per_entry  :mux_playback_id
    quality    :adaptive
  end
end
