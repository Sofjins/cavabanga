class ChangeVoxMessageIdToString < ActiveRecord::Migration[8.1]
  def up
    change_column :messages, :vox_message_id, :string, null: false
  end

  def down
    change_column :messages, :vox_message_id, :bigint, null: false
  end
end
