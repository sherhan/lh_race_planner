class Race < ApplicationRecord
  has_many :race_entries, dependent: :destroy
  has_many :students, through: :race_entries

  validates :name, presence: true, uniqueness: true

  enum :state, { pending: 0, ready: 1, finished: 2 }, default: :pending

  # State transitions: pending -> ready -> finished (forward only)

  def make_pending!
    false # Cannot go backward
  end

  def make_ready!
    return false unless pending?

    update!(state: :ready)
    true
  end

  def finish!
    return false unless ready?

    update!(state: :finished)
    true
  end
end
