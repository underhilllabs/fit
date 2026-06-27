class ActivitiesController < ApplicationController
  before_action :set_activity, only: %i[ edit update destroy ]

  def new
    @activity = Current.user.activities.new(performed_on: parsed_performed_on)
  end

  def create
    @activity = Current.user.activities.new(activity_params)

    if @activity.save
      respond_with_calendar notice: "Activity logged."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @activity.update(activity_params)
      respond_with_calendar notice: "Activity updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @activity.destroy
    respond_with_calendar notice: "Activity removed."
  end

  private
    def set_activity
      @activity = Current.user.activities.find(params[:id])
    end

    def activity_params
      params.require(:activity).permit(:activity_type_id, :performed_on, :duration_minutes, :distance, :distance_unit, :notes)
    end

    def parsed_performed_on
      Date.iso8601(params[:performed_on].to_s)
    rescue ArgumentError, TypeError
      Date.current
    end

    # The calendar period to re-render after a change. Forms carry the current
    # view/date; otherwise fall back to the affected activity's month.
    def calendar
      @calendar ||= Calendar.new(user: Current.user, date: calendar_date, view: params[:view].presence || "month")
    end

    def calendar_date
      Date.iso8601(params[:date].to_s)
    rescue ArgumentError, TypeError
      @activity&.performed_on || Date.current
    end

    def respond_with_calendar(notice:)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("calendar", partial: "calendars/grid", locals: { calendar: calendar }),
            turbo_stream.update("modal", "")
          ]
        end
        format.html { redirect_to calendar_path(view: calendar.view, date: calendar.date.iso8601), notice: notice }
      end
    end
end
