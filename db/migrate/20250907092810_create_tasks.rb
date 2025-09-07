class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.string :title
      t.text :description
      t.string :assignee
      t.date :due_date
      t.integer :position
      t.references :column, null: false, foreign_key: true
      t.boolean :archived, default: false

      t.timestamps
    end
  end
end
