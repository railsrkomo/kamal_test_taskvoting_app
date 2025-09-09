class Task < ApplicationRecord
  include ActionView::RecordIdentifier

  belongs_to :column

  has_many :comments, dependent: :destroy
  has_many :votes, dependent: :destroy

  validates :title, :description, :assignee, :due_date, presence: true

  # データ登録完了時のブロードキャスト設定
  after_create_commit  -> {
    broadcast_append_to(
      [self.column, :task],
      target: dom_id(self.column, :tasks),
      partial: "tasks/task_row",
      locals: { task: self }
    )
    broadcast_replace_to(
      [self.column, :new_task],
      target: dom_id(self.column, :new_task),
      partial: "tasks/new_button",
      locals: { column: self.column }
    )
  }
  # データ更新完了時のブロードキャスト設定
  after_update_commit -> {
    broadcast_replace_to(
      [self.column, :show_task],
      target: dom_id(self, :show),
      partial: "tasks/task_row",
      locals: { task: self }
    )
  }
  # データ削除完了時のブロードキャスト設定
  after_destroy_commit -> {
    broadcast_remove_to(
      [self.column, :show_task],
      target: dom_id(self, :show)
    )
  }
end
