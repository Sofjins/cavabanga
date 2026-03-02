class CreateDiscoveredGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :discovered_groups do |t|
      t.references :research_query, null: false, foreign_key: true
      t.bigint :vox_group_id, null: false
      t.string :name
      t.text :description
      t.integer :member_count
      t.string :group_type
      t.jsonb :metadata
      t.float :growth_score
      t.float :engagement_score

      t.timestamps
    end

    add_index :discovered_groups, :vox_group_id
  end
end
