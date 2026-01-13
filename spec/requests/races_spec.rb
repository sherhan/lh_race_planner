require 'rails_helper'

RSpec.describe "Races", type: :request do
  let!(:student1) { Student.create!(first_name: 'Andy', last_name: 'Irons') }
  let!(:student2) { Student.create!(first_name: 'Carissa', last_name: 'Moore') }
  let!(:student3) { Student.create!(first_name: 'Gabriel', last_name: 'Medina') }

  describe "GET /races" do
    it "returns a successful response" do
      get races_path
      expect(response).to have_http_status(:success)
    end

    it "displays all races" do
      create_race_with_entries(name: "100m Sprint", students: [student1, student2])
      create_race_with_entries(name: "200m Sprint", students: [student1, student2])
      get races_path
      expect(response.body).to include('100m Sprint')
      expect(response.body).to include('200m Sprint')
    end

    it "orders races by created_at descending" do
      race1 = create_race_with_entries(name: "First Race", students: [student1, student2])
      race2 = create_race_with_entries(name: "Second Race", students: [student1, student2])
      get races_path
      # Second race should appear before first race (newest first)
      expect(response.body.index('Second Race')).to be < response.body.index('First Race')
    end
  end

  describe "GET /races/:id" do
    let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

    it "returns a successful response" do
      get race_path(race)
      expect(response).to have_http_status(:success)
    end

    it "displays the race details" do
      get race_path(race)
      expect(response.body).to include('100m Sprint')
      expect(response.body).to include('Andy Irons')
      expect(response.body).to include('Carissa Moore')
    end
  end

  describe "GET /races/new" do
    it "returns a successful response" do
      get new_race_path
      expect(response).to have_http_status(:success)
    end

    it "displays the new race form" do
      get new_race_path
      expect(response.body).to include('Race Name')
      expect(response.body).to include('Create Race')
    end

    it "shows available students for lane assignment" do
      get new_race_path
      expect(response.body).to include('Andy Irons')
      expect(response.body).to include('Carissa Moore')
    end
  end

  describe "POST /races" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          race: {
            name: 'Championship Final',
            race_entries_attributes: {
              '0' => { lane: 1, student_id: student1.id },
              '1' => { lane: 2, student_id: student2.id }
            }
          }
        }
      end

      it "creates a new race" do
        expect {
          post races_path, params: valid_params
        }.to change(Race, :count).by(1)
      end

      it "creates race entries" do
        expect {
          post races_path, params: valid_params
        }.to change(RaceEntry, :count).by(2)
      end

      it "sets race to ready state after creation" do
        post races_path, params: valid_params
        expect(Race.last.state).to eq('ready')
      end

      it "redirects to the race show page" do
        post races_path, params: valid_params
        expect(response).to redirect_to(race_path(Race.last))
      end

      it "sets a success flash message" do
        post races_path, params: valid_params
        follow_redirect!
        expect(response.body).to include('Race was successfully created')
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) { { race: { name: '' } } }

      it "ironss not create a new race" do
        expect {
          post races_path, params: invalid_params
        }.not_to change(Race, :count)
      end

      it "returns unprocessable entity status" do
        post races_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "re-renders the new form" do
        post races_path, params: invalid_params
        expect(response.body).to include('Race Name')
      end
    end

    context "with less than 2 students" do
      let(:single_student_params) do
        {
          race: {
            name: 'Solo Race',
            race_entries_attributes: {
              '0' => { lane: 1, student_id: student1.id }
            }
          }
        }
      end

      it "ironss not create a new race" do
        expect {
          post races_path, params: single_student_params
        }.not_to change(Race, :count)
      end

      it "returns unprocessable entity status" do
        post races_path, params: single_student_params
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe "PATCH /races/:id" do
    let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

    context "with valid parameters" do
      let(:valid_params) { { race: { name: '100m Final' } } }

      it "updates the race" do
        patch race_path(race), params: valid_params
        race.reload
        expect(race.name).to eq('100m Final')
      end

      it "redirects to the race show page" do
        patch race_path(race), params: valid_params
        expect(response).to redirect_to(race_path(race))
      end

      it "sets a success flash message" do
        patch race_path(race), params: valid_params
        follow_redirect!
        expect(response.body).to include('Race was successfully updated')
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) { { race: { name: '' } } }

      it "ironss not update the race" do
        original_name = race.name
        patch race_path(race), params: invalid_params
        race.reload
        expect(race.name).to eq(original_name)
      end

      it "returns unprocessable entity status" do
        patch race_path(race), params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "re-renders the edit form" do
        patch race_path(race), params: invalid_params
        expect(response.body).to include('Race Name')
      end
    end
  end

  describe "DELETE /races/:id" do
    let!(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

    it "deletes the race" do
      expect {
        delete race_path(race)
      }.to change(Race, :count).by(-1)
    end

    it "deletes associated race entries" do
      expect {
        delete race_path(race)
      }.to change(RaceEntry, :count).by(-2)
    end

    it "redirects to the races index" do
      delete race_path(race)
      expect(response).to redirect_to(races_url)
    end

    it "sets a success flash message" do
      delete race_path(race)
      follow_redirect!
      expect(response.body).to include('Race was successfully deleted')
    end
  end

  describe "GET /races/:id/record_results" do
    let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2, student3], state: :ready) }

    it "returns a successful response" do
      get record_results_race_path(race)
      expect(response).to have_http_status(:success)
    end

    it "displays participants for result entry" do
      get record_results_race_path(race)
      expect(response.body).to include('Andy Irons')
      expect(response.body).to include('Carissa Moore')
      expect(response.body).to include('Gabriel Medina')
    end

    it "displays place input fields" do
      get record_results_race_path(race)
      expect(response.body).to include('entries[')
      expect(response.body).to include('[place]')
    end
  end

  describe "PATCH /races/:id/save_results" do
    let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2, student3], state: :ready) }

    context "with valid consecutive places" do
      let(:valid_params) do
        entries = {}
        race.race_entries.ordered_by_lane.each_with_index do |entry, index|
          entries[entry.id.to_s] = { place: (index + 1).to_s }
        end
        { entries: entries }
      end

      it "saves the results" do
        patch save_results_race_path(race), params: valid_params
        race.reload
        expect(race.race_entries.map(&:place).sort).to eq([1, 2, 3])
      end

      it "redirects to the race show page" do
        patch save_results_race_path(race), params: valid_params
        expect(response).to redirect_to(race_path(race))
      end

      it "sets a success flash message" do
        patch save_results_race_path(race), params: valid_params
        follow_redirect!
        expect(response.body).to include('Results have been saved')
      end
    end

    context "with valid tie sequence (1, 1, 3)" do
      let(:tie_params) do
        entries = {}

        race_entries = race.race_entries.ordered_by_lane

        # Two tied for first, third place skips to 3
        entries[race_entries.first.id.to_s] = { place: '1' }
        entries[race_entries.second.id.to_s] = { place: '1' }
        entries[race_entries.third.id.to_s] = { place: '3' }
        { entries: entries }
      end

      it "saves the results" do
        patch save_results_race_path(race), params: tie_params
        race.reload
        expect(race.race_entries.map(&:place).sort).to eq([1, 1, 3])
      end
    end

    context "with invalid gap sequence (1, 2, 4)" do
      let(:gap_params) do
        entries = {}
        entries[race.race_entries.ordered_by_lane.first.id.to_s] = { place: '1' }
        entries[race.race_entries.ordered_by_lane.second.id.to_s] = { place: '2' }
        entries[race.race_entries.ordered_by_lane.third.id.to_s] = { place: '4' }
        { entries: entries }
      end

      it "ironss not save the results" do
        patch save_results_race_path(race), params: gap_params
        race.reload
        expect(race.race_entries.map(&:place)).to all(be_nil)
      end

      it "returns unprocessable entity status" do
        patch save_results_race_path(race), params: gap_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "displays validation error" do
        patch save_results_race_path(race), params: gap_params
        expect(response.body).to include('Places must start from 1 and be consecutive with no gaps')
      end
    end

    context "with invalid tie sequence (1, 1, 2)" do
      let(:invalid_tie_params) do
        entries = {}
        entries[race.race_entries.ordered_by_lane.first.id.to_s] = { place: '1' }
        entries[race.race_entries.ordered_by_lane.second.id.to_s] = { place: '1' }
        entries[race.race_entries.ordered_by_lane.third.id.to_s] = { place: '2' }
        { entries: entries }
      end

      it "ironss not save the results" do
        patch save_results_race_path(race), params: invalid_tie_params
        race.reload
        expect(race.race_entries.map(&:place)).to all(be_nil)
      end

      it "returns unprocessable entity status" do
        patch save_results_race_path(race), params: invalid_tie_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "displays validation error" do
        patch save_results_race_path(race), params: invalid_tie_params
        expect(response.body).to include('next available place should skip the number of tied students')
      end
    end
  end

  describe "PATCH /races/:id/make_ready" do
    context "when race has at least 2 students" do
      let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

      it "transitions race to ready state" do
        patch make_ready_race_path(race)
        race.reload
        expect(race).to be_ready
      end

      it "redirects to the race show page" do
        patch make_ready_race_path(race)
        expect(response).to redirect_to(race_path(race))
      end

      it "sets a success flash message" do
        patch make_ready_race_path(race)
        follow_redirect!
        expect(response.body).to include('Race is now ready to run')
      end
    end

    context "when race is already ready" do
      let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2], state: :ready) }

      it "ironss not change state" do
        patch make_ready_race_path(race)
        race.reload
        expect(race).to be_ready
      end
    end
  end

  describe "PATCH /races/:id/finish" do
    context "when race is ready and all places are recorded" do
      let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2], state: :ready) }

      before do
        race.race_entries.each_with_index { |entry, i| entry.update!(place: i + 1) }
      end

      it "transitions race to finished state" do
        patch finish_race_path(race)
        race.reload
        expect(race).to be_finished
      end

      it "redirects to the race show page" do
        patch finish_race_path(race)
        expect(response).to redirect_to(race_path(race))
      end

      it "sets a success flash message" do
        patch finish_race_path(race)
        follow_redirect!
        expect(response.body).to include('Race has been finished')
      end
    end

    context "when not all places are recorded" do
      let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2], state: :ready) }

      it "ironss not transition to finished" do
        patch finish_race_path(race)
        race.reload
        expect(race).to be_ready
      end

      it "sets an alert flash message" do
        patch finish_race_path(race)
        follow_redirect!
        expect(response.body).to include('Cannot finish race')
      end
    end

    context "when race is not ready" do
      let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

      it "ironss not transition to finished" do
        patch finish_race_path(race)
        race.reload
        expect(race).not_to be_finished
      end
    end
  end
end
