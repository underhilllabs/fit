class CalendarsController < ApplicationController
  def show
    @calendar = Calendar.new(user: Current.user, date: parsed_date, view: params[:view])
    @recent_activities = Current.user.activities.includes(:activity_type).recent_first.limit(8)
  end

  private
    def parsed_date
      Date.iso8601(params[:date].to_s)
    rescue ArgumentError, TypeError
      Date.current
    end
end
