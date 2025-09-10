class TasksController < ApplicationController
  before_action :set_task, only: %i[ show edit update destroy show_line move_to_column]

  def index
    @columns = Column.includes(:tasks).order(:id)
  end

  def show
  end

  def show_line
    render partial: "tasks/task_row", locals: { task: @task }
  end  

  def new
    @task = Task.new(column_id: params[:task][:column_id])
  end

  def edit
  end

  def create
    @task = Task.new(task_params)

    respond_to do |format|
      if @task.save
        format.html { redirect_to @task, notice: "Task was successfully created." }
        format.turbo_stream { head :no_content }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @task.update(task_params)
        format.html { redirect_to @task, notice: "Task was successfully updated.", status: :see_other }
        format.turbo_stream { head :no_content }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    respond_to do |format|
      if @task.comments.exists? || @task.votes.exists?
        @task.update(archived: true)
        format.html { redirect_to tasks_path, notice: "タスクをアーカイブしました。"}
        format.turbo_stream { head :no_content }
      else
        @task.destroy
        format.html { redirect_to tasks_path, notice: "タスクを削除しました。"}
        format.turbo_stream { head :no_content }
      end
    end
  end

  def move_to_column
    column_id = params.dig(:task, :column_id) || params[:column_id]
    column = Column.find(column_id)

    next_pos = (Task.where(column_id: column.id).maximum(:position) || 0) + 1
    @task.update!(column: column, position: next_pos)

    respond_to do |format|
      format.turbo_stream { head :no_content }
      format.html { redirect_to tasks_path, notice: "カラムを移動しました。" }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_task
      @task = Task.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def task_params
      params.expect(task: [ :title, :description, :assignee, :due_date, :vote_deadline, :position, :column_id, :archived ])
    end
end
