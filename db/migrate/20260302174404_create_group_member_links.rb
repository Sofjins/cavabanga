class CreateGroupMemberLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :group_member_links do |t|
      t.references :discovered_group, null: false, foreign_key: true
      t.references :member_profile, null: false, foreign_key: true
      t.datetime :first_seen_at
      t.string :engagement_level

      t.timestamps
    end

    add_index :group_member_links, [ :discovered_group_id, :member_profile_id ],
              unique: true, name: "idx_group_member_unique"
  end
end
