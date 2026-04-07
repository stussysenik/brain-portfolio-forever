# ─── system/sections/likes.rb ─────────────────────────────────────────────────
#
# Categorized bookmarks and recommendations — an accordion of curated links.
#
# Likes organizes external bookmarks into named categories. Each category
# holds an unbounded array of string items (URLs or short descriptions).
# The admin can reorder categories and toggle their visibility. Categories
# expand as accordion panels on the public-facing page.

meta do
  id           :likes
  type         :section
  cluster      :curatorial
  semantics    "Categorized bookmarks and recommendations"
  route        "/likes"
  data_table   :likes_categories
  indexes      [:by_order]
  depends_on   []
  touches      [:pages, :admin_history]
  edited_by    :likes_admin
  files        component: "src/lib/sections/LikesSection.svelte",
               admin:     "src/lib/admin/LikesAdmin.svelte"
end

class Likes < Section
  section_type :likes

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title, type: :string, required: true
    end

    group :content do
      field :items, type: :array, of: :string   # bookmarks / recommendations
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (CRUD + queries) ──────────────────────────────────────────────

  edited_by :likes_admin, file: "src/lib/admin/LikesAdmin.svelte" do
    create      "likes.createCategory"
    update      "likes.updateCategory"
    delete      "likes.deleteCategory"
    toggle      "likes.toggleVisibility"
    reorder     "likes.reorderCategories"
    read        "likes.getFullLikes"        # admin: returns all categories
    public_read "likes.getVisibleLikes"     # public: visible only
  end

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,         as: :section_slot
  touches :admin_history, on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:LikesSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :accordion, per: :category
    content_count :categories, min: 0
    nested_count  :items, per_category: :unbounded
  end
end
