#!/usr/bin/env ruby
# ─── system/studio.rb ────────────────────────────────────────────────────────
# The Studio — multi-role team REPL over the Brain (desktop surface).
# Usage: ruby system/studio.rb
#
# Shares the YAML corpus with the mobile web surface at /studio.
# Both surfaces read + append to system/data/studio-corpus.yaml.
# Fully specified in system/graphs/studio.rb — read that first.
# ─────────────────────────────────────────────────────────────────────────────

require "irb"
require "yaml"
require "time"
require_relative "kernel"

SystemDSL.load_env!
SystemDSL.load_all!

STUDIO_DATA_DIR = File.join(File.dirname(__FILE__), "data")
STUDIO_CORPUS   = File.join(STUDIO_DATA_DIR, "studio-corpus.yaml")
CORPUS_TAIL     = 40

Dir.mkdir(STUDIO_DATA_DIR) unless Dir.exist?(STUDIO_DATA_DIR)
unless File.exist?(STUDIO_CORPUS)
  File.write(STUDIO_CORPUS, "# Studio Corpus\n\ndecisions: []\n")
end

ROLE_PROMPTS = {
  ix: "[ROLE: INTERACTION DESIGNER — flows, affordances, feedback loops. " \
      "Ground answers in design/motion.rb, design/admin.rb, graphs/controls.rb, subsystems/keyboard.rb. " \
      "Forbidden: talking about pixels without a state transition to justify them.]",

  pd: "[ROLE: PRODUCTION DESIGNER — form, shape, editorial composition, grid rhythm, measure. " \
      "Ground answers in design/layout.rb, design/typography.rb, design/atomic-hierarchy.rb. " \
      "Forbidden: proposing a new component before a layout ratio justifies it.]",

  ind: "[ROLE: INDUSTRIAL DESIGNER — physical feel, object-ness, tactile weight, material honesty. " \
       "Ground answers in design/color-system.rb, design/motion.rb, subsystems/pixel-engine.rb, graphs/media.rb. " \
       "Forbidden: gradients without a physical reason.]",

  edx: "[ROLE: EXPERIENCE DESIGN ENGINEER — sees all, owns nothing, ships everything. " \
       "Ground answers in index.rb, all graphs/, all design/, all subsystems/.]",
}.freeze

# ── Corpus YAML read / append ────────────────────────────────────────────────
def corpus_load
  raw = File.read(STUDIO_CORPUS)
  doc = YAML.safe_load(raw, permitted_classes: [Symbol, Time], aliases: true) || {}
  doc["decisions"] ||= []
  doc
rescue Psych::SyntaxError => e
  puts "#{DIM}  corpus parse error: #{e.message}#{RESET}"
  { "decisions" => [] }
end

def corpus_append(role:, text:, cites: [])
  doc = corpus_load
  doc["decisions"] << {
    "ts"    => Time.now.utc.iso8601,
    "role"  => role.to_s,
    "text"  => text.strip,
    "cites" => Array(cites),
  }
  header = "# Studio Corpus\n\n"
  File.write(STUDIO_CORPUS, header + doc.to_yaml(line_width: 120).sub(/^---\n/, ""))
  doc["decisions"].length
end

def corpus_tail(n = CORPUS_TAIL)
  decisions = corpus_load["decisions"]
  tail = decisions.last(n)
  return "(corpus is empty — no prior decisions)" if tail.empty?
  tail.map { |d|
    cites = d["cites"]&.any? ? " — cites: #{d["cites"].join(', ')}" : ""
    "- [#{d["ts"]}] (#{d["role"]}) #{d["text"]}#{cites}"
  }.join("\n")
end

# ── Silent IRB return ────────────────────────────────────────────────────────
class StudioControl
  def inspect; ""; end
end
$studio = StudioControl.new

# ── iA-Writer-calm print helpers ─────────────────────────────────────────────
DIM   = "\e[2m"
BOLD  = "\e[1m"
RESET = "\e[0m"
RULE  = "─" * 72

def print_header(title)
  puts
  puts "#{DIM}#{RULE}#{RESET}"
  puts "  #{BOLD}#{title}#{RESET}"
  puts "#{DIM}#{RULE}#{RESET}"
end

# ── Core query ───────────────────────────────────────────────────────────────
def ask_as(role, prompt)
  prefix = ROLE_PROMPTS.fetch(role) { "[ROLE: UNKNOWN]" }
  corpus = corpus_tail
  full   = "#{prefix}\n\n[CORPUS CONTEXT — the studio's accumulated decisions, newest at the bottom]\n#{corpus}\n\n[QUESTION]\n#{prompt}"

  print_header "#{role.to_s.upcase} // #{prompt}"
  started = Time.now
  SystemDSL::NIMClient.query(full) do |delta|
    print delta
    $stdout.flush
  end
  latency_ms = ((Time.now - started) * 1000).round

  puts
  puts "#{DIM}#{RULE}#{RESET}"
  decisions_count = corpus_load["decisions"].length
  puts "#{DIM}  #{latency_ms}ms  ·  corpus: #{decisions_count} decisions  ·  role: #{role}#{RESET}"

  $studio
end

# ── Role commands ────────────────────────────────────────────────────────────
def ix(prompt);  ask_as(:ix,  prompt); end
def pd(prompt);  ask_as(:pd,  prompt); end
def ind(prompt); ask_as(:ind, prompt); end
def edx(prompt); ask_as(:edx, prompt); end

# ── Teach — promote a decision to the corpus ────────────────────────────────
def teach(note, role: :edx, cites: [])
  if note.to_s.strip.empty?
    puts "#{DIM}  teach: note was empty — nothing appended#{RESET}"
    return $studio
  end
  count = corpus_append(role: role, text: note, cites: cites)
  puts "#{DIM}  taught → #{STUDIO_CORPUS}#{RESET}"
  puts "#{DIM}  now: #{count} decisions#{RESET}"
  $studio
end

# ── Rituals ──────────────────────────────────────────────────────────────────
def daily
  ask_as(:edx, <<~PROMPT)
    MORNING BRIEF — synthesize in six lines or fewer.

    Corpus tail (newest decisions at the bottom):
    #{corpus_tail(20)}

    Respond with:
      1. What the studio touched recently (one line)
      2. Open decisions from the corpus (one line each, max 3)
      3. The single highest-leverage thing to do before 09:30 today
  PROMPT
end

def review(facet)
  facet_files = {
    layout:     ["design/layout.rb", "design/typography.rb", "design/atomic-hierarchy.rb"],
    motion:     ["design/motion.rb", "subsystems/pixel-engine.rb", "subsystems/keyboard.rb"],
    color:      ["design/color-system.rb"],
    typography: ["design/typography.rb", "design/layout.rb"],
    hierarchy:  ["design/atomic-hierarchy.rb", "graphs/identity.rb"],
  }[facet.to_sym]

  unless facet_files
    puts "#{DIM}  review: unknown facet. Try :layout :motion :color :typography :hierarchy#{RESET}"
    return $studio
  end

  ask_as(:edx, <<~PROMPT)
    DESIGN REVIEW — facet: #{facet}
    Files in scope: #{facet_files.join(', ')}

    Walk these files. Surface THREE tensions in the #{facet} facet right now.
    For each tension, ask me one question that would resolve it as a teach-back.
    Do not propose solutions — the team decides.
  PROMPT
end

def handoff
  ask_as(:edx, <<~PROMPT)
    HANDOFF — three columns from the corpus tail.

    Corpus tail:
    #{corpus_tail(30)}

    Output three columns:
      SAFE     — can act on
      OPEN     — still undecided
      NEEDS_ME — requires a human decision
  PROMPT
end

def retro(days = 7)
  ask_as(:edx, <<~PROMPT)
    RETRO — recent corpus.

    Corpus tail (last 40 decisions):
    #{corpus_tail(40)}

    Answer:
      1. What the corpus learned recently (one paragraph)
      2. Which decision pattern repeated
      3. Which ritual did the team skip and why
  PROMPT
end

# ── Help ─────────────────────────────────────────────────────────────────────
def help
  print_header "STUDIO // COMMANDS"
  puts <<~HELP
    #{DIM}─ ROLE QUERIES ────────────────────────────────────────────────────#{RESET}
      ix  "prompt"     Interaction designer — flows, affordances, feedback
      pd  "prompt"     Production designer  — form, shape, editorial, grid
      ind "prompt"     Industrial designer  — physical feel, material, weight
      edx "prompt"     Experience design engineer — sees all, owns all

    #{DIM}─ RITUALS ─────────────────────────────────────────────────────────#{RESET}
      daily                Morning brief — corpus-grounded
      review :layout       Design review on a facet (:layout :motion :color :typography :hierarchy)
      handoff              Three-column SAFE / OPEN / NEEDS_ME
      retro 7              Last-N-days retro on corpus + rituals

    #{DIM}─ TEACH-BACK ──────────────────────────────────────────────────────#{RESET}
      teach "note"                     Append a decision line to the corpus
      teach "note", role: :pd          Tag it with a specific role
      teach "note", cites: ["x.rb"]    Attach file citations
      corpus                           Print the corpus tail (40 lines)

    #{DIM}─ META ────────────────────────────────────────────────────────────#{RESET}
      find(:id)            Lookup a component in the DSL registry
      what_uses(:id)       Reverse dependency lookup
      registry             Raw registry
      exit                 Power down

  HELP
  $studio
end

def corpus
  puts corpus_tail
  $studio
end

def find(id)
  SystemDSL.registry.metadata[id]
end

def what_uses(id)
  SystemDSL.registry.metadata.select { |_, v| v[:depends_on] && v[:depends_on].include?(id) }.keys
end

def registry
  SystemDSL.registry
end

# ── Boot ─────────────────────────────────────────────────────────────────────
puts
puts "#{DIM}#{RULE}#{RESET}"
puts "  #{BOLD}STUDIO // BRAIN ONLINE#{RESET}"
puts "  #{DIM}four roles, one Brain, a YAML corpus shared with /studio on the web#{RESET}"
puts "#{DIM}#{RULE}#{RESET}"
puts "  #{DIM}type `help` for commands · `daily` for the morning brief · `exit` to quit#{RESET}"
puts "  #{DIM}corpus: #{corpus_load["decisions"].length} decisions#{RESET}"
puts "#{DIM}#{RULE}#{RESET}"
puts

ARGV.clear
IRB.start
