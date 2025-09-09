class Comment < ApplicationRecord
  include ActionView::RecordIdentifier
  belongs_to :task

  validates :content, presence: true

  # データ登録完了時のブロードキャスト設定
  after_create_commit  -> {
    broadcast_append_to(
      [self.task, :comment],
      target: dom_id(self.task, :comments),
      partial: "comments/comment_frame",
      locals: { comment: self }
    )
  }

  # データ削除完了時のブロードキャスト設定
  after_destroy_commit -> {
    broadcast_remove_to(
      [self.task, :comment],
      target: dom_id(self)
    )
  }
end
