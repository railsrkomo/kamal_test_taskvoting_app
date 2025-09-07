class VotesController < ApplicationController

  def create
    existing_vote = Vote.find_by(task_id: vote_params[:task_id], device_id: vote_params[:device_id])
    if existing_vote
      redirect_to task_path(existing_vote.task), alert: "このタスクにはすでに投票済みです。"
    else
      @vote = Vote.new(vote_params)
      if @vote.save
        redirect_to task_path(@vote.task), notice: "投票が完了しました。"
      else
        redirect_to task_path(@vote.task), alert: "投票に失敗しました。"
      end
    end
  end

  private

    def vote_params
      params.expect(vote: [ :value, :user_name, :device_id, :task_id ])
    end
end
