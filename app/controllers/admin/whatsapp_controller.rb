module Admin
  class WhatsappController < ApplicationController
    before_action :set_noindex_header
    before_action :authenticate_admin!

    def index
      @conversations = WhatsappMessage.conversations_summary
      @selected_wa_id = params[:wa_id].to_s.gsub(/\D/, "").presence || @conversations.first&.dig(:wa_id)
      @active_conversation = @conversations.find { |c| c[:wa_id] == @selected_wa_id }
      @messages = @selected_wa_id.present? ? WhatsappMessage.for_contact(@selected_wa_id) : []
    end

    def reply
      wa_id = params[:wa_id].to_s.gsub(/\D/, "")
      body = params[:body].to_s.strip

      if wa_id.blank? || body.blank?
        return redirect_to admin_whatsapp_path(wa_id: wa_id), alert: "Phone number and message cannot be blank."
      end

      client = WhatsappCloudClient.new
      result = client.send_text(to: wa_id, body: body)

      if result[:ok]
        WhatsappMessage.create!(
          wa_id: wa_id,
          sender_name: "Nicolas",
          direction: "outbound",
          body: body,
          message_type: "text",
          meta_message_id: result[:message_id],
          status: "sent"
        )
        redirect_to admin_whatsapp_path(wa_id: wa_id), notice: "Message sent to +#{wa_id}."
      else
        WhatsappMessage.create!(
          wa_id: wa_id,
          sender_name: "Nicolas",
          direction: "outbound",
          body: body,
          message_type: "text",
          status: "failed",
          error_detail: result[:error]
        )
        redirect_to admin_whatsapp_path(wa_id: wa_id), alert: "Meta API error: #{result[:error]}"
      end
    end

    private

    def set_noindex_header
      response.set_header("X-Robots-Tag", "noindex, nofollow")
    end

    def authenticate_admin!
      expected_user = ENV.fetch("ADMIN_USERNAME", "nicolas").to_s
      expected_pass = ENV["ADMIN_PASSWORD"].to_s

      if expected_pass.blank?
        render plain: "Admin inbox disabled: ADMIN_PASSWORD is not configured.", status: :service_unavailable
        return
      end

      authenticate_or_request_with_http_basic("Nicolas Mahecha — Private WhatsApp Inbox") do |username, password|
        user_ok = username.bytesize == expected_user.bytesize &&
                  ActiveSupport::SecurityUtils.secure_compare(username, expected_user)
        pass_ok = password.bytesize == expected_pass.bytesize &&
                  ActiveSupport::SecurityUtils.secure_compare(password, expected_pass)
        user_ok && pass_ok
      end
    end
  end
end
