require 'rails_helper'

RSpec.describe "Races", type: :system do
  let!(:student1) { Student.create!(first_name: "Kai", last_name: "Lenny") }
  let!(:student2) { Student.create!(first_name: "Mark", last_name: "Occhilupo") }
  let!(:student3) { Student.create!(first_name: "Miguel", last_name: "Pupo") }

  describe "index page" do
    context "when races exist" do
      it "lists all races in a table" do
        create_race_with_entries(name: "100m Sprint", students: [student1, student2])
        create_race_with_entries(name: "200m Sprint", students: [student1, student2], state: :ready)

        visit races_path

        expect(page).to have_content("All Races")
        expect(page).to have_content("100m Sprint")
        expect(page).to have_content("200m Sprint")
      end

      it "shows race status badges" do
        create_race_with_entries(name: "100m Sprint", students: [student1, student2])
        create_race_with_entries(name: "200m Sprint", students: [student1, student2], state: :ready)
        create_race_with_entries(name: "400m Sprint", students: [student1, student2], state: :finished)

        visit races_path

        expect(page).to have_content("Pending")
        expect(page).to have_content("Ready")
        expect(page).to have_content("Finished")
      end

      it "shows student count for each race" do
        create_race_with_entries(name: "100m Sprint", students: [student1, student2])

        visit races_path

        expect(page).to have_content("2 students")
      end

      it "shows appropriate action buttons based on state" do
        create_race_with_entries(name: "Pending Race", students: [student1, student2])
        create_race_with_entries(name: "Ready Race", students: [student1, student2], state: :ready)

        visit races_path

        within("tr", text: "Pending Race") do
          expect(page).to have_link("View")
          expect(page).to have_link("Edit")
        end

        within("tr", text: "Ready Race") do
          expect(page).to have_link("View")
          expect(page).to have_link("Results")
        end
      end
    end

    context "when no races exist" do
      it "shows empty state" do
        visit races_path

        expect(page).to have_content("No races have been created yet")
        expect(page).to have_link("Create your first race", href: new_race_path)
      end
    end

    it "has new race button" do
      visit races_path

      expect(page).to have_link("New Race", href: new_race_path)
    end
  end

  describe "show page" do
    describe "pending race" do
      let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

      it "displays race name and status" do
        visit race_path(race)

        expect(page).to have_content("100m Sprint")
        expect(page).to have_content("Pending")
      end

      it "shows edit and delete buttons for pending race" do
        visit race_path(race)

        expect(page).to have_link("Edit Race", href: edit_race_path(race))
        expect(page).to have_button("Delete")
      end

      context "with 2+ students" do
        it "shows mark as ready button" do
          visit race_path(race)

          expect(page).to have_button("Mark as Ready")
        end

        it "displays participants in grid" do
          visit race_path(race)

          expect(page).to have_content("Participants (2)")
          expect(page).to have_content("Kai Lenny")
          expect(page).to have_content("Mark Occhilupo")
          expect(page).to have_content("Lane 1")
          expect(page).to have_content("Lane 2")
        end
      end
    end

    describe "ready race" do
      let(:race) { create_race_with_entries(name: "200m Sprint", students: [student1, student2], state: :ready) }

      it "shows record results link" do
        visit race_path(race)

        expect(page).to have_link("Record Results", href: record_results_race_path(race))
      end

      it "shows delete button" do
        visit race_path(race)

        expect(page).to have_button("Delete")
      end

      context "when all places are recorded" do
        before do
          race.race_entries.each_with_index do |entry, i|
            entry.update!(place: i + 1)
          end
        end

        it "shows finish race button" do
          visit race_path(race)

          expect(page).to have_button("Finish Race")
        end
      end
    end

    describe "finished race" do
      let(:race) { create_race_with_entries(name: "400m Sprint", students: [student1, student2, student3], state: :finished) }

      it "displays results table" do
        visit race_path(race)

        expect(page).to have_content("Race Results")
        expect(page).to have_content("Kai Lenny")
        expect(page).to have_content("🥇")
        expect(page).to have_content("Mark Occhilupo")
        expect(page).to have_content("🥈")
        expect(page).to have_content("Miguel Pupo")
        expect(page).to have_content("🥉")
      end

      it "does not show record results and finish buttons" do
        visit race_path(race)

        expect(page).not_to have_link("Record Results")
        expect(page).not_to have_button("Finish Race")
      end

      it "shows delete button" do
        visit race_path(race)

        expect(page).to have_button("Delete")
      end
    end

    it "has back link to races list" do
      race = create_race_with_entries(name: "100m Sprint", students: [student1, student2])
      visit race_path(race)

      expect(page).to have_link("Back to Races", href: races_path)
    end
  end

  describe "new page" do
    it "displays the form" do
      visit new_race_path

      expect(page).to have_content("Create New Race")
      expect(page).to have_content("Set up a race and assign students to lanes")
      expect(page).to have_field("Race Name")
    end

    it "has back link" do
      visit new_race_path

      expect(page).to have_link("Back to Races", href: races_path)
    end

    context "when students exist" do
      it "shows lane assignment dropdowns" do
        visit new_race_path

        expect(page).to have_content("Assign Students to Lanes")
        expect(page).to have_content("at least 2 students required")

        # Check that student options exist in the select boxes
        expect(page).to have_content("Kai Lenny")
        expect(page).to have_content("Mark Occhilupo")
      end

      it "creates race with lane assignments" do
        visit new_race_path

        fill_in "Race Name", with: "Sprint Final"
        
        all('select[id^="race_race_entries_attributes"]').each_with_index do |select, index|
          if index == 0
            select.find("option", text: "Kai Lenny").select_option
          elsif index == 1
            select.find("option", text: "Mark Occhilupo").select_option
          end
        end
        
        click_button "Create Race"

        expect(Race.last.name).to eq("Sprint Final")
        expect(Race.last.state).to eq("ready")
        expect(Race.last.race_entries.count).to eq(2)
      end
    end

    context "when no students exist" do
      before do
        Student.destroy_all
      end

      it "shows warning to add students first" do
        visit new_race_path

        expect(page).to have_content("No students available")
        expect(page).to have_link("Add students first", href: new_student_path)
      end
    end

    context "when less than 2 students are selected", system_criteria: true do
      before do
        visit new_race_path
        fill_in "Race Name", with: "Sprint Final"
        
        all('select[id^="race_race_entries_attributes"]').first.find("option", text: "Kai Lenny").select_option
        
        click_button "Create Race"
      end

      it "does not create race" do
        expect(Race.find_by(name: "Sprint Final")).to be_nil
      end

      it "does not create any race entries" do
        expect(RaceEntry.count).to eq(0)
      end

      it "shows warning to add more students" do
        expect(page).to have_content("At least 2 students are required")
      end
    end

    context "when the same student is assigned to multiple lanes", system_criteria: true do
      before do
        visit new_race_path
        fill_in "Race Name", with: "Sprint Final"
        
        selects = all('select[id^="race_race_entries_attributes"]')
        selects[0].find("option", text: "Kai Lenny").select_option
        selects[1].find("option", text: "Kai Lenny").select_option
        
        click_button "Create Race"
      end

      it "does not create race" do
        expect(Race.find_by(name: "Sprint Final")).to be_nil
      end

      it "shows validation error" do
        expect(page).to have_content("The same student cannot be assigned to more than one lane")
      end
    end

    context "with invalid input" do
      it "shows validation errors" do
        visit new_race_path

        fill_in "Race Name", with: ""
        click_button "Create Race"

        expect(page).to have_content("error")
      end
    end

    it "has cancel link" do
      visit new_race_path

      expect(page).to have_link("Cancel", href: races_path)
    end
  end

  describe "record results page" do
    let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2, student3], state: :ready) }

    it "displays the results form" do
      visit record_results_race_path(race)

      expect(page).to have_content("Record Results")
      expect(page).to have_content("100m Sprint")
      expect(page).to have_content("Enter Final Places")
    end

    it "has back link to race" do
      visit record_results_race_path(race)

      expect(page).to have_link("Back to Race", href: race_path(race))
    end

    it "lists all participants with place input fields" do
      visit record_results_race_path(race)

      expect(page).to have_content("Kai Lenny")
      expect(page).to have_content("Lane 1")
      expect(page).to have_content("Mark Occhilupo")
      expect(page).to have_content("Lane 2")
      expect(page).to have_content("Miguel Pupo")
      expect(page).to have_content("Lane 3")

      race.race_entries.each do |entry|
        expect(page).to have_field("entries[#{entry.id}][place]")
      end
    end

    it "saves results when submitted" do
      visit record_results_race_path(race)

      race.race_entries.ordered_by_lane.each_with_index do |entry, index|
        fill_in "entries[#{entry.id}][place]", with: (index + 1).to_s
      end

      click_button "Save Results"

      race.reload
      expect(race.race_entries.find_by(student: student1).place).to eq(1)
      expect(race.race_entries.find_by(student: student2).place).to eq(2)
      expect(race.race_entries.find_by(student: student3).place).to eq(3)
    end

    context "when all places are recorded" do
      before do
        race.race_entries.each_with_index do |entry, i|
          entry.update!(place: i + 1)
        end
      end

      it "shows finish race link" do
        visit record_results_race_path(race)

        expect(page).to have_link("Finish Race")
      end
    end

    context "when the final places in the race has gaps ", system_criteria: true do
      context "when a single place number is entered but skipped" do
        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: "2"
          fill_in "entries[#{race.race_entries.third.id}][place]", with: "4"
          click_button "Save Results"
        end

        it "does not save results" do
          expect(race.reload.race_entries.find_by(student: student1).place).not_to eq(1)
          expect(race.reload.race_entries.find_by(student: student2).place).not_to eq(2)
          expect(race.reload.race_entries.find_by(student: student3).place).not_to eq(4)
        end

        it "shows validation error" do
          expect(page).to have_content("Invalid placement sequence: Places must start from 1 and be consecutive with no gaps. For example, 1, 2, 4 is not allowed.")
        end
      end

      context "when a single place number is not entered" do
        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: nil
          fill_in "entries[#{race.race_entries.third.id}][place]", with: "4"
          click_button "Save Results"
        end

        it "does not save results" do
          expect(race.reload.race_entries.find_by(student: student1).place).not_to eq(1)
          expect(race.reload.race_entries.find_by(student: student3).place).not_to eq(4)
        end

        it "shows validation error" do
          expect(page).to have_content("Invalid placement sequence: Places must start from 1 and be consecutive with no gaps. For example, 1, 2, 4 is not allowed.")
        end
      end

      context "multiple place numbers are not entered" do
        let(:student4) { Student.create!(first_name: "Kelly", last_name: "Slater") }
        let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2, student3, student4], state: :ready) }

        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: nil
          fill_in "entries[#{race.race_entries.third.id}][place]", with: nil
          fill_in "entries[#{race.race_entries.fourth.id}][place]", with: "4"
          click_button "Save Results"
        end

        it "does not save results" do
          expect(race.reload.race_entries.find_by(student: student1).place).not_to eq(1)
          expect(race.reload.race_entries.find_by(student: student3).place).not_to eq(4)
        end

        it "shows validation error" do
          expect(page).to have_content("Invalid placement sequence: Places must start from 1 and be consecutive with no gaps. For example, 1, 2, 4 is not allowed.")
        end
      end

      context "the place number at the end is not entered" do
        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: "2"
          fill_in "entries[#{race.race_entries.third.id}][place]", with: nil
          click_button "Save Results"
        end

        it "does not save results" do
          expect(race.reload.race_entries.find_by(student: student1).place).not_to eq(1)
          expect(race.reload.race_entries.find_by(student: student3).place).not_to eq(2)
        end

        it "shows validation error" do
          expect(page).to have_content("Invalid placement sequence: Places must start from 1 and be consecutive with no gaps. For example, 1, 2, 4 is not allowed.")
        end

      end
    end 

    # In the case of a tie, the next available place should skip the number of tied athletes, for
    # example in the case of 2 ties for 1st, the next athlete cannot place 2nd but instead needs
    # to place 3rd (1, 1, 3). In the case of 3 ties for 1st, the next athlete must place 4th (1, 1, 1,
    # 4), and so on. This is also valid for ties in other places, e.g. (1, 2, 2, 4)"
    context "when there are ties in the race", system_criteria: true do
      context "when the next available place is skipped", system_criteria: true do
        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.third.id}][place]", with: "3"
          click_button "Save Results"
        end

        it "saves results" do
          expect(race.reload.race_entries.find_by(student: student1).place).to eq(1)
          expect(race.reload.race_entries.find_by(student: student2).place).to eq(1)
          expect(race.reload.race_entries.find_by(student: student3).place).to eq(3)
        end
      end

      context "when multiple ties for multiple places", system_criteria: true do
        let(:student4) { Student.create!(first_name: "Kelly", last_name: "Slater") }
        let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2, student3, student4], state: :ready) }

        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.third.id}][place]", with: "3"
          fill_in "entries[#{race.race_entries.fourth.id}][place]", with: "3"
          click_button "Save Results"
        end

        it "saves results" do
          expect(race.reload.race_entries.find_by(student: student1).place).to eq(1)
          expect(race.reload.race_entries.find_by(student: student2).place).to eq(1)
          expect(race.reload.race_entries.find_by(student: student3).place).to eq(3)
          expect(race.reload.race_entries.find_by(student: student4).place).to eq(3)
        end
      end

      context "when the next available place is not skipped", system_criteria: true do
        before do
          visit record_results_race_path(race)
          fill_in "entries[#{race.race_entries.first.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.second.id}][place]", with: "1"
          fill_in "entries[#{race.race_entries.third.id}][place]", with: "2"
          click_button "Save Results"
        end

        it "does not save results" do
          expect(race.reload.race_entries.find_by(student: student1).place).not_to eq(1)
          expect(race.reload.race_entries.find_by(student: student2).place).not_to eq(1)
          expect(race.reload.race_entries.find_by(student: student3).place).not_to eq(2)
        end

        it "shows validation error" do
          expect(page).to have_content("Invalid placement sequence: In the case of a tie, the next available place should skip the number of tied students.")
        end
      end
    end
  end

  describe "state transitions" do
    let(:race) { create_race_with_entries(name: "100m Sprint", students: [student1, student2]) }

    it "transitions from ready to finished" do
      race.make_ready!
      race.race_entries.each_with_index { |e, i| e.update!(place: i + 1) }

      visit race_path(race)

      click_button "Finish Race"

      expect(page).to have_content("Finished")
      expect(race.reload).to be_finished
    end
  end

  describe "deleting a race", js: true do
    it "removes pending race from the system" do
      race = create_race_with_entries(name: "100m Sprint", students: [student1, student2])

      visit race_path(race)

      accept_confirm do
        click_button "Delete"
      end

      expect(page).to have_current_path(races_path)
      expect(Race.exists?(race.id)).to be false
    end
  end
end
