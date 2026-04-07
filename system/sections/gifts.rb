# ─── system/sections/gifts.rb ─────────────────────────────────────────────────
#
# Manifesto, call to action, and contact — a singleton content page.
#
# Gifts is a single-document section (no list of entries). It stores a
# manifesto block, a call-to-action string, and a contact email. The admin
# upserts the entire config as one document. The public page renders the
# manifesto as scrollable prose.

meta do
  id           :gifts
  type         :section
  cluster      :curatorial
  semantics    "Manifesto, CTA, and contact"
  route        "/gifts"
  data_table   :gifts_config
  depends_on   []
  touches      [:pages, :admin_history]
  edited_by    :gifts_admin
  files        component: "src/lib/sections/GiftsSection.svelte",
               admin:     "src/lib/admin/GiftsAdmin.svelte"
end

class Gifts < Section
  section_type :gifts

  singleton true

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :content do
      field :title,          type: :string
      field :manifesto,      type: :text
      field :call_to_action, type: :string
      field :contact_email,  type: :string
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (singleton upsert) ────────────────────────────────────────────

  edited_by :gifts_admin, file: "src/lib/admin/GiftsAdmin.svelte" do
    upsert "gifts.upsertGiftsConfig"
    read   "gifts.getGiftsConfig"
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,         as: :section_slot
  touches :admin_history, on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:GiftsSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow  :prose_scroll, css_class: ".manifesto"
    singleton true   # always one document, no list view
  end
end
