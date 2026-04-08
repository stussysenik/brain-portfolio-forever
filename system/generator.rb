# ─── system/generator.rb ──────────────────────────────────────────────────────
# Artifact Generator for Svelte/TypeScript.
# Bridges the Ruby Brain to the Svelte Body.
# ─────────────────────────────────────────────────────────────────────────────

require_relative 'kernel'

module SystemDSL
  class Generator
    def self.emit_svelte_store(path)
      SystemDSL.load_all!
      
      content = <<~TS
        // ─── src/lib/stores/brain.ts ──────────────────────────────────────────
        // GENERATED FROM RUBY DSL. DO NOT EDIT MANUALLY.
        // ──────────────────────────────────────────────────────────────────────
        import { writable } from 'svelte/store';

        export const metadata = writable(#{SystemDSL.registry.metadata.to_json});
        export const goals = writable(#{SystemDSL.registry.goals.to_json});
        export const definitions = writable(#{SystemDSL.registry.definitions.to_json});

        export const isThinking = writable(false);
        export const brainResponse = writable("");

        /**
         * Query the Mission Control Brain (Ruby API + NIM)
         * Reliable synchronous JSON fetch.
         */
        export async function queryBrain(nlp: string) {
          isThinking.set(true);
          brainResponse.set("");
          
          try {
            const res = await fetch('/api/chat', {
              method: 'POST',
              body: JSON.stringify({ nlp }),
              headers: { 'Content-Type': 'application/json' }
            });

            const data = await res.json();
            if (data.response) {
              brainResponse.set(data.response);
            } else if (data.error) {
              brainResponse.set(`[BRAIN_ERROR] ${data.error}`);
            }
          } catch (error) {
            brainResponse.set(`[NETWORK_ERROR] ${error.message}`);
          } finally {
            isThinking.set(false);
          }
        }
      TS

      File.write(path, content)
      puts "Generated Svelte Store: #{path}"
    end
  end
end
