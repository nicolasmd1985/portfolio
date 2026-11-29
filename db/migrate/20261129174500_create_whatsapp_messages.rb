class CreateWhatsappMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :whatsapp_messages do |t|
      t.string :wa_id, null: false
      t.string :sender_name
      t.string :direction, null: false, default: "inbound"
      t.text :body, null: false
      t.string :message_type, null: false, default: "text"
      t.string :meta_message_id
      t.string :status, null: false, default: "received"
      t.text :error_detail

      t.timestamps
    end

    add_index :whatsapp_messages, :wa_id
    add_index :whatsapp_messages, :created_at
    add_index :whatsapp_messages, :meta_message_id, unique: true, where: "meta_message_id IS NOT NULL"
  end
end
