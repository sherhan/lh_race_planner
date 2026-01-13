require 'rails_helper'

RSpec.describe "Students", type: :system do
  describe "index page" do
    context "when students exist" do
      it "lists all students in a table" do
        Student.create!(first_name: "Mick", last_name: "Fanning")
        Student.create!(first_name: "Steph", last_name: "Gilmore")

        visit students_path

        expect(page).to have_content("Students")
        expect(page).to have_content("Manage participating students")
        expect(page).to have_content("Mick Fanning")
        expect(page).to have_content("Steph Gilmore")
      end

      it "shows race participation count" do
        student1 = Student.create!(first_name: "Mick", last_name: "Fanning")
        student2 = Student.create!(first_name: "Steph", last_name: "Gilmore")
        create_race_with_entries(name: "100m Sprint", students: [student1, student2])

        visit students_path

        expect(page).to have_content("1 races")
      end

      it "has edit and delete buttons for each student" do
        student = Student.create!(first_name: "Mick", last_name: "Fanning")

        visit students_path

        within("tr", text: "Mick Fanning") do
          expect(page).to have_link("Edit", href: edit_student_path(student))
          expect(page).to have_button("Delete")
        end
      end
    end

    context "when no students exist" do
      it "shows empty state with call to action" do
        visit students_path

        expect(page).to have_content("No students have been added yet")
        expect(page).to have_link("Add your first student", href: new_student_path)
      end
    end

    it "has add student button" do
      visit students_path

      expect(page).to have_link("Add Student", href: new_student_path)
    end
  end

  describe "new page" do
    it "displays the form" do
      visit new_student_path

      expect(page).to have_content("Add New Student")
      expect(page).to have_content("Register a student for race day")
      expect(page).to have_field("First Name")
      expect(page).to have_field("Last Name")
    end

    it "has back link" do
      visit new_student_path

      expect(page).to have_link("Back to Students", href: students_path)
    end

    context "with valid input" do
      it "creates a new student" do
        visit new_student_path

        fill_in "First Name", with: "Kanoa"
        fill_in "Last Name", with: "Igarashi"
        click_button "Add Student"

        expect(page).to have_current_path(students_path)
        expect(page).to have_content("Student was successfully created")
        expect(page).to have_content("Kanoa Igarashi")
      end
    end

    context "with invalid input" do
      it "shows validation errors" do
        visit new_student_path

        fill_in "First Name", with: ""
        fill_in "Last Name", with: ""
        click_button "Add Student"

        expect(page).to have_content("error")
        expect(page).to have_content("First name can't be blank")
        expect(page).to have_content("Last name can't be blank")
      end
    end

    it "has cancel link" do
      visit new_student_path

      expect(page).to have_link("Cancel", href: students_path)
    end
  end

  describe "edit page" do
    let(:student) { Student.create!(first_name: "Mick", last_name: "Fanning") }

    it "displays the form with existing data" do
      visit edit_student_path(student)

      expect(page).to have_content("Edit Student")
      expect(page).to have_field("First Name", with: "Mick")
      expect(page).to have_field("Last Name", with: "Fanning")
    end

    it "has back link" do
      visit edit_student_path(student)

      expect(page).to have_link("Back to Students", href: students_path)
    end

    context "with valid input" do
      it "updates the student" do
        visit edit_student_path(student)

        fill_in "First Name", with: "Mickny"
        click_button "Update Student"

        expect(page).to have_current_path(students_path)
        expect(page).to have_content("Student was successfully updated")
        expect(page).to have_content("Mickny Fanning")
      end
    end

    context "with invalid input" do
      it "shows validation errors" do
        visit edit_student_path(student)

        fill_in "First Name", with: ""
        click_button "Update Student"

        expect(page).to have_content("error")
      end
    end

    it "has cancel link" do
      visit edit_student_path(student)

      expect(page).to have_link("Cancel", href: students_path)
    end
  end

  describe "deleting a student", js: true do
    it "removes the student from the system" do
      student = Student.create!(first_name: "Mick", last_name: "Fanning")

      visit students_path 

      accept_confirm do
        click_button "Delete"
      end

      expect(page).to have_current_path(students_path)
      expect(page).not_to have_content("Mick Fanning")
    end
  end
end
