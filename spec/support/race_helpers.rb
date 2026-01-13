module RaceHelpers
  def create_race_with_entries(name:, students:, state: :pending)
    race = Race.create!(
      name: name,
      race_entries_attributes: students.each_with_index.map do |student, index|
        { lane: index + 1, student_id: student.id }
      end
    )
    
    case state
    when :ready
      race.make_ready!
    when :finished
      race.race_entries.each_with_index { |e, i| e.update!(place: i + 1) }
      race.update!(state: :finished)
    end
    
    race
  end
end

RSpec.configure do |config|
  config.include RaceHelpers, type: :system
  config.include RaceHelpers, type: :model
  config.include RaceHelpers, type: :request
end
