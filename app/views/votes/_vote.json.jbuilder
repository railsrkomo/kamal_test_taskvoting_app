json.extract! vote, :id, :value, :user_name, :device_id, :task_id, :created_at, :updated_at
json.url vote_url(vote, format: :json)
