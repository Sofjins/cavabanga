class CreateReactions < ActiveRecord::Migration[8.1]
  def change
    create_table :reactions do |t|
      t.references :message, null: false, foreign_key: true
      t.string :emoji, null: false
      t.integer :count, default: 0
      t.jsonb :time_series
      t.datetime :first_reaction_at
      t.datetime :peak_reaction_at

      t.timestamps
    end
  end
end
