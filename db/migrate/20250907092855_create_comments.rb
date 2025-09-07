class CreateComments < ActiveRecord::Migration[8.0]
  def change
    create_table :comments do |t|
      t.text :content
      t.string :user_name
      t.string :uuid
      t.references :task, null: false, foreign_key: true

      t.timestamps
    end
  end
end
