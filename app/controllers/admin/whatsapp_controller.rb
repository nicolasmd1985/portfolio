module Admin
  class WhatsappController < BaseController
    def index
      @conversations = WhatsappMessage.conversations_summary
      @selected_wa_id = params[:wa_id].to_s.gsub(/\D/, "").presence || @conversations.first&.dig(:wa_id)
      @active_conversation = @conversations.find { |c| c[:wa_id] == @selected_wa_id }
      @messages = @selected_wa_id.present? ? WhatsappMessage.for_contact(@selected_wa_id) : []
    end

    # GET /admin/whatsapp/poll — lightweight JSON feed for live real-time UI sync
    def poll
      conversations = WhatsappMessage.conversations_summary
      selected_wa_id = params[:wa_id].to_s.gsub(/\D/, "").presence || conversations.first&.dig(:wa_id)
      messages = selected_wa_id.present? ? WhatsappMessage.for_contact(selected_wa_id) : []

      render json: {
        selected_wa_id: selected_wa_id,
        conversations: conversations.map { |c| serialize_conversation(c) },
        messages: messages.map { |m| serialize_message(m) }
      }
    end

    # POST /admin/whatsapp/reply
    def reply
      wa_id = params[:wa_id].to_s.gsub(/\D/, "")
      body = params[:body].to_s.strip

      if wa_id.blank? || body.blank?
        return respond_to do |format|
          format.json { render json: { ok: false, error: "Phone number and message cannot be blank." }, status: :unprocessable_entity }
          format.html { redirect_to admin_whatsapp_path(wa_id: wa_id), alert: "Phone number and message cannot be blank." }
        end
      end

      client = WhatsappCloudClient.new
      result = client.send_text(to: wa_id, body: body)

      message = WhatsappMessage.create!(
        wa_id: wa_id,
        sender_name: current_admin.name,
        direction: "outbound",
        body: body,
        message_type: "text",
        meta_message_id: result[:message_id],
        status: result[:ok] ? "sent" : "failed",
        error_detail: result[:error]
      )

      respond_to do |format|
        format.json do
          render json: {
            ok: result[:ok],
            error: result[:error],
            message: serialize_message(message)
          }, status: (result[:ok] ? :ok : :unprocessable_entity)
        end
        format.html do
          if result[:ok]
            redirect_to admin_whatsapp_path(wa_id: wa_id), notice: "Message sent to +#{wa_id}."
          else
            redirect_to admin_whatsapp_path(wa_id: wa_id), alert: "Meta API error: #{result[:error]}"
          end
        end
      end
    end

    private

    def serialize_conversation(conv)
      {
        wa_id: conv[:wa_id],
        name: conv[:name],
        window_open: conv[:window_open],
        last_body: conv[:last_message].body,
        last_outbound: conv[:last_message].outbound?,
        last_time: conv[:last_message].created_at.strftime("%b %d %H:%M"),
        last_id: conv[:last_message].id
      }
    end

    def serialize_message(msg)
      {
        id: msg.id,
        wa_id: msg.wa_id,
        sender_name: msg.sender_name.presence || (msg.outbound? ? current_admin.name : "+#{msg.wa_id}"),
        direction: msg.direction,
        body: msg.body,
        status: msg.status,
        error_detail: msg.error_detail,
        time: msg.created_at.strftime("%b %d, %H:%M")
      }
    end
  end
end
