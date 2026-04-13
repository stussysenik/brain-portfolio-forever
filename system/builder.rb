# ─── system/builder.rb ────────────────────────────────────────────────────────
# Builder engine for the brain-portfolio-forever DSL.
# Generates TypeScript, Convex, and Svelte artifacts from the DSL.
# ─────────────────────────────────────────────────────────────────────────────

module SystemDSL
  class Builder
    def self.generate_all!
      puts "Building artifacts from DSL..."
      generate_convex_schema!
      generate_svelte_types!
      generate_admin_manifest!
    end

    def self.generate_convex_schema!
      # Transform system/stores/*.rb definitions into Convex schema.ts
      puts "  -> Generating convex/schema.ts (Simulated)"
      # Logic to map :crud_section and :singleton_config patterns to Convex v.string(), v.boolean(), etc.
    end

    def self.generate_svelte_types!
      # Transform DSL metadata into system-types.d.ts for the frontend
      puts "  -> Generating src/lib/types/system-types.d.ts (Simulated)"
      # Logic to export metadata as TypeScript interfaces
    end

    def self.generate_admin_manifest!
      # Transform system/design/admin.rb into a dynamic admin configuration
      puts "  -> Generating src/lib/admin/manifest.json (Simulated)"
    end
  end
end
