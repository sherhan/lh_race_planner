require 'rails_helper'

RSpec.describe RaceEntry, type: :model do
  let(:race) { Race.create!(name: 'Sprint 100m') }
  let(:student) { Student.create!(first_name: 'John', last_name: 'Doe') }
  let(:student2) { Student.create!(first_name: 'Jane', last_name: 'Smith') }

  describe 'validations' do
    describe 'lane' do
      it 'requires a lane' do
        entry = RaceEntry.new(race: race, student: student, lane: nil)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("can't be blank")
      end

      it 'requires lane to be greater than 0' do
        entry = RaceEntry.new(race: race, student: student, lane: 0)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("must be greater than 0")
      end

      it 'requires lane to be a number' do
        entry = RaceEntry.new(race: race, student: student, lane: -1)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("must be greater than 0")
      end

      it 'requires different students not to be assigned to the same lane', :system_criteria do
        RaceEntry.create!(race: race, student: student, lane: 1)
        entry = RaceEntry.new(race: race, student: student2, lane: 1)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("is already taken in this race")
      end

      it 'allows same lane in different races' do
        race2 = Race.create!(name: 'Sprint 200m')
        RaceEntry.create!(race: race, student: student, lane: 1)
        entry = RaceEntry.new(race: race2, student: student, lane: 1)
        expect(entry).to be_valid
      end
    end

    describe 'student' do
      it 'requires the same student cannot be assigned to more than one lane in the same race', :system_criteria do
        RaceEntry.create!(race: race, student: student, lane: 1)
        entry = RaceEntry.new(race: race, student: student, lane: 2)
        expect(entry).not_to be_valid
        expect(entry.errors[:student_id]).to include("is already in this race")
      end

      it 'allows same student in different races' do
        race2 = Race.create!(name: 'Sprint 200m')
        RaceEntry.create!(race: race, student: student, lane: 1)
        entry = RaceEntry.new(race: race2, student: student, lane: 1)
        expect(entry).to be_valid
      end
    end

    describe 'place' do
      it 'allows nil place' do
        entry = RaceEntry.new(race: race, student: student, lane: 1, place: nil)
        expect(entry).to be_valid
      end

      it 'requires place to be greater than 0 when present' do
        entry = RaceEntry.new(race: race, student: student, lane: 1, place: 0)
        expect(entry).not_to be_valid
        expect(entry.errors[:place]).to include("must be greater than 0")
      end

      it 'accepts valid place numbers' do
        entry = RaceEntry.new(race: race, student: student, lane: 1, place: 1)
        expect(entry).to be_valid
      end
    end
  end

  describe 'scopes' do
    before do
      @entry1 = RaceEntry.create!(race: race, student: student, lane: 2, place: 2)
      @entry2 = RaceEntry.create!(race: race, student: student2, lane: 1, place: 1)
    end

    describe '.ordered_by_lane' do
      it 'returns entries ordered by lane number' do
        entries = race.race_entries.ordered_by_lane
        expect(entries.first).to eq(@entry2)
        expect(entries.last).to eq(@entry1)
      end
    end

    describe '.ordered_by_place' do
      it 'returns entries ordered by place' do
        entries = race.race_entries.ordered_by_place
        expect(entries.first).to eq(@entry2)
        expect(entries.last).to eq(@entry1)
      end
    end
  end
end
