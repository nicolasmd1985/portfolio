class WhatsappMessage < ApplicationRecord
  DIRECTIONS = %w[inbound outbound].freeze

  validates :wa_id, presence: true
  validates :direction, inclusion: { in: DIRECTIONS }
  validates :body, presence: true

  scope :chronological, -> { order(created_at: :asc, id: :asc) }
  scope :for_contact, ->(wa_id) { where(wa_id: wa_id.to_s.gsub(/\D/, "")).chronological }
  scope :inbound, -> { where(direction: "inbound") }
  scope :outbound, -> { where(direction: "outbound") }

  def inbound?
    direction == "inbound"
  end

  def outbound?
    direction == "outbound"
  end

  # Returns one summary hash per unique contact ordered by most recent activity
  def self.conversations_summary
    latest_rows = select("DISTINCT ON (wa_id) whatsapp_messages.*")
      .order(Arel.sql("wa_id, created_at DESC, id DESC"))
      .to_a
      .sort_by { |m| [m.created_at, m.id] }
      .reverse

    inbound_times = inbound.group(:wa_id).maximum(:created_at)
    inbound_names = inbound.where.not(sender_name: [nil, "", "WhatsApp Contact"])
      .order(created_at: :desc)
      .pluck(:wa_id, :sender_name)
      .each_with_object({}) { |(wid, name), h| h[wid] ||= name }

    latest_rows.map do |last_msg|
      last_inbound_at = inbound_times[last_msg.wa_id]
      {
        wa_id: last_msg.wa_id,
        name: inbound_names[last_msg.wa_id] || last_msg.sender_name.presence || "+#{last_msg.wa_id}",
        last_message: last_msg,
        last_inbound_at: last_inbound_at,
        window_open: last_inbound_at.present? && last_inbound_at > 24.hours.ago
      }
    end
  end
end
