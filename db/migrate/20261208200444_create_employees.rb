class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :employee_type
      t.string :tech_stack
      t.string :experience
      t.string :location
      t.string :vendor_name

      t.timestamps
    end

    add_index :employees, :email, unique: true
    add_index :employees, :experience
    add_index :employees, :location
    add_index :employees, :vendor_name
    add_index :employees, :tech_stack
  end
end
