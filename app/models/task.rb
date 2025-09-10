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
    if saved_change_to_column_id?
      old_id, _new_id = saved_change_to_column_id
      if old_id
        if (old_col = Column.find_by(id: old_id))
          # 元のカラムのリストからこのタスク行を消す
          broadcast_remove_to([old_col, :task], target: dom_id(self, :show))
        end
      end
      # 新しいカラムのリスト末尾へ差し込む（既存の after_create と同じ断片を使う）
      broadcast_append_to(
        [self.column, :task],
        target: dom_id(self.column, :tasks),
        partial: "tasks/task_row",
        locals: { task: self }
      )
    else
      broadcast_replace_to(
        [self.column, :show_task],
        target: dom_id(self, :show),
        partial: "tasks/task_row",
        locals: { task: self }
      )
    end
  }
  # データ削除完了時のブロードキャスト設定
  after_destroy_commit -> {
    broadcast_remove_to(
      [self.column, :show_task],
      target: dom_id(self, :show)
    )
  }

  # def vote_open?
  #   vote_deadline.nil? || vote_deadline.future?
  # end

  # def vote_remaining_seconds
  #   vote_deadline ? [vote_deadline - Time.current, 0].max.to_i : nil
  # end
end
