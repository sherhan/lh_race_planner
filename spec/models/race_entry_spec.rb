require 'rails_helper'

RSpec.describe RaceEntry, type: :model do
  let(:student1) { Student.create!(first_name: 'Felipe', last_name: 'Toledo') }
  let(:student2) { Student.create!(first_name: 'Italo', last_name: 'Ferreira') }
  let(:student3) { Student.create!(first_name: 'Yago', last_name: 'Dora') }

  let(:race) { create_race_with_entries(name: 'Sprint 100m', students: [student1, student2]) }

  describe 'validations' do
    describe 'lane' do
      it 'requires a lane' do
        entry = RaceEntry.new(race: race, student: student3, lane: nil)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("can't be blank")
      end

      it 'requires lane to be greater than 0' do
        entry = RaceEntry.new(race: race, student: student3, lane: 0)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("must be greater than 0")
      end

      it 'requires lane to be a number' do
        entry = RaceEntry.new(race: race, student: student3, lane: -1)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("must be greater than 0")
      end

      it 'requires different students not to be assigned to the same lane', :system_criteria do
        student1_lane = race.race_entries.find_by(student: student1).lane
        entry = RaceEntry.new(race: race, student: student3, lane: student1_lane)
        expect(entry).not_to be_valid
        expect(entry.errors[:lane]).to include("is already taken in this race")
      end

      it 'allows same lane in different races' do
        race2 = create_race_with_entries(name: 'Sprint 200m', students: [student1, student2])

        race1_lanes = race.race_entries.pluck(:lane)
        race2_lanes = race2.race_entries.pluck(:lane)

        expect(race1_lanes).to eq(race2_lanes)
      end
    end

    describe 'student' do
      it 'requires the same student cannot be assigned to more than one lane in the same race', :system_criteria do
        # student1 is already in race1 at lane 1
        entry = RaceEntry.new(race: race, student: student1, lane: 3)
        expect(entry).not_to be_valid
        expect(entry.errors[:student_id]).to include("is already in this race")
      end

      it 'allows same student in different races' do
        # students 1 & 2 are already in race1 at lane 1 & 2
        race2 = create_race_with_entries(name: 'Sprint 200m', students: [student1, student2])
        expect(race2.race_entries.first).to be_valid
        expect(race2.race_entries.last).to be_valid
      end
    end

    describe 'place' do
      it 'allows nil place' do
        entry = RaceEntry.new(race: race, student: student3, lane: 3, place: nil)
        expect(entry).to be_valid
      end

      it 'requires place to be greater than 0 when present' do
        entry = RaceEntry.new(race: race, student: student3, lane: 3, place: 0)
        expect(entry).not_to be_valid
        expect(entry.errors[:place]).to include("must be greater than 0")
      end

      it 'accepts valid place numbers' do
        entry = RaceEntry.new(race: race, student: student3, lane: 3, place: 1)
        expect(entry).to be_valid
      end
    end
  end

  describe 'scopes' do
    before do
      @entry1 = race.race_entries.find_by(student: student1)
      @entry2 = race.race_entries.find_by(student: student2)
      @entry1.update!(place: 2)
      @entry2.update!(place: 1)
    end

    describe '.ordered_by_lane' do
      it 'returns entries ordered by lane number' do
        entries = race.race_entries.ordered_by_lane
        expect(entries.first).to eq(@entry1) # lane 1
        expect(entries.last).to eq(@entry2)  # lane 2
      end
    end

    describe '.ordered_by_place' do
      it 'returns entries ordered by place' do
        entries = race.race_entries.ordered_by_place
        expect(entries.first).to eq(@entry2) # place 1
        expect(entries.last).to eq(@entry1)  # place 2
      end
    end
  end
end
