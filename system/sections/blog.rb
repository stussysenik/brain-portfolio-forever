# ─── system/sections/blog.rb ──────────────────────────────────────────────────
#
# Markdown blog with slug-based routing, excerpt truncation, and planned
# RSS/JSON feed support.
#
# Blog posts are the long-form content channel. Each entry carries a
# markdown body rendered via svelte-markdown, a slug for permalink routing,
# optional cover images, and tag-based categorization. The detail route
# resolves posts by slug index for O(1) lookup.
#
# Feed support (RSS and JSON) is planned but not yet implemented — no
# /feed.xml or /feed.json routes exist in the codebase today.

meta do
  id           :blog
  type         :section
  cluster      :curatorial
  semantics    "Markdown posts with slug routing"
  route        "/blog"
  data_table   :blog_posts
  indexes      [:by_slug]
  depends_on   []
  touches      [:pages, :admin_history]
  edited_by    :blog_admin
  files        component: "src/lib/sections/BlogSection.svelte",
               admin:     "src/lib/admin/BlogAdmin.svelte"
end

class Blog < Section
  section_type :blog_feed

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :title, type: :string,  required: true
      field :slug,  type: :string,  required: true
    end

    group :content do
      field :content,     type: :markdown
      field :excerpt,     type: :text
      field :tags,        type: :array, of: :string
      field :cover_image, type: :string
    end

    group :timeline do
      field :published_at, type: :datetime
    end

    group :display do
      field :visible, type: :boolean, default: true
    end
  end

  # ── Admin (CRUD + queries) ──────────────────────────────────────────────

  edited_by :blog_admin, file: "src/lib/admin/BlogAdmin.svelte" do
    create      "blog.createPost"
    update      "blog.updatePost"
    delete      "blog.deletePost"
    toggle      "blog.toggleVisibility"
    read        "blog.getFullPosts"        # admin: returns all posts
    public_read "blog.getVisiblePosts"     # public: visible only
    query       "blog.getBySlug"           # single post by slug
  end

  # ── Detail route ────────────────────────────────────────────────────────

  has_detail "/blog/[slug]", resolved_by: :by_slug_index

  # ── Feeds (planned) ────────────────────────────────────────────────────
  #
  # NOTE: No /feed.xml or /feed.json routes exist yet. These are planned
  # capabilities tracked here for future implementation.

  has_feeds [:rss, :json], planned: true

  # ── Side-effects ────────────────────────────────────────────────────────

  touches :pages,         as: :section_slot
  touches :admin_history, on: :every_mutation

  # ── Rendering ───────────────────────────────────────────────────────────

  renders_with [:BlogSection]

  # ── UI behavior ─────────────────────────────────────────────────────────

  ui_behavior do
    overflow      :vertical_stack, css_class: ".blog-list"
    truncation    :excerpt
    markdown      :content, renderer: :svelte_markdown
    sorting       :published_at, direction: :desc
  end
end
