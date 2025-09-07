class CreateVotes < ActiveRecord::Migration[8.0]
  def change
    create_table :votes do |t|
      t.integer :value
      t.string :user_name
      t.string :device_id
      t.references :task, null: false, foreign_key: true

      t.timestamps
    end
  end
end
