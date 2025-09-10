class AddVoteDeadlineToTasks < ActiveRecord::Migration[8.0]
  def change
    add_column :tasks, :vote_deadline, :datetime
  end
end
