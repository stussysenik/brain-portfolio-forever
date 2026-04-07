# ─── system/design/color-system.rb ───────────────────────────────────────────
#
# OKLCH color system with 5 themes, 4 category colors, 9 entry highlights,
# 7 palette colors, and 2 matrix overrides.
#
# The entire color system is perceptually uniform — OKLCH guarantees that
# equal numeric steps produce equal perceived changes. This matters because
# theme switching must feel consistent: switching from minimal to terminal
# should change mood, not readability.
#
# Themes are applied via data-theme attribute on <html>. Category colors
# distinguish content domains. Entry highlights let the admin emotionally
# code individual projects. Matrix modes (brutalist, night-vision) override
# the visual layer for dramatic effect.
#
# Defined in: src/app.css (~1,550 lines)
# Switched via: data-theme on <html>, data-matrix for matrix overrides

meta do
  id           :color_system
  type         :design
  model        :oklch
  location     "src/app.css"
  switched_via "data-theme attribute on <html>"
  depends_on   [:controls]
  semantics    "OKLCH color system with 5 themes, 4 category colors, 9 highlights, and 2 matrix overrides"
end

class ColorSystem
  model :oklch   # perceptually uniform — lightness, chroma, hue

  # ── Themes ──────────────────────────────────────────────────────────────
  # Each theme defines a complete token set. The first matching data-theme
  # attribute wins. Themes are persisted in localStorage and synced to
  # the Convex themes store for admin control.

  themes do

    theme :minimal do
      type           :light
      is_default     true
      description    "Clean, warm-neutral light theme with electric blue accent"

      tokens do
        bg             "oklch(0.985 0.002 80)"
        bg_alt         "oklch(0.970 0.002 80)"
        surface        "oklch(1.000 0 0)"
        text           "oklch(0.145 0.005 285)"
        text_secondary "oklch(0.365 0.005 285)"
        text_muted     "oklch(0.485 0.005 285)"
        text_subtle    "oklch(0.670 0.005 285)"
        accent         "oklch(0.546 0.245 264)"      # electric blue
        accent_hover   "oklch(0.488 0.243 264)"
        accent_subtle  "oklch(0.932 0.042 264)"
        border         "oklch(0.910 0.002 80)"
      end

      highlight_style  "solid background color"
    end

    theme :studio do
      type           :light
      description    "Achromatic light theme — APCA-verified contrast, true neutral"

      tokens do
        bg             "#FAFAFA"
        bg_alt         "#F5F5F5"
        surface        "#FFFFFF"
        text           "#111111"         # APCA Lc 97
        text_secondary "#555555"         # APCA Lc 66
        text_muted     "#777777"
        text_subtle    "#999999"
        accent         "#333333"         # achromatic — true neutral
        accent_hover   "#111111"
        accent_subtle  "#F0F0F0"
        border         "#E8E8E8"
      end

      highlight_style  "gradient background + left border accent"
    end

    theme :terminal do
      type           :dark
      description    "GitHub Dark inspired — cyan accent on deep navy"

      tokens do
        bg             "#0D1117"         # GitHub Dark
        bg_alt         "#161B22"
        surface        "#21262D"
        text           "#E6EDF3"
        text_secondary "#8B949E"
        text_muted     "#6E7681"
        text_subtle    "#484F58"
        accent         "#00D9FF"         # cyan
        accent_hover   "#33E0FF"
        accent_subtle  "rgba(0, 217, 255, 0.1)"
        border         "#30363D"
      end

      highlight_style  "rgba wash + colored border"
    end

    theme :darkroom do
      type           :dark
      description    "SMPTE reference black ~5 cd/m2 — cinematic viewing"

      tokens do
        bg             "#141414"         # SMPTE reference ~5 cd/m2
        bg_alt         "#1A1A1A"
        surface        "#222222"
        text           "#E8E8E8"         # APCA Lc 89
        text_secondary "#A0A0A0"         # APCA Lc 61
        text_muted     "#808080"
        text_subtle    "#606060"
        accent         "#00D9FF"         # cyan
        accent_hover   "#33E0FF"
        accent_subtle  "rgba(0, 217, 255, 0.08)"
        border         "#2A2A2A"
      end

      highlight_style  "rgba wash + colored border"
    end

    theme :accessible do
      type           :light
      description    "WCAG AAA compliant — maximum contrast, bold weight"

      tokens do
        bg             "#FFFFFF"
        bg_alt         "#F8F8F8"
        surface        "#FFFFFF"
        text           "#000000"
        text_secondary "#333333"
        text_muted     "#555555"
        text_subtle    "#777777"
        accent         "#0066CC"         # WCAG AAA blue
        accent_hover   "#0052A3"
        accent_subtle  "#E6F0FF"
        border         "#333333"
      end

      font_weight    700                 # bold for readability
      highlight_style  "#FFF background + black border"
    end
  end

  # ── Category Colors ─────────────────────────────────────────────────────
  # Four content domains, each with an OKLCH color that maintains
  # perceptual consistency across light and dark themes.

  category_colors do
    design         "oklch(0.580 0.180 350)"    # magenta
    technology     "oklch(0.540 0.200 260)"    # blue
    art            "oklch(0.720 0.160 85)"     # gold
    film           "oklch(0.540 0.160 300)"    # purple
  end

  # ── Palette Colors ─────────────────────────────────────────────────────
  # Named colors used across the system for branding, badges, and accents.

  palette_colors do
    electric_green "#44D62C"         # Pantone 802 C
    orange         "#F97242"         # Pantone 2026 C
    ocean          "#B3EBF2"
    gold           "#D2AF26"
    pink           "#FFC5D3"
    cloud          "#F0EEE9"         # Pantone Cloud Dancer
    red            "#691424"         # Pantone Sceptre Red
  end

  # ── Entry Highlights ────────────────────────────────────────────────────
  # 9 highlight colors applied via data-highlight="1" through "9".
  # The admin assigns a highlight number per entry; the rendering
  # adapts per theme (solid bg in light, rgba wash in dark, etc.).

  entry_highlights do
    count  9
    attribute  "data-highlight"
    values     1..9

    # Highlight names (semantic, not prescriptive):
    highlight 1, :yellow
    highlight 2, :green
    highlight 3, :electric
    highlight 4, :orange
    highlight 5, :ocean
    highlight 6, :gold
    highlight 7, :pink
    highlight 8, :cloud
    highlight 9, :red

    rendering do
      minimal:     "solid background color"
      studio:      "gradient background + left border accent"
      terminal:    "rgba wash + colored border"
      darkroom:    "rgba wash + colored border"
      accessible:  "#FFF background + black border"
    end
  end

  # ── Matrix Modes ────────────────────────────────────────────────────────
  # Override modes from the controls store that dramatically transform
  # the visual layer. Applied via data-matrix attribute on <html>.

  matrix_modes do
    source  :controls_store, field: :theme_matrix

    mode :brutalist do
      description    "Raw, confrontational aesthetic"
      font_family    :monospace
      border_radius  "0"
      border_width   "3px"
      font_weight    700
      text_transform :uppercase
    end

    mode :night_vision do
      description    "Surveillance-camera green phosphor aesthetic"
      text_color     "#00ff41"         # classic green terminal
      bg_color       "#000000"
      effects        [:crt_scanlines]
      font_family    :monospace
    end
  end
end
