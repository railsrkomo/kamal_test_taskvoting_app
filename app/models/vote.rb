class Vote < ApplicationRecord
  include ActionView::RecordIdentifier
  belongs_to :task

  # データ登録完了時のブロードキャスト設定
  after_create_commit  -> {
    broadcast_replace_to(
      [self.task, :vote],
      target: dom_id(self.task, :votes),
      partial: "votes/index",
      locals: { task: self.task }
    )
  }

  def vote_deadline_not_expired
    if task.vote_deadline.present? && task.vote_deadline.past?
      errors.add(:base, "投票期限が過ぎています")
    end
  end
end
