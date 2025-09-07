json.extract! task, :id, :title, :description, :assignee, :due_date, :position, :column_id, :archived, :created_at, :updated_at
json.url task_url(task, format: :json)
