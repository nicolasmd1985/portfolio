require "uri"

module ApplicationHelper
  DEFAULT_BOOKING_URL = "https://cal.com/nicolas-mahecha-zu76mw/15min".freeze
  DEFAULT_WHATSAPP_NUMBER = "19043850725".freeze

  def booking_url
    ENV["BOOKING_URL"].presence || DEFAULT_BOOKING_URL
  end

  def booking_embed_url
    uri = URI.parse(booking_url)
    params = URI.decode_www_form(uri.query.to_s).to_h

    if uri.host.to_s.include?("calendly.com")
      params["hide_gdpr_banner"] ||= "1"
      params["background_color"] ||= "111827"
      params["text_color"] ||= "f9fafb"
      params["primary_color"] ||= "14b8a6"
    elsif uri.host.to_s.include?("cal.com")
      params["embed"] ||= "true"
      params["theme"] ||= "dark"
      params["layout"] ||= "month_view"
    end

    uri.query = URI.encode_www_form(params) if params.any?
    uri.to_s
  rescue URI::InvalidURIError
    booking_url
  end

  def whatsapp_business_number
    ENV["WHATSAPP_BUSINESS_NUMBER"].presence&.gsub(/\D/, "") || DEFAULT_WHATSAPP_NUMBER
  end

  def whatsapp_chat_url
    prefill = I18n.t("contact.b2b_channels.whatsapp_prefill")
    "https://wa.me/#{whatsapp_business_number}?text=#{ERB::Util.url_encode(prefill)}"
  end
end
