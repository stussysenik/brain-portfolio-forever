# ─── system/audit.rb ─────────────────────────────────────────────────────────
# Audit engine for the brain-portfolio-forever DSL.
# Verifies data integrity, relationships, and "Signatures".
# ─────────────────────────────────────────────────────────────────────────────

module SystemDSL
  class Audit
    def self.run!
      results = {
        passed: [],
        failed: [],
        warnings: []
      }

      # 1. Verify all defined sections have matching stores
      SystemDSL.registry.definitions[:sections].each do |id, data|
        if SystemDSL.registry.definitions[:stores].key?("#{id}_entries".to_sym)
          results[:passed] << "Section :#{id} has matching store :#{id}_entries"
        else
          results[:warnings] << "Section :#{id} is missing a matching :#{id}_entries store"
        end
      end

      # 2. Verify dependencies exist
      SystemDSL.registry.metadata.each do |id, meta|
        if meta[:depends_on]
          Array(meta[:depends_on]).each do |dep|
            if SystemDSL.registry.metadata.key?(dep)
              results[:passed] << "Dependency :#{dep} for :#{id} exists"
            else
              results[:failed] << "Dependency :#{dep} for :#{id} is MISSING"
            end
          end
        end
      end

      # 3. Signature Check (Self-Correction)
      # Check if any store is missing a "pattern" (CRUDSection vs SingletonConfig)
      SystemDSL.registry.definitions[:stores].each do |id, data|
        if data[:options][:pattern]
          results[:passed] << "Store :#{id} has valid pattern :#{data[:options][:pattern]}"
        else
          results[:failed] << "Store :#{id} is missing a :pattern signature"
        end
      end

      results
    end
  end
end
