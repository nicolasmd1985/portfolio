require "openssl"

module Webhooks
  class WhatsappController < ActionController::API
    SPANISH_HINT_REGEX = /[áéíóúñ¿¡]|\b(hola|buenos|buenas|consulta|proyecto|cotizaci[oó]n|precio|servicio|servicios|necesito|quiero|informaci[oó]n|ayuda|gracias)\b/i

    # GET /webhooks/whatsapp — Meta Webhook Verification Handshake
    def verify
      expected_token = ENV["WHATSAPP_VERIFY_TOKEN"].to_s
      mode = params["hub.mode"].to_s
      token = params["hub.verify_token"].to_s
      challenge = params["hub.challenge"].to_s

      if mode == "subscribe" && expected_token.present? &&
         token.bytesize == expected_token.bytesize &&
         ActiveSupport::SecurityUtils.secure_compare(token, expected_token)
        render plain: challenge, status: :ok
      else
        Rails.logger.warn("[WhatsAppWebhook] Verification failed (mode=#{mode})")
        head :forbidden
      end
    end

    # POST /webhooks/whatsapp — Incoming WhatsApp Cloud API Events
    def receive
      raw_body = request.raw_post.to_s
      unless valid_signature?(raw_body)
        Rails.logger.warn("[WhatsAppWebhook] Invalid X-Hub-Signature-256")
        return head :unauthorized
      end

      payload = JSON.parse(raw_body)
      process_entries(payload["entry"] || [])
      head :ok
    rescue JSON::ParserError => e
      Rails.logger.error("[WhatsAppWebhook] Invalid JSON: #{e.message}")
      head :bad_request
    end

    private

    def valid_signature?(raw_body)
      app_secret = ENV["WHATSAPP_APP_SECRET"].to_s
      return true if app_secret.blank? && !Rails.env.production?
      return false if app_secret.blank?

      header = request.headers["X-Hub-Signature-256"].to_s
      return false unless header.start_with?("sha256=")

      provided_sig = header.delete_prefix("sha256=")
      expected_sig = OpenSSL::HMAC.hexdigest("SHA256", app_secret, raw_body)
      provided_sig.bytesize == expected_sig.bytesize &&
        ActiveSupport::SecurityUtils.secure_compare(provided_sig, expected_sig)
    end

    def process_entries(entries)
      client = WhatsappCloudClient.new

      entries.each do |entry|
        (entry["changes"] || []).each do |change|
          value = change["value"] || {}
          contacts_by_wa_id = index_contacts(value["contacts"] || [])

          (value["messages"] || []).each do |msg|
            handle_message(msg, contacts_by_wa_id, client)
          end

          (value["statuses"] || []).each do |st|
            log_delivery_status(st)
          end
        end
      end
    end

    def log_delivery_status(st)
      status = st["status"].to_s
      recipient = st["recipient_id"].to_s
      meta_id = st["id"].to_s
      error_json = status == "failed" ? st["errors"].to_json : nil

      if status == "failed"
        Rails.logger.error("[WhatsAppWebhook] Delivery FAILED to #{recipient}: #{error_json}")
      else
        Rails.logger.info("[WhatsAppWebhook] Status #{status} for #{recipient} (id=#{meta_id})")
      end

      return if meta_id.blank?

      if (record = WhatsappMessage.find_by(meta_message_id: meta_id))
        record.update(status: status, error_detail: error_json.presence || record.error_detail)
      end
    end

    def index_contacts(contacts)
      contacts.each_with_object({}) do |contact, acc|
        wa_id = contact["wa_id"].to_s
        acc[wa_id] = contact.dig("profile", "name").presence || "WhatsApp Contact"
      end
    end

    def handle_message(msg, contacts_by_wa_id, client)
      message_id = msg["id"].to_s
      from = msg["from"].to_s
      return if message_id.blank? || from.blank?

      # Prevent duplicate processing on Meta retries (DB + cache)
      cache_key = "whatsapp_webhook:msg:#{message_id}"
      return if Rails.cache.exist?(cache_key) || WhatsappMessage.exists?(meta_message_id: message_id)
      Rails.cache.write(cache_key, true, expires_in: 10.minutes)

      sender_name = contacts_by_wa_id[from] || "WhatsApp Contact"
      text_body = extract_message_text(msg)

      WhatsappMessage.create!(
        wa_id: from,
        sender_name: sender_name,
        direction: "inbound",
        body: text_body,
        message_type: msg["type"].to_s.presence || "text",
        meta_message_id: message_id,
        status: "received"
      )

      Rails.logger.info("[WhatsAppWebhook] Received #{msg['type']} from #{from} (#{sender_name}): #{text_body.truncate(120)}")

      # Mark incoming message as read
      client.mark_as_read(message_id: message_id)

      # Send instant bilingual auto-reply with direct booking link (rate-limited per sender to 1 per 15 min)
      reply_cache_key = "whatsapp_webhook:autoreply:#{from}"
      unless Rails.cache.exist?(reply_cache_key)
        reply_body = build_auto_reply(sender_name, text_body)
        result = client.send_text(to: from, body: reply_body)
        WhatsappMessage.create!(
          wa_id: from,
          sender_name: "Nicolas (Auto)",
          direction: "outbound",
          body: reply_body,
          message_type: "text",
          meta_message_id: result[:message_id],
          status: result[:ok] ? "sent" : "failed",
          error_detail: result[:error]
        )
        Rails.cache.write(reply_cache_key, true, expires_in: 15.minutes)
      end

      # Forward lead notification to Nicolas via email
      ContactMailer.whatsapp_lead_email(
        from: from,
        sender_name: sender_name,
        message_body: text_body,
        message_type: msg["type"].to_s
      ).deliver_later
    rescue ActiveRecord::RecordNotUnique
      Rails.logger.info("[WhatsAppWebhook] Duplicate message_id ignored: #{message_id}")
    end

    def extract_message_text(msg)
      case msg["type"]
      when "text"
        msg.dig("text", "body").to_s
      when "button"
        msg.dig("button", "text").to_s
      when "interactive"
        msg.dig("interactive", "button_reply", "title") ||
          msg.dig("interactive", "list_reply", "title") ||
          "[Interactive reply]"
      else
        "[#{msg['type'] || 'media'} message]"
      end
    end

    def build_auto_reply(sender_name, text_body)
      booking_link = ENV["BOOKING_URL"].presence || "https://nicolasmahecha.com/en/contact#calendly"
      first_name = sender_name.to_s.split.first

      if text_body.match?(SPANISH_HINT_REGEX)
        greeting = first_name.present? && first_name != "WhatsApp" ? "Hola #{first_name}," : "Hola,"
        "#{greeting} gracias por escribir a Nicolas Mahecha (SCADA Ignition 8.3, IoT / Baja Tensión y Desarrollo Full-Stack). " \
          "Recibí tu mensaje y te responderé personalmente muy pronto.\n\n" \
          "Si deseas agendar una consulta técnica gratuita de 15 min de inmediato:\n#{booking_link}"
      else
        greeting = first_name.present? && first_name != "WhatsApp" ? "Hi #{first_name}," : "Hi,"
        "#{greeting} thanks for reaching out to Nicolas Mahecha (Ignition 8.3 SCADA, Low-Voltage/IoT & Full-Stack Engineering). " \
          "I received your message and will reply shortly.\n\n" \
          "Want to book a free 15-min technical consultation right away?\n#{booking_link}"
      end
    end
  end
end
