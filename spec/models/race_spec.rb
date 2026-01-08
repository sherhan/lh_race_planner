require 'rails_helper'

RSpec.describe Race, type: :model do
  describe 'validations' do
    it 'requires a name' do
      race = Race.new(name: nil)
      expect(race).not_to be_valid
      expect(race.errors[:name]).to include("can't be blank")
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

  describe 'creating a race' do
    it 'can be created with valid attributes' do
      race = Race.create(name: 'Sprint 100m')
      expect(race).to be_persisted
      expect(race.state).to eq('pending')
    end

    it 'defaults to pending state' do
      race = Race.create(name: 'Sprint 100m')
      expect(race).to be_pending
    end
  end

  describe 'state transitions' do
    describe 'from pending' do
      let(:race) { Race.create(name: 'Sprint 100m', state: :pending) }

      it 'can transition to ready' do
        expect(race.make_ready!).to be true
        expect(race).to be_ready
      end

      it 'cannot transition to finished' do
        expect(race.finish!).to be false
        expect(race).to be_pending
      end

      it 'cannot transition back to pending (already pending)' do
        expect(race).to be_pending
      end
    end

    describe 'from ready' do
      let(:race) { Race.create(name: 'Sprint 100m', state: :ready) }

      it 'can transition to finished' do
        expect(race.finish!).to be true
        expect(race).to be_finished
      end

      it 'cannot transition back to pending' do
        expect(race.make_pending!).to be false
        expect(race).to be_ready
      end
    end

    describe 'from finished (terminal state)' do
      let(:race) { Race.create(name: 'Sprint 100m', state: :finished) }

      it 'cannot transition to pending' do
        expect(race.make_pending!).to be false
        expect(race).to be_finished
      end

      it 'cannot transition to ready' do
        expect(race.make_ready!).to be false
        expect(race).to be_finished
      end

      it 'remains in finished state' do
        expect(race).to be_finished
      end
    end
  end
end
