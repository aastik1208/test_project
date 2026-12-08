class CreateImports < ActiveRecord::Migration[8.1]
  def change
    create_table :imports do |t|
      t.string :filename
      t.integer :status, default: 0, null: false
      t.integer :total_records, default: 0, null: false
      t.integer :successful_records, default: 0, null: false
      t.integer :duplicate_records, default: 0, null: false
      t.integer :failed_records, default: 0, null: false
      t.datetime :started_at
      t.datetime :completed_at
      t.text :error_message

      t.timestamps
    end
  end
end
