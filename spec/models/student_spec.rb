require 'rails_helper'

RSpec.describe Student, type: :model do
  describe 'validations' do
    it 'requires a first_name' do
      student = Student.new(first_name: nil, last_name: 'Doe')
      expect(student).not_to be_valid
      expect(student.errors[:first_name]).to include("can't be blank")
    end
  end

  describe 'attributes' do
    it 'has a first_name' do
      student = Student.new(first_name: 'John', last_name: 'Doe')

      expect(student.first_name).to eq('John')
    end

    it 'has a last_name' do
      student = Student.new(first_name: 'John', last_name: 'Doe')
      expect(student.last_name).to eq('Doe')
    end
  end

  describe 'creating a student' do
    it 'can be created with valid attributes' do
      student = Student.create(first_name: 'Jane', last_name: 'Smith')
      expect(student).to be_persisted
    end
  end
end
