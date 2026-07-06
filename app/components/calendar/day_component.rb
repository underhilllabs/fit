# One day cell in the calendar grid: the date, a quick "add activity" link
# (prefilled with this day), and a color-coded chip per logged activity.
class Calendar::DayComponent < ViewComponent::Base
  def initialize(calendar:, day:, week:)
    @calendar = calendar
    @day = day
    @week = week
  end

  def activities = @calendar.activities_on(@day)
  def outside_period? = !@calendar.in_current_period?(@day)
  def today? = @calendar.today?(@day)
  def week_status = @calendar.week_status(@week)

  def cell_classes
    classes = [ "calendar-day" ]
    classes << "calendar-day--outside" if outside_period?
    classes << "calendar-day--today" if today?
    classes << "calendar-day--week-#{week_status}" if week_status
    classes.join(" ")
  end

  def week_title
    return if week_status.nil?
    "#{@calendar.week_minutes(@week)} / #{@calendar.user.weekly_minutes_goal} min this week"
  end
end
