["ToDo（すべきこと）", "Doing（実行中）", "Done（完了）"].each do |task_name|
  Column.find_or_create_by!(name: task_name)
end