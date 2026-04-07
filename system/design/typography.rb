# ─── system/design/typography.rb ──────────────────────────────────────────────
#
# Fluid clamp() typography with 9 switchable fonts.
#
# The type system uses CSS clamp() for every size — no media query
# breakpoints, just smooth scaling between a min and max with a
# viewport-relative preferred value. This means text sizes adapt
# continuously from 320px to 3840px+ viewports.
#
# Fonts are switchable at runtime via data-font attribute on <html>,
# persisted in localStorage('preferred-font'). The admin can also
# set fonts per-section in the style bookmark.
#
# Defined in: src/app.css (font-face declarations + custom properties)
# Switched via: data-font attribute on <html>

meta do
  id           :typography
  type         :design
  scale        :fluid_clamp
  location     "src/app.css"
  switched_via "data-font attribute on <html>, localStorage('preferred-font')"
  semantics    "Fluid clamp() typography with 9 switchable fonts"
end

class Typography
  scale :fluid_clamp

  # ── Sizes ───────────────────────────────────────────────────────────────
  # 12 fluid sizes from _3xs to hero. Each uses clamp(min, preferred, max)
  # where the preferred value includes a viewport-width component that
  # makes the size scale smoothly without breakpoints.

  sizes do
    _3xs     "clamp(0.500rem, 0.46rem + 0.13vw, 0.625rem)"    #  8px →  10px
    _2xs     "clamp(0.563rem, 0.52rem + 0.18vw, 0.750rem)"    #  9px →  12px
    xs       "clamp(0.688rem, 0.64rem + 0.20vw, 0.875rem)"    # 11px →  14px
    sm       "clamp(0.813rem, 0.76rem + 0.25vw, 1.000rem)"    # 13px →  16px
    base     "clamp(1.000rem, 0.95rem + 0.25vw, 1.250rem)"    # 16px →  20px
    lg       "clamp(1.125rem, 1.00rem + 0.50vw, 1.500rem)"    # 18px →  24px
    xl       "clamp(1.500rem, 1.25rem + 0.85vw, 2.250rem)"    # 24px →  36px
    _2xl     "clamp(2.000rem, 1.60rem + 1.30vw, 3.000rem)"    # 32px →  48px
    _3xl     "clamp(2.500rem, 1.95rem + 1.80vw, 4.000rem)"    # 40px →  64px
    _4xl     "clamp(3.250rem, 2.40rem + 2.60vw, 5.000rem)"    # 52px →  80px
    display  "clamp(4.000rem, 2.80rem + 4.20vw, 8.000rem)"    # 64px → 128px
    hero     "clamp(5.000rem, 3.50rem + 5.50vw, 12.00rem)"    # 80px → 192px
  end

  # ── Weights ─────────────────────────────────────────────────────────────
  # Non-standard values (450, 550, 650) use variable font interpolation
  # where available. Falls back to nearest standard weight.

  weights do
    thin:       100
    extralight: 200
    light:      300
    normal:     400
    medium:     450    # between regular and medium — subtle emphasis
    semibold:   550    # between medium and semibold — headings
    bold:       650    # between semibold and bold — strong emphasis
  end

  # ── Line Heights ────────────────────────────────────────────────────────

  line_heights do
    tight:    1.05     # hero text, display headings
    snug:     1.2      # section headings, compact UI
    normal:   1.55     # body text, descriptions
    relaxed:  1.7      # long-form reading, blog posts
  end

  # ── Letter Spacing ─────────────────────────────────────────────────────

  letter_spacing do
    tighter: "-0.04em"    # display/hero text — optical tightening
    tight:   "-0.025em"   # headings
    normal:  "-0.011em"   # body text — slight tightening from browser default
    wide:    "0.025em"    # small caps, labels
    wider:   "0.08em"     # uppercase labels, badges
    widest:  "0.15em"     # category chips, all-caps metadata
  end

  # ── Font Stacks ─────────────────────────────────────────────────────────
  # Two base stacks. The sans stack uses Inter as primary with system
  # fallbacks. The mono stack uses JetBrains Mono for code and terminal.

  font_stacks do
    sans  "'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif"
    mono  "'JetBrains Mono', ui-monospace, 'SF Mono', 'Cascadia Code', monospace"
  end

  # ── Switchable Fonts ────────────────────────────────────────────────────
  # 9 fonts the user can switch between at runtime. Each sets the
  # --font-sans or --font-body custom property. Switched via data-font
  # attribute on <html>, persisted in localStorage.

  switchable_fonts do
    font :inter,       family: "'Inter'",          category: :sans
    font :crimson,     family: "'Crimson Pro'",    category: :serif
    font :jetbrains,   family: "'JetBrains Mono'", category: :mono
    font :fira,        family: "'Fira Code'",      category: :mono
    font :space,       family: "'Space Grotesk'",  category: :sans
    font :rubik,       family: "'Rubik'",          category: :sans
    font :ibm_plex,    family: "'IBM Plex Sans'",  category: :sans
    font :times,       family: "'Times New Roman'", category: :serif
    font :helvetica,   family: "'Helvetica Neue'", category: :sans
  end

  switched_via "data-font attribute on <html>"
  persisted_in "localStorage('preferred-font')"

  # ── Rendering ───────────────────────────────────────────────────────────
  # Global text rendering settings applied to the root element.

  rendering do
    smoothing        :antialiased          # -webkit-font-smoothing: antialiased
    text_rendering   :optimize_legibility  # text-rendering: optimizeLegibility
    font_features    "'kern' 1, 'liga' 1, 'calt' 1"   # kerning, ligatures, contextual alternates
  end
end
