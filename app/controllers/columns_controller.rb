class ColumnsController < ApplicationController
  before_action :set_column, only: %i[ show edit update destroy reorder ]

  def index
    @columns = Column.all
  end

  def show
  end

  def new
    @column = Column.new
  end

  def edit
  end

  def create
    @column = Column.new(column_params)

    respond_to do |format|
      if @column.save
        format.html { redirect_to @column, notice: "Column was successfully created." }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @column.update(column_params)
        format.html { redirect_to @column, notice: "Column was successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @column.destroy!

    respond_to do |format|
      format.html { redirect_to columns_path, notice: "Column was successfully destroyed.", status: :see_other }
    end
  end

  def reorder
    ordered_ids = Array(params[:ordered_ids]).map(&:to_i)

    ActiveRecord::Base.transaction do
      ordered_ids.each_with_index do |task_id, idx|
        Task.where(id: task_id, column_id: @column.id).update_all(position: idx + 1)
      end
    end

    # ULの内側だけ更新（data-controller 等は維持）
    Turbo::StreamsChannel.broadcast_update_to(
      [@column, :task],
      target: view_context.dom_id(@column, :tasks),
      partial: "tasks/tasks_ul",
      locals: { column: @column }
    )

    head :no_content
  end

  private
    def set_column
      @column = Column.find(params.expect(:id))
    end

    def column_params
      params.expect(column: [ :name ])
    end
end
