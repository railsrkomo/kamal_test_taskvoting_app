class CommentsController < ApplicationController
  before_action :set_comment, only: %i[ destroy show ]

  def show
    render :show, layout: false
  end

  def create
    @comment = Comment.new(comment_params)

    respond_to do |format|
      if @comment.save
        format.html { redirect_to task_path(@comment.task), notice: "コメント投稿しました" }
        format.turbo_stream { head :no_content }
      else
        format.html { redirect_to task_path(@comment.task), alert: "コメント投稿に失敗しました。"}
      end
    end
  end

  def destroy
    respond_to do |format|
      if @comment.uuid.present? && @comment.uuid == cookies[:comment_uuid]
        @comment.destroy
        format.html { redirect_to task_path(@comment.task), notice: "コメントを削除しました。"}
        format.turbo_stream { head :no_content }
      else
        format.html { redirect_to task_path(@comment.task), alert: "このコメントは削除できません。"}
      end
    end
  end

  private
    def set_comment
      @comment = Comment.find(params.expect(:id))
    end

    def comment_params
      params.expect(comment: [ :content, :user_name, :uuid, :task_id ])
    end
end
