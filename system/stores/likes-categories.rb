# ─── system/stores/likes-categories.rb ───────────────────────────────────────
#
# Curated bookmarks grouped by category — taste as identity. Each category
# holds a title and a string array of items (bookmarked links or references).
# Rendered as an accordion UI where each category expands to reveal its
# items. The nesting is flat: categories are CRUD entries, items are just
# a string[] field within each category.

meta do
  id                   :likes_categories
  type                 :store
  pattern              :crud_section
  convex_file          "convex/likes.ts"
  schema_table         "likesCategories"
  indexes              [:by_order]
  feeds                [:likes]
  subscribed_globally  false
  semantics            "curated bookmarks grouped by category — taste as identity"
end

store :likes_categories do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title, type: :string, required: true
    end

    group :content do
      field :items, type: :array, of: :string   # bookmark list
    end

    group :display do
      field :order,   type: :integer, default: 0
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_order, fields: [:order]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisibleLikes do
    description  "visible categories sorted by order — public API"
    returns      "LikesCategory[]"
    filters      visible: true
    sort_by      :order, direction: :asc
  end

  query :getFullLikes do
    description  "ALL categories including hidden — admin API"
    returns      "LikesCategory[]"
    sort_by      :order, direction: :asc
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createCategory,    description: "insert new category with next order"
  mutation :updateCategory,    description: "patch category by ID"
  mutation :deleteCategory,    description: "remove category by ID"
  mutation :toggleVisibility,  description: "flip visible boolean"
  mutation :reorderCategories, description: "batch-update order fields [{id, order}]"
end
