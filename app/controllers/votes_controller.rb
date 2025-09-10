class VotesController < ApplicationController

  def create
    existing_vote = Vote.find_by(task_id: vote_params[:task_id], device_id: vote_params[:device_id])
    respond_to do |format|
      if existing_vote
        format.html { redirect_to task_path(existing_vote.task), alert: "このタスクはすでに投票済みです。"}
        format.turbo_stream { render "alert", locals: { vote: existing_vote } }
      else
        @vote = Vote.new(vote_params)
        if @vote.save
          format.html { redirect_to task_path(@vote.task), notice: "投票が完了しました。"}
          format.turbo_stream { head :no_content }
          Turbo::StreamsChannel.broadcast_update_to(
              "task_ranking",
              target: "task-ranking",
              partial: "tasks/ranking"
          )
        else
          format.html { redirect_to task_path(@vote.task), alert: "投票に失敗しました。"}
        end
      end
    end
  end

  private

    def vote_params
      params.expect(vote: [ :value, :user_name, :device_id, :task_id ])
    end
end
