class CreateImportErrors < ActiveRecord::Migration[8.1]
  def change
    create_table :import_errors do |t|
      t.references :import, null: false, foreign_key: true
      t.integer :row_number, null: false
      t.string :email
      t.jsonb :employee_data, null: false, default: {}
      t.jsonb :error_messages, null: false, default: {}

      t.timestamps
    end

    add_index :import_errors, [:import_id, :row_number]
  end
end
