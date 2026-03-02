class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages do |t|
      t.references :discovered_group, null: false, foreign_key: true
      t.bigint :vox_message_id, null: false
      t.text :content
      t.datetime :posted_at
      t.integer :reaction_count, default: 0
      t.integer :reply_count, default: 0
      t.float :engagement_score, default: 0.0
      t.jsonb :metadata

      t.timestamps
    end

    add_index :messages, :vox_message_id
    add_index :messages, :engagement_score
  end
end
