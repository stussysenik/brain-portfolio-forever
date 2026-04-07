# ─── system/stores/cv-profile.rb ─────────────────────────────────────────────
#
# The identity singleton — who you are. Name, title, bio, social links,
# skills, taglines. This is one of four globally-subscribed stores because
# cv_profile data bleeds into the nav bar (profile name, social links),
# the hero section (taglines, short_bio), and terminal neofetch output.
#
# Every page loads cv_profile via the root +layout.svelte subscription.
# Changing the name here changes it everywhere — nav, hero, terminal.

meta do
  id                   :cv_profile
  type                 :store
  pattern              :singleton_config
  convex_file          "convex/cv.ts"
  schema_table         "cvProfile"
  indexes              []
  feeds                [:hero, :nav, :terminal_neofetch, :cv]
  subscribed_globally  true
  semantics            "the single source of truth for WHO — name, title, bio, links, skills"
end

store :cv_profile do
  includes :SingletonConfig

  # ── Fields ──────────────────────────────────────────────────────────────

  fields do
    group :identity do
      field :name,      type: :string,  required: true
      field :job_title, type: :string
      field :summary,   type: :text
      field :short_bio, type: :text
      field :location,  type: :string
      field :email,     type: :string
    end

    group :social do
      field :url,     type: :string          # personal website
      field :same_as, type: :array, of: :string   # social profile URLs
    end

    group :skills do
      field :knows_about, type: :array, of: :hash, schema: {
        name:        :string,
        proficiency: :string    # e.g. "expert", "intermediate"
      }
    end

    group :voice do
      field :taglines, type: :array, of: :hash, schema: {
        lang: :string,
        text: :string
      }
    end

    group :meta do
      field :available,    type: :boolean, default: true
      field :edition,      type: :string
      field :created_date, type: :string
    end
  end

  # ── Queries ─────────────────────────────────────────────────────────────

  query :get do
    description  "returns the profile document (first() or null)"
    returns      "CvProfile | null"
  end

  # ── Mutations ───────────────────────────────────────────────────────────

  mutation :updateProfile do
    description  "create-or-update the profile singleton"
    audits       true
  end

  # ── Global subscription ─────────────────────────────────────────────────
  # Subscribed in +layout.svelte via "cv.getVisibleCV"
  # Feeds: profile_name, social_links into nav chrome
  # Feeds: name, taglines, short_bio into hero section
  # Feeds: neofetch_fields into terminal commands
end
