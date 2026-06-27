# One day cell in the calendar grid: the date, a quick "add activity" link
# (prefilled with this day), and a color-coded chip per logged activity.
class Calendar::DayComponent < ViewComponent::Base
  def initialize(calendar:, day:)
    @calendar = calendar
    @day = day
  end

  def activities = @calendar.activities_on(@day)
  def outside_period? = !@calendar.in_current_period?(@day)
  def today? = @calendar.today?(@day)

  def cell_classes
    classes = [ "calendar-day" ]
    classes << "calendar-day--outside" if outside_period?
    classes << "calendar-day--today" if today?
    classes.join(" ")
  end
end
