require 'rails_helper'

RSpec.describe Race, type: :model do
  let(:student1) { Student.create!(first_name: 'Mick', last_name: 'Fanning') }
  let(:student2) { Student.create!(first_name: 'Gabriel', last_name: 'Medina') }
  let(:student3) { Student.create!(first_name: 'Kelly', last_name: 'Slater') }
  let(:student4) { Student.create!(first_name: 'John', last_name: 'Florence') }

  describe 'constants' do
    it 'has 8 lanes per race' do
      expect(Race::LANES_PER_RACE).to eq(8)
    end
  end

  describe 'validations' do
    it 'requires a name' do
      race = Race.new(name: nil)
      race.race_entries.build(student: student1, lane: 1)
      race.race_entries.build(student: student2, lane: 2)
      expect(race).not_to be_valid
      expect(race.errors[:name]).to include("can't be blank")
    end

    it 'requires a unique name' do
      create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      race = Race.new(name: 'Sprint 100m')
      race.race_entries.build(student: student3, lane: 1)
      race.race_entries.build(student: student4, lane: 2)
      expect(race).not_to be_valid
      expect(race.errors[:name]).to include("has already been taken")
    end

    it 'requires at least 2 students on create' do
      race = Race.new(name: 'Sprint 100m')
      race.race_entries.build(student: student1, lane: 1)
      expect(race).not_to be_valid
      expect(race.errors[:base]).to include("At least 2 students are required to create a race")
    end
  end

  describe 'state enum' do
    it 'defaults to pending' do
      race = Race.new(name: 'Sprint 100m')
      expect(race.state).to eq('pending')
    end

    it 'can be pending' do
      race = Race.new(name: 'Sprint 100m', state: :pending)
      expect(race).to be_pending
    end

    it 'can be ready' do
      race = Race.new(name: 'Sprint 100m', state: :ready)
      expect(race).to be_ready
    end

    it 'can be finished' do
      race = Race.new(name: 'Sprint 100m', state: :finished)
      expect(race).to be_finished
    end

    it 'raises error for invalid state' do
      expect { Race.new(name: 'Sprint 100m', state: :invalid) }.to raise_error(ArgumentError)
    end
  end

  describe 'attributes' do
    it 'has a name' do
      race = Race.new(name: 'Sprint 100m')
      expect(race.name).to eq('Sprint 100m')
    end
  end

  describe '#state_name' do
    it 'returns titleized pending state' do
      race = Race.new(name: 'Sprint 100m', state: :pending)
      expect(race.state_name).to eq('Pending')
    end

    it 'returns titleized ready state' do
      race = Race.new(name: 'Sprint 100m', state: :ready)
      expect(race.state_name).to eq('Ready')
    end

    it 'returns titleized finished state' do
      race = Race.new(name: 'Sprint 100m', state: :finished)
      expect(race.state_name).to eq('Finished')
    end
  end

  describe 'state transitions' do
    describe '#make_ready!' do
      context 'when transitioning from pending with enough students' do
        it 'transitions to ready' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :pending)
          expect(race.make_ready!).to be true
          expect(race).to be_ready
        end
      end

      context 'when transitioning from pending without enough students' do
        it 'returns false with less than 2 students' do
          race = Race.new(name: 'Sprint 100m')
          race.save(validate: false)
          race.race_entries.create!(student: student1, lane: 1)
          
          expect(race.make_ready!).to be false
          expect(race).to be_pending
        end
      end

      context 'when transitioning from ready' do
        it 'returns false (already ready)' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :ready)
          expect(race.make_ready!).to be false
        end
      end

      context 'when transitioning from finished' do
        it 'returns false (cannot go backward)' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :finished)
          expect(race.make_ready!).to be false
          expect(race).to be_finished
        end
      end
    end

    describe '#make_pending!' do
      it 'always returns false (cannot go backward)' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :ready)
        expect(race.make_pending!).to be false
        expect(race).to be_ready
      end
    end

    describe '#finish!' do
      context 'from ready with all places recorded' do
        it 'transitions to finished' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :ready)
          race.race_entries.each_with_index { |entry, i| entry.update!(place: i + 1) }
          
          expect(race.finish!).to be true
          expect(race).to be_finished
        end
      end

      context 'from ready without all places recorded' do
        it 'returns false' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :ready)
          race.race_entries.first.update!(place: 1)
          # Second entry has no place
          
          expect(race.finish!).to be false
          expect(race).to be_ready
        end
      end

      context 'from pending' do
        it 'returns false (must be ready first)' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :pending)
          expect(race.finish!).to be false
          expect(race).to be_pending
        end
      end

      context 'from finished' do
        it 'returns false (already finished)' do
          race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2], state: :finished)
          expect(race.finish!).to be false
        end
      end
    end
  end

  describe '#all_places_recorded?' do
    it 'returns true when all entries have places' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      race.race_entries.each_with_index { |entry, i| entry.update!(place: i + 1) }
      
      expect(race.all_places_recorded?).to be true
    end

    it 'returns false when some entries have nil places' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      race.race_entries.first.update!(place: 1)
      
      expect(race.all_places_recorded?).to be false
    end

    it 'returns true when there are no entries' do
      race = Race.new(name: 'Sprint 100m')
      race.save(validate: false)
      
      expect(race.all_places_recorded?).to be true
    end
  end

  describe '#results' do
    it 'returns entries with places ordered by place' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
      race.race_entries[0].update!(place: 2)
      race.race_entries[1].update!(place: 1)
      # Third entry has no place

      results = race.results
      expect(results.count).to eq(2)
      expect(results.first.place).to eq(1)
      expect(results.last.place).to eq(2)
    end
  end

  describe '#places' do
    it 'returns sorted array of non-nil places' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
      race.race_entries[0].update!(place: 3)
      race.race_entries[1].update!(place: 1)
      race.race_entries[2].update!(place: 2)

      expect(race.places).to eq([1, 2, 3])
    end

    it 'excludes nil places' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      race.race_entries.first.update!(place: 1)

      expect(race.places).to eq([1])
    end

    it 'returns empty array when no places recorded' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      expect(race.places).to eq([])
    end
  end

  describe '#valid_places?' do
    context 'valid sequences' do
      it 'returns true for consecutive places [1,2,3]' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: 2)
        race.race_entries[2].update!(place: 3)

        expect(race.valid_places?).to be true
      end

      it 'returns true for tie with skip [1,1,3]' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: 1)
        race.race_entries[2].update!(place: 3)

        expect(race.valid_places?).to be true
      end

      it 'returns true for tie with skip [1,1,3,4]' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3, student4])

        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: 1)
        race.race_entries[2].update!(place: 3)
        race.race_entries[3].update!(place: 4)

        expect(race.valid_places?).to be true
      end
    end

    context 'invalid sequences' do
      it 'returns false for gap without tie [1,2,4]' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: 2)
        race.race_entries[2].update!(place: 4)

        expect(race.valid_places?).to be false
      end

      it "returns false for a missing place in the middle[1,nil,3]" do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: nil)
        race.race_entries[2].update!(place: 3)

        expect(race.valid_places?).to be false
      end

      it "returns false for a missing place at the end [1,2,nil]" do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: 2)
        race.race_entries[2].update!(place: nil)

        expect(race.valid_places?).to be false
      end

      it 'returns false for invalid tie sequence [1,1,2]' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
        race.race_entries[0].update!(place: 1)
        race.race_entries[1].update!(place: 1)
        race.race_entries[2].update!(place: 2)

        expect(race.valid_places?).to be false
      end

      it 'returns false when not all places are entered' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
        race.race_entries.first.update!(place: 1)

        expect(race.valid_places?).to be false
      end

      it 'returns false when places do not start from 1' do
        race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
        race.race_entries[0].update!(place: 2)
        race.race_entries[1].update!(place: 3)

        expect(race.valid_places?).to be false
      end
    end
  end

  describe '#places_validation_error' do
    it 'returns nil for valid sequence' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      race.race_entries[0].update!(place: 1)
      race.race_entries[1].update!(place: 2)

      expect(race.places_validation_error).to be_nil
    end

    it 'returns :invalid_no_gap_sequence for gap without ties' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
      race.race_entries[0].update!(place: 1)
      race.race_entries[1].update!(place: 2)
      race.race_entries[2].update!(place: 4)

      expect(race.places_validation_error).to eq(:invalid_no_gap_sequence)
    end

    it 'returns :invalid_tie_sequence for invalid tie' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2, student3])
      race.race_entries[0].update!(place: 1)
      race.race_entries[1].update!(place: 1)
      race.race_entries[2].update!(place: 2)

      expect(race.places_validation_error).to eq(:invalid_tie_sequence)
    end

    it 'returns :invalid_no_gap_sequence when not all places entered' do
      race = create_race_with_entries(name: 'Sprint 100m', students: [student1, student2])
      race.race_entries.first.update!(place: 1)

      expect(race.places_validation_error).to eq(:invalid_no_gap_sequence)
    end
  end
end
