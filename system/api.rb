# ─── system/api.rb ────────────────────────────────────────────────────────────
# The Mission Control API: Exposing the Ruby Brain to the Web/Svelte.
# ─────────────────────────────────────────────────────────────────────────────

require 'webrick'
require 'json'
require_relative 'kernel'
require_relative 'audit'
require_relative 'history'

# Load Environment from .env.local
SystemDSL.load_env!
SystemDSL.load_all!

class BrainServer < WEBrick::HTTPServlet::AbstractServlet
  def do_GET(request, response)
    case request.path
    when '/api/status', '/status'
      success(response, { status: "Brain Online", sections: SystemDSL.registry.metadata.keys })
    when '/api/audit', '/audit'
      success(response, SystemDSL::Audit.run!)
    when '/api/history', '/history'
      success(response, SystemDSL::History.load)
    when '/api/spec', '/spec'
      success(response, JSON.parse(SystemDSL.registry.to_json))
    else
      error(response, "Not Found: #{request.path}", 404)
    end
  end

  def do_POST(request, response)
    if request.path == '/api/chat' || request.path == '/chat'
      begin
        body = JSON.parse(request.body)
        nlp = body['nlp']
        
        puts "[API] Processing Query: #{nlp}"
        
        # Synchronous query for maximum reliability in WEBrick
        full_response = SystemDSL::NIMClient.query(nlp)
        
        # Save to database (JSON History)
        SystemDSL::History.save(nlp, full_response)
        
        success(response, { response: full_response })
      rescue => e
        puts "[API ERROR] #{e.message}"
        error(response, e.message, 500)
      end
    end
  end

  private

  def success(response, data)
    response.status = 200
    response.content_type = "application/json"
    response.body = data.to_json
  end

  def error(response, msg, code)
    response.status = code
    response.content_type = "application/json"
    response.body = { error: msg }.to_json
  end
end

port = ENV['PORT'] || 8080
server = WEBrick::HTTPServer.new(Port: port, AccessLog: [], Logger: WEBrick::Log.new(nil, 0))
server.mount "/", BrainServer

puts "\n--- MISSION CONTROL BRAIN API ONLINE ON PORT #{port} ---"
trap('INT') { server.shutdown }
server.start
