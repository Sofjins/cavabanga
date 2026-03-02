class CreateMemberProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :member_profiles do |t|
      t.bigint :vox_user_id, null: false
      t.jsonb :demographics
      t.jsonb :interests
      t.jsonb :beliefs
      t.boolean :is_bot, default: false
      t.jsonb :activity_hourly
      t.jsonb :activity_weekly
      t.datetime :first_message_date
      t.datetime :registration_date

      t.timestamps
    end

    add_index :member_profiles, :vox_user_id, unique: true
  end
end
