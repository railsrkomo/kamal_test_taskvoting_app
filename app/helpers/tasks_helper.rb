module TasksHelper
  def vote_deadline_status(task, now: Time.current)
    return [:none, "締切未設定"] unless task.vote_deadline
    remaining = task.vote_deadline - now
    return [:closed,   "締切終了"]     if remaining <= 0
    return [:imminent, "まもなく締切"] if remaining <= 1.hour
    return [:soon,     "締切間近"]     if remaining <= 24.hours
    [:open, "受付中"]
  end

  def vote_badge_class(status)
    { none: "badge badge-gray",
      open: "badge badge-sky",
      soon: "badge badge-amber",
      imminent: "badge badge-amber",
      closed: "badge badge-rose" }[status] || "badge badge-gray"
  end

  def vote_deadline_abs(task, format: "%Y/%m/%d %H:%M")
    task.vote_deadline&.in_time_zone&.strftime(format) || "未設定"
  end

    def vote_deadline_abs(task, format: "%Y/%m/%d %H:%M")
    task.vote_deadline&.in_time_zone&.strftime(format) || "未設定"
  end

  def rank_with_ties(items)
    sorted = items.sort_by { |h| -h[:metric].to_f }
    prev_val  = nil
    prev_rank = 0
    sorted.each_with_index.map do |h, idx|
      rank = (h[:metric] == prev_val) ? prev_rank : (idx + 1)
      prev_val  = h[:metric]
      prev_rank = rank
      { rank: rank, task: h[:task], metric: h[:metric] }
    end
  end

  def vote_count_for(task)
    task.votes.size
  end

  def vote_average_for(task)
    return 0.0 if task.votes.empty?
    (task.votes.sum(&:value).to_f / task.votes.size).round(2)
  end
end
