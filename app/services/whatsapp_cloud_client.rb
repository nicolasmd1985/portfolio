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
    return { ok: false, error: "WhatsApp Cloud API credentials not configured" } unless configured?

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
    return { ok: false, error: "WhatsApp Cloud API credentials not configured" } unless configured?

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
    parsed = parse_json(response.body)

    if response.is_a?(Net::HTTPSuccess)
      {
        ok: true,
        status: response.code.to_i,
        message_id: parsed.dig("messages", 0, "id"),
        raw: parsed
      }
    else
      err_msg = parsed.dig("error", "message") || response.body.to_s.truncate(200)
      Rails.logger.error("[WhatsAppCloudClient] API error #{response.code}: #{response.body}")
      { ok: false, status: response.code.to_i, error: err_msg, raw: parsed }
    end
  rescue StandardError => e
    Rails.logger.error("[WhatsAppCloudClient] Request failed: #{e.class} - #{e.message}")
    { ok: false, error: "#{e.class}: #{e.message}" }
  end

  def parse_json(raw)
    JSON.parse(raw.to_s)
  rescue JSON::ParserError
    {}
  end
end
