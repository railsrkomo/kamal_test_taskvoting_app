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
end
