namespace :tunnel do
  desc "Start ngrok tunnel and configure Rails to accept connections"
  task :start do
    require "net/http"
    require "json"

    port = ENV.fetch("PORT", 3000)

    puts "🚇 Starting ngrok tunnel on port #{port}..."

    # Start ngrok in the background
    pid = spawn("ngrok http #{port} --log=stdout > log/ngrok.log 2>&1")
    Process.detach(pid)

    # Store the PID so we can kill it later
    File.write("tmp/pids/ngrok.pid", pid)

    # Wait for ngrok to start
    sleep 2

    # Get the tunnel URL from ngrok's API
    max_attempts = 10
    tunnel_url = nil

    max_attempts.times do |attempt|
      begin
        response = Net::HTTP.get(URI("http://localhost:4040/api/tunnels"))
        data = JSON.parse(response)

        tunnel = data["tunnels"]&.find { |t| t["proto"] == "https" }
        if tunnel
          tunnel_url = tunnel["public_url"]
          break
        end
      rescue Errno::ECONNREFUSED
        puts "⏳ Waiting for ngrok to start... (#{attempt + 1}/#{max_attempts})"
        sleep 1
      end
    end

    if tunnel_url
      # Extract the host from the URL
      host = URI(tunnel_url).host

      # Write to a file that Rails can read
      File.write(".ngrok_host", host)

      puts "✅ Tunnel started!"
      puts "🌐 Public URL: #{tunnel_url}"
      puts "📋 Host configured: #{host}"
      puts ""
      puts "Share this URL with your friend: #{tunnel_url}"
      puts ""
      puts "To stop the tunnel: rake tunnel:stop"
    else
      puts "❌ Failed to get tunnel URL. Check log/ngrok.log for details."
      exit 1
    end
  end

  desc "Stop ngrok tunnel"
  task :stop do
    pid_file = "tmp/pids/ngrok.pid"

    if File.exist?(pid_file)
      pid = File.read(pid_file).to_i

      begin
        Process.kill("TERM", pid)
        File.delete(pid_file)
        File.delete(".ngrok_host") if File.exist?(".ngrok_host")
        puts "✅ Ngrok tunnel stopped"
      rescue Errno::ESRCH
        puts "⚠️  Ngrok process not found (already stopped?)"
        File.delete(pid_file)
      end
    else
      puts "⚠️  No ngrok PID file found"
    end
  end

  desc "Show current tunnel status"
  task :status do
    begin
      response = Net::HTTP.get(URI("http://localhost:4040/api/tunnels"))
      data = JSON.parse(response)

      tunnels = data["tunnels"]
      if tunnels&.any?
        puts "🟢 Ngrok is running:"
        tunnels.each do |tunnel|
          puts "  #{tunnel['proto']}: #{tunnel['public_url']} -> #{tunnel['config']['addr']}"
        end
      else
        puts "🟡 Ngrok is running but no tunnels found"
      end
    rescue Errno::ECONNREFUSED
      puts "🔴 Ngrok is not running"
    rescue => e
      puts "❌ Error checking status: #{e.message}"
    end
  end
end
