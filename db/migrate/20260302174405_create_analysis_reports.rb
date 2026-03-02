class CreateAnalysisReports < ActiveRecord::Migration[8.1]
  def change
    create_table :analysis_reports do |t|
      t.references :research_query, null: false, foreign_key: true
      t.string :report_type, null: false
      t.text :content
      t.jsonb :data

      t.timestamps
    end
  end
end
