# ─── system/stores/blog-posts.rb ─────────────────────────────────────────────
#
# Long-form thinking — markdown content addressed by slug. Each post
# carries a title, slug (for URL routing), markdown content body, an
# explicit excerpt, optional tags and cover image, and a published_at
# timestamp for chronological sorting.
#
# Blog posts support detail views at /blog/[slug] resolved via the
# by_slug index. No order field — sorting is by published_at descending.

meta do
  id                   :blog_posts
  type                 :store
  pattern              :crud_section
  convex_file          "convex/blog.ts"
  schema_table         "blogPosts"
  indexes              [:by_slug]
  feeds                [:blog]
  subscribed_globally  false
  semantics            "long-form thinking — markdown content, slug-addressed"
end

store :blog_posts do
  includes :CRUDSection

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title, type: :string, required: true
      field :slug,  type: :string, required: true, unique: true
    end

    group :content do
      field :content,     type: :text       # markdown body
      field :excerpt,     type: :text       # explicit excerpt, no auto-truncation
      field :tags,        type: :array, of: :string
      field :cover_image, type: :string     # URL
    end

    group :timeline do
      field :published_at, type: :string    # ISO timestamp
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Indexes ─────────────────────────────────────────────────────────────

  index :by_slug, fields: [:slug]

  # ── Queries ─────────────────────────────────────────────────────────────

  query :getVisiblePosts do
    description  "visible posts sorted by published_at desc — public API"
    returns      "BlogPost[]"
    filters      visible: true
    sort_by      :published_at, direction: :desc
  end

  query :getFullPosts do
    description  "ALL posts including hidden — admin API"
    returns      "BlogPost[]"
  end

  query :getBySlug do
    description  "single post by slug — detail page resolver"
    returns      "BlogPost | null"
    param        :slug, type: :string
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :createPost,       description: "insert new blog post"
  mutation :updatePost,       description: "patch post by ID"
  mutation :deletePost,       description: "remove post by ID"
  mutation :toggleVisibility, description: "flip visible boolean"
end
