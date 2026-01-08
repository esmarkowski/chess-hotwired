# Allow ngrok tunnel hosts in development
if Rails.env.development?
  ngrok_host_file = Rails.root.join(".ngrok_host")

  if File.exist?(ngrok_host_file)
    ngrok_host = File.read(ngrok_host_file).strip
    Rails.application.config.hosts << ngrok_host
    Rails.logger.info "🚇 Ngrok host configured: #{ngrok_host}"
  end
end
