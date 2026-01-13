class Race < ApplicationRecord
  has_many :race_entries, dependent: :destroy
  has_many :students, through: :race_entries

  accepts_nested_attributes_for :race_entries, reject_if: proc { |attrs| attrs['student_id'].blank? }

  validates :name, presence: true, uniqueness: true
  validate :minimum_students_for_ready_state
  validate :minimum_students_on_create, on: :create
  validate :no_duplicate_students_on_create, on: :create

  enum :state, { pending: 0, ready: 1, finished: 2 }, default: :pending

  LANES_PER_RACE = 8

  # State transitions: pending -> ready -> finished (forward only)

  def make_pending!
    false # Cannot go backward
  end

  def make_ready!
    return false unless pending?
    return false if race_entries.count < 2

    update!(state: :ready)
    true
  end

  def finish!
    return false unless ready?
    return false unless all_places_recorded?

    update!(state: :finished)
    true
  end

  def all_places_recorded?
    race_entries.where(place: nil).empty?
  end

  def results
    race_entries.where.not(place: nil).ordered_by_place
  end

  def state_name
    self.state.titleize
  end

  def places
    race_entries.map(&:place).compact.sort
  end

  def places_validation_error
    return :invalid_no_gap_sequence unless valid_no_gap_sequence?
    
    # If all places are unique (no ties), but sequence is invalid, it's a gap error
    # If there are ties and sequence is invalid, it's a tie error
    unless valid_tie_sequence?
      return has_ties? ? :invalid_tie_sequence : :invalid_no_gap_sequence
    end
    
    nil
  end

  def valid_places?
    places_validation_error.nil?
  end

  private

  def minimum_students_for_ready_state
    if ready? && race_entries.count < 2
      errors.add(:base, "Race requires at least 2 students to be ready")
    end
  end

  def minimum_students_on_create
    if valid_entries.size < 2
      errors.add(:base, "At least 2 students are required to create a race")
    end
  end

  def no_duplicate_students_on_create
    student_ids = valid_entries.map(&:student_id)
    if student_ids.size != student_ids.uniq.size
      errors.add(:base, "The same student cannot be assigned to more than one lane in the same race")
    end
  end

  def valid_entries
    race_entries.reject { |e| e.student_id.blank? || e.marked_for_destruction? }
  end

  # Check if places are consecutive starting from 1, without gaps
  # Valid: [1,2,3]
  # Invalid: [1,2,4] (gap at 3)
  def valid_no_gap_sequence?
    # All entries must have a place entered
    return false unless places.size == race_entries.size
    
    # Must start from 1
    return false unless places.first == 1
    
    true
  end

  # Create a tally for each place, and check if the next place follows the tie rules
  # Valid: [1,2,3], [1,1,3], [1,2,2,4]
  # Invalid: [1,2,4] (gap at 3)
  def valid_tie_sequence?
    place_counts = places.tally
    expected_next = 1
    
    place_counts.keys.sort.each do |place|
      return false if place != expected_next
      expected_next = place + place_counts[place]
    end
    
    true
  end

  def has_ties?
    places.size != places.uniq.size
  end
end
