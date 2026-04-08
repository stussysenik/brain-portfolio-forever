# ─── system/history.rb ────────────────────────────────────────────────────────
# Persistent session history for the Mission Control Brain.
# ─────────────────────────────────────────────────────────────────────────────

require 'json'
require 'fileutils'

module SystemDSL
  class History
    PATH = File.join(Dir.pwd, 'system/data/chat_history.json')

    def self.save(query, response)
      ensure_dir!
      history = load
      history << {
        id: Time.now.to_i,
        timestamp: Time.now.to_s,
        query: query,
        response: response
      }
      File.write(PATH, JSON.pretty_generate(history))
    end

    def self.load
      ensure_dir!
      return [] unless File.exist?(PATH)
      JSON.parse(File.read(PATH))
    rescue
      []
    end

    private

    def self.ensure_dir!
      FileUtils.mkdir_p(File.dirname(PATH))
    end
  end
end
