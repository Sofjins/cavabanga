class CreateResearchQueries < ActiveRecord::Migration[8.1]
  def change
    create_table :research_queries do |t|
      t.text :topic, null: false
      t.integer :status, default: 0, null: false
      t.jsonb :query_params
      t.jsonb :results_summary
      t.datetime :completed_at

      t.timestamps
    end
  end
end
