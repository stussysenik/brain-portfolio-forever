#!/usr/bin/env ruby
# ─── system/repl.rb ──────────────────────────────────────────────────────────
# REPL for brain-portfolio-forever.
# Usage: ruby system/repl.rb
# ─────────────────────────────────────────────────────────────────────────────

require "irb"
require_relative "kernel"

# Load environment and Boot everything!
SystemDSL.load_env!
SystemDSL.load_all!

# Helper for the REPL
def registry
  SystemDSL.registry
end

def find(id)
  registry.metadata[id]
end

def what_uses(id)
  registry.metadata.select { |k, v| v[:depends_on] && v[:depends_on].include?(id) }.keys
end

# NASA-style silent return
class MissionControl
  def inspect; ""; end
end

$control = MissionControl.new

# NLP Query Helper
def q(prompt)
  puts "\n[MISSION CONTROL] INQUIRY: #{prompt}"
  puts "[SYSTEM STATUS]   THINKING..."
  puts "--------------------------------------------------------------------------------"
  
  response = SystemDSL::NIMClient.query(prompt) do |delta|
    print delta
    $stdout.flush
  end
  
  puts "\n--------------------------------------------------------------------------------"
  puts "[SYSTEM STATUS]   READOUT COMPLETE."
  $control
end

# Help Helper
def help
  puts "\n[MISSION CONTROL] COMMAND LIST"
  puts "  q \"prompt\"    Chat with the Brain (via NIM)"
  puts "  find(:id)     Get metadata for a specific component"
  puts "  what_uses(:id) Find dependencies"
  puts "  registry      Access the raw system registry"
  puts "  audit         Run the system integrity check"
  puts "  exit          Power down the Brain"
  puts "--------------------------------------------------------------------------------"
  $control
end

def audit
  puts JSON.pretty_generate(SystemDSL::Audit.run!)
  $control
end

puts "\n[MISSION CONTROL] BRAIN ONLINE"
puts "Type 'help' for commands, 'exit' to quit."
puts "--------------------------------------------------------------------------------"

ARGV.clear # Clear ARGV so IRB doesn't try to process repl.rb
IRB.start
