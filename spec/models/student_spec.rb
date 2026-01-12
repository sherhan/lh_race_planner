require 'rails_helper'

RSpec.describe Student, type: :model do
  describe 'validations' do
    it 'requires a first_name' do
      student = Student.new(first_name: nil, last_name: 'Fanning')
      expect(student).not_to be_valid
      expect(student.errors[:first_name]).to include("can't be blank")
    end
  end

  describe 'attributes' do
    it 'has a first_name' do
      student = Student.new(first_name: 'Mick', last_name: 'Fanning')

      expect(student.first_name).to eq('Mick')
    end

    it 'has a last_name' do
      student = Student.new(first_name: 'Mick', last_name: 'Fanning')
      expect(student.last_name).to eq('Fanning')
    end
  end

  describe '#full_name' do
    it 'returns the first and last name combined' do
      student = Student.new(first_name: 'Mick', last_name: 'Fanning')
      expect(student.full_name).to eq('Mick Fanning')
    end
  end

  describe 'creating a student' do
    it 'can be created with valid attributes' do
      student = Student.create(first_name: 'Gabriel', last_name: 'Medina')
      expect(student).to be_persisted
    end
  end
end
