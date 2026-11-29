require "net/http"
require "json"
require "uri"

class WhatsappCloudClient
  DEFAULT_API_VERSION = "v25.0".freeze

  def initialize(
    access_token: ENV["WHATSAPP_ACCESS_TOKEN"],
    phone_number_id: ENV["WHATSAPP_PHONE_NUMBER_ID"],
    api_version: ENV.fetch("WHATSAPP_API_VERSION", DEFAULT_API_VERSION)
  )
    @access_token = access_token.to_s.strip
    @phone_number_id = phone_number_id.to_s.strip
    @api_version = api_version.to_s.strip
  end

  def configured?
    @access_token.present? && @phone_number_id.present?
  end

  def send_text(to:, body:, preview_url: true)
    return log_unconfigured unless configured?

    post_message(
      messaging_product: "whatsapp",
      recipient_type: "individual",
      to: to.to_s.gsub(/\D/, ""),
      type: "text",
      text: {
        preview_url: preview_url,
        body: body.to_s
      }
    )
  end

  def mark_as_read(message_id:)
    return log_unconfigured unless configured?

    post_message(
      messaging_product: "whatsapp",
      status: "read",
      message_id: message_id
    )
  end

  private

  def endpoint_uri
    URI("https://graph.facebook.com/#{@api_version}/#{@phone_number_id}/messages")
  end

  def post_message(payload)
    uri = endpoint_uri
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 5
    http.read_timeout = 10

    request = Net::HTTP::Post.new(uri.request_uri)
    request["Authorization"] = "Bearer #{@access_token}"
    request["Content-Type"] = "application/json"
    request.body = JSON.generate(payload)

    response = http.request(request)
    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.error("[WhatsAppCloudClient] API error #{response.code}: #{response.body}")
    end
    response
  rescue StandardError => e
    Rails.logger.error("[WhatsAppCloudClient] Request failed: #{e.class} - #{e.message}")
    nil
  end

  def log_unconfigured
    Rails.logger.warn("[WhatsAppCloudClient] Skipped API call: WHATSAPP_ACCESS_TOKEN or WHATSAPP_PHONE_NUMBER_ID not set")
    nil
  end
end
