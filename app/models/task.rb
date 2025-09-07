class Task < ApplicationRecord
  belongs_to :column

  has_many :comments, dependent: :destroy
  has_many :votes, dependent: :destroy

  validates :title, :description, :assignee, :due_date, presence: true
end
