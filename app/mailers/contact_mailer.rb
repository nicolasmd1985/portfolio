class ContactMailer < ApplicationMailer
  def contact_email(contact)
    @contact = contact
    mail(
      to: ENV.fetch("CONTACT_NOTIFY_EMAIL", "ordenappweb@gmail.com"),
      subject: "New Contact Form Submission: #{@contact.subject}"
    )
  end

  def whatsapp_lead_email(from:, sender_name:, message_body:, message_type: "text")
    @from = from
    @sender_name = sender_name
    @message_body = message_body
    @message_type = message_type

    mail(
      to: ENV.fetch("CONTACT_NOTIFY_EMAIL", "ordenappweb@gmail.com"),
      subject: "New WhatsApp Business Lead: #{@sender_name} (+#{@from})"
    )
  end
end