class Student < ApplicationRecord
  has_many :race_entries, dependent: :destroy
  has_many :races, through: :race_entries

  validates :first_name, presence: true
  validates :last_name, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end
end
