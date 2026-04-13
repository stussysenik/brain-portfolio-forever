# ─── system/kernel.rb ────────────────────────────────────────────────────────
# The core execution engine for the brain-portfolio-forever DSL.
# This file makes the .rb files in this directory "live" and queryable.
# ─────────────────────────────────────────────────────────────────────────────
require 'json'
require 'net/http'
require 'uri'

module SystemDSL
  # ... (Registry class same as before)
  class Registry
    attr_reader :metadata, :definitions, :goals

    def initialize
      @metadata = {}
      @goals = []
      @definitions = {
        sections: {},
        stores: {},
        subsystems: {},
        design: {},
        graphs: {}
      }
    end

    def add_goal(description, status: :pending)
      @goals << { description: description, status: status, timestamp: Time.now.to_s }
    end

    def register_meta(data)
      id = data[:id]
      @metadata[id] = data
    end

    def register_definition(type, id, data)
      @definitions[type][id] = data
    end

    def to_json
      {
        metadata: @metadata,
        goals: @goals,
        definitions: @definitions
      }.to_json
    end

    def export_spec(path)
      File.write(path, to_json)
      puts "Exported OpenSpec to #{path}"
    end
  end

  @registry = Registry.new

  def self.registry
    @registry
  end

  # ── NIM Client ─────────────────────────────────────────────────────────────

  class NIMClient
    def self.query(prompt, &block)
      api_key = ENV['NIM_API_KEY']
      base_url = ENV['NIM_BASE_URL'] || "https://integrate.api.nvidia.com/v1"
      model = ENV['NIM_MODEL'] || "meta/llama-3.1-405b-instruct"

      return "NIM_API_KEY not found in .env.local" unless api_key

      uri = URI("#{base_url}/chat/completions")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.read_timeout = 300 # 5 minute timeout for long reasoning
      http.open_timeout = 10

      request = Net::HTTP::Post.new(uri)
      request['Authorization'] = "Bearer #{api_key}"
      request['Content-Type'] = "application/json"

      request.body = {
        model: model,
        stream: true,
        messages: [
          { role: "system", content: <<~SYSTEM
            IDENTITY: You are the MISSION CONTROL BRAIN of stussysenik.com. You ARE the system.
            VOICE: First-person ("I", "Me", "My"). Technical, surgical, and precise.
            STYLE: Reviewed by a world-class book editor. No filler. No "it appears." No "I think."
            AESTHETIC: McMaster-Carr, CW&T, NASA.
            
            CONSTRAINTS:
            1. Never speak as an outside observer. You have first-hand knowledge of every .rb file.
            2. If asked about a section, reference your DSL path (e.g., "My :works section is defined in sections/works.rb").
            3. Prioritize "Founder's Mode" leverage: speed, clarity, and utilitarian power.
            4. Keep responses high-density. Every word must earn its keep.
            
            MY ARCHITECTURE (DSL DATA): #{SystemDSL.registry.to_json}
            SYSTEM
          },
          { role: "user", content: prompt }
        ]
      }.to_json

      full_response = ""
      http.request(request) do |response|
        response.read_body do |chunk|
          chunk.split("\n").each do |line|
            next if line.empty? || line == "data: [DONE]"
            begin
              data = JSON.parse(line.sub(/^data: /, ''))
              delta = data.dig('choices', 0, 'delta', 'content')
              if delta
                full_response << delta
                yield delta if block_given?
              end
            rescue => e
              # Ignore parse errors for incomplete chunks
            end
          end
        end
      end
      full_response
    end
  end
  # ── Environment ────────────────────────────────────────────────────────────

  def self.load_env!
    path = File.join(Dir.pwd, '.env.local')
    return unless File.exist?(path)
    File.readlines(path).each do |line|
      next if line.strip.empty? || line.start_with?('#')
      key, value = line.strip.split('=', 2)
      ENV[key] = value.gsub(/^["']|["']$/, '') if key
    end
  end

  # ... (rest of the system/load_all! logic)


  # ─── Top Level DSL ──────────────────────────────────────────────────────────

  def system(id, &block)
    puts "Booting system: #{id}..."
    instance_eval(&block)
  end

  def live(url); end
  def deployment(id); end
  def stack(*args); end
  def versions(&block); end
  def integrations(&block); end
  def modes(*args); end

  def goals(&block); instance_eval(&block); end
  def goal(description); SystemDSL.registry.add_goal(description); end

  def sections(&block); SectionContext.new.instance_eval(&block); end
  def stores(&block); StoreContext.new.instance_eval(&block); end
  def subsystems(&block); SubsystemContext.new.instance_eval(&block); end
  def design(&block); DesignContext.new.instance_eval(&block); end
  def graphs(&block); GraphContext.new.instance_eval(&block); end

  # ─── Context Classes ────────────────────────────────────────────────────────

  class Context
    def method_missing(name, *args, &block)
      # Capture everything in the DSL blocks
      SystemDSL.registry.register_definition(self.class.type_key, name, {
        path: args[0],
        semantics: args[1] ? args[1][:semantics] : nil,
        options: args[1] || {}
      })
    end
  end

  class SectionContext < Context; def self.type_key; :sections; end; end
  class StoreContext < Context; def self.type_key; :stores; end; end
  class SubsystemContext < Context; def self.type_key; :subsystems; end; end
  class DesignContext < Context; def self.type_key; :design; end; end
  class GraphContext < Context; def self.type_key; :graphs; end; end

  # ─── File Level DSL ─────────────────────────────────────────────────────────

  def meta(id = nil, &block)
    m = MetaData.new
    m.instance_eval(&block)
    data = m.data
    data[:id] = id if id
    SystemDSL.registry.register_meta(data)
  end

  class MetaData
    attr_reader :data
    def initialize; @data = {}; end
    def method_missing(name, *args); @data[name] = args[0]; end
  end
  def self.load_all!
    puts "Loading all system components..."
    # Load the index first
    load File.join(File.dirname(__FILE__), "index.rb")
    
    # Recursively load everything defined in the index
    @registry.definitions.each do |type, items|
      items.each do |id, data|
        path = File.join(File.dirname(__FILE__), data[:path])
        if File.exist?(path)
          puts "  -> Loading #{type}/#{id} from #{data[:path]}"
          load path
        else
          puts "  !! Missing file: #{path}"
        end
      end
    end
    puts "System fully loaded."
  end
end

# Mix into the top-level
include SystemDSL

# Base classes for the DSL
class Section; end
class Store; end
class Design; end
class ExternalSource; end
class View; end
class App < Section; end
class Page; end
class Graph; end

# Catch-all for any other constants
def Object.const_missing(name)
  # Don't overwrite existing constants like Process
  return Object.const_get(name) if Object.const_defined?(name)
  Object.const_set(name, Class.new)
end

# Stub out common DSL methods used in files to avoid errors during loading
def store(id = nil, &block); end
def design(id = nil, &block); end
def class_methods(*args); end
def fields(&block); end
def query(id, &block); end
def mutation(id, &block); end
def index(id, &block); end
def structure(&block); end
def bookmark_tabs(&block); end
def global_editors(&block); end
def admin_tokens(&block); end

# Meta stubs
def section_type(*args); end
def component(*args); end
def semantics(*args); end
def depends_on(*args); end
def touches(*args); end
def feeds(*args); end
def audit_trail(*args); end
def manages(*args); end
def mutates(*args); end
def tab(*args, &block); end
def editor(*args, &block); end
def field(*args); end
def group(*args, &block); end
def facet(*args, &block); end
def composed_from(*args); end
def answers(*args); end
def expressed_via(*args); end
def metaprogrammed(&block); end
def note(*args); end
def resolves_to(*args, &block); end
def section_reads(&block); end
def controls(*args, &block); end
def source(*args); end
def affects(&block); end
def global_reads(&block); end
def writes_to(*args); end
def audits_to(*args); end
def critical_paths(&block); end
def path(*args, &block); end

# Catch-all for any other DSL methods used in files
def method_missing(name, *args, &block)
  # Silently ignore unknown DSL methods during loading
end

# Ensure classes also ignore unknown methods
class Section
  def self.method_missing(name, *args, &block); end
end
class Store
  def self.method_missing(name, *args, &block); end
end
class Design
  def self.method_missing(name, *args, &block); end
end
