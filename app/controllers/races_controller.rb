class RacesController < ApplicationController
  before_action :set_race, only: [:show, :edit, :update, :destroy, :record_results, :save_results, :make_ready, :finish]

  def index
    @races = Race.all.order(created_at: :desc)
  end

  def show
  end

  def new
    @race = Race.new
    (1..Race::LANES_PER_RACE).each { |lane| @race.race_entries.build(lane: lane) }
    @students = Student.all.order(:last_name, :first_name)
  end

  def create
    @race = Race.new(race_params)

    if @race.save
      @race.make_ready!
      redirect_to @race, notice: "Race was successfully created."
    else
      @students = Student.all.order(:last_name, :first_name)
      build_missing_race_entries
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @race.update(race_params)
      redirect_to @race, notice: "Race was successfully updated."
    else
      @students = Student.all.order(:last_name, :first_name)
      build_missing_race_entries
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @race.destroy
    redirect_to races_url, notice: "Race was successfully deleted."
  end

  def record_results
    @race_entries = @race.race_entries.ordered_by_lane.includes(:student)
  end

  def save_results
    set_places_for_race_entries

    case @race.places_validation_error
    when nil
      @race.save
      redirect_to @race, notice: "Results have been saved."
    when :invalid_no_gap_sequence
      flash_error("Invalid placement sequence: Places must start from 1 and be consecutive with no gaps. For example, 1, 2, 4 is not allowed.")
    when :invalid_tie_sequence
      flash_error("Invalid placement sequence: In the case of a tie, the next available place should skip the number of tied students.")
    else
      flash_error("Invalid placement sequence: Unknown error.")
    end
  end

  def make_ready
    if @race.make_ready!
      redirect_to @race, notice: "Race is now ready to run!"
    else
      redirect_to @race, alert: "Cannot make race ready. Ensure at least 2 students are assigned."
    end
  end

  def finish
    if @race.finish!
      redirect_to @race, notice: "Race has been finished!"
    else
      redirect_to @race, alert: "Cannot finish race. Ensure all places have been recorded."
    end
  end

  private

  def set_race
    @race = Race.find(params[:id])
  end

  def race_params
    params.require(:race).permit(:name, race_entries_attributes: [:id, :lane, :student_id, :_destroy])
  end

  def results_params
    params.permit(entries: [:place])
  end

  def set_places_for_race_entries
    results_params[:entries].each do |entry_id, entry_params|
      entry = @race.race_entries.detect { |e| e.id == entry_id.to_i }
      entry.place = entry_params[:place] if entry
    end
  end

  def build_missing_race_entries
    existing_lanes = @race.race_entries.map(&:lane)
    (1..8).each do |lane|
      @race.race_entries.build(lane: lane) unless existing_lanes.include?(lane)
    end
  end

  def flash_error(message)
    flash.now[:alert] = message
    @race_entries = @race.race_entries.ordered_by_lane.includes(:student)
    render :record_results, status: :unprocessable_entity
  end
end
