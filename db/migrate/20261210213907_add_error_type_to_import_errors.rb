class AddErrorTypeToImportErrors < ActiveRecord::Migration[8.1]
  def change
    add_column :import_errors, :error_type, :string, null: false, default: "validation_error"
    add_index :import_errors, :error_type
  end
end
