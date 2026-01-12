class RaceEntry < ApplicationRecord
  belongs_to :race
  belongs_to :student

  validates :lane, presence: true, numericality: { greater_than: 0 }
  validates :lane, uniqueness: { scope: :race_id, message: "is already taken in this race" }
  validates :student_id, uniqueness: { scope: :race_id, message: "is already in this race" }
  validates :place, numericality: { greater_than: 0 }, allow_nil: true

  scope :ordered_by_lane, -> { order(:lane) }
  scope :ordered_by_place, -> { order(:place) }
end
