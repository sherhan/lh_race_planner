require 'rails_helper'

RSpec.describe "Students", type: :request do
  let!(:student) { Student.create!(first_name: 'Felipe', last_name: 'Toledo') }

  describe "GET /students" do
    it "returns a successful response" do
      get students_path
      expect(response).to have_http_status(:success)
    end

    it "displays all students" do
      student2 = Student.create!(first_name: 'Italo', last_name: 'Ferreira')
      get students_path
      expect(response.body).to include('Felipe')
      expect(response.body).to include('Toledo')
      expect(response.body).to include('Italo')
      expect(response.body).to include('Ferreira')
    end

    it "orders students by last name then first name" do
      Student.create!(first_name: 'Zack', last_name: 'Adams')
      Student.create!(first_name: 'Alice', last_name: 'Adams')
      get students_path
      # Adams should appear before Toledo
      expect(response.body.index('Adams')).to be < response.body.index('Toledo')
    end
  end

  describe "GET /students/new" do
    it "returns a successful response" do
      get new_student_path
      expect(response).to have_http_status(:success)
    end

    it "displays the new student form" do
      get new_student_path
      expect(response.body).to include('first_name')
      expect(response.body).to include('last_name')
    end
  end

  describe "POST /students" do
    context "with valid parameters" do
      let(:valid_params) { { student: { first_name: 'John John', last_name: 'Florence' } } }

      it "creates a new student" do
        expect {
          post students_path, params: valid_params
        }.to change(Student, :count).by(1)
      end

      it "redirects to the students index" do
        post students_path, params: valid_params
        expect(response).to redirect_to(students_url)
      end

      it "sets a success flash message" do
        post students_path, params: valid_params
        follow_redirect!
        expect(response.body).to include('Student was successfully created')
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) { { student: { first_name: '', last_name: '' } } }

      it "does not create a new student" do
        expect {
          post students_path, params: invalid_params
        }.not_to change(Student, :count)
      end

      it "returns unprocessable entity status" do
        post students_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "re-renders the new form" do
        post students_path, params: invalid_params
        expect(response.body).to include('first_name')
      end
    end
  end

  describe "GET /students/:id/edit" do
    it "returns a successful response" do
      get edit_student_path(student)
      expect(response).to have_http_status(:success)
    end

    it "displays the edit form with student data" do
      get edit_student_path(student)
      expect(response.body).to include('Felipe')
      expect(response.body).to include('Toledo')
    end
  end

  describe "PATCH /students/:id" do
    context "with valid parameters" do
      let(:valid_params) { { student: { first_name: 'Gabriel', last_name: 'Medina' } } }

      it "updates the student" do
        patch student_path(student), params: valid_params
        student.reload
        expect(student.first_name).to eq('Gabriel')
        expect(student.last_name).to eq('Medina')
      end

      it "redirects to the students index" do
        patch student_path(student), params: valid_params
        expect(response).to redirect_to(students_url)
      end

      it "sets a success flash message" do
        patch student_path(student), params: valid_params
        follow_redirect!
        expect(response.body).to include('Student was successfully updated')
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) { { student: { first_name: '', last_name: '' } } }

      it "does not update the student" do
        original_name = student.first_name
        patch student_path(student), params: invalid_params
        student.reload
        expect(student.first_name).to eq(original_name)
      end

      it "returns unprocessable entity status" do
        patch student_path(student), params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "re-renders the edit form" do
        patch student_path(student), params: invalid_params
        expect(response.body).to include('first_name')
      end
    end
  end

  describe "DELETE /students/:id" do
    it "deletes the student" do
      expect {
        delete student_path(student)
      }.to change(Student, :count).by(-1)
    end

    it "redirects to the students index" do
      delete student_path(student)
      expect(response).to redirect_to(students_url)
    end

    it "sets a success flash message" do
      delete student_path(student)
      follow_redirect!
      expect(response.body).to include('Student was successfully deleted')
    end

    it "also deletes associated race entries" do
      student2 = Student.create!(first_name: 'Jordy', last_name: 'Smith')
      race = create_race_with_entries(name: 'Sprint 100m', students: [student, student2])

      delete student_path(student2)
      expect(student2.race_entries.count).to eq(0)
    end
  end
end
