# Renders the calendar navigation header (title, prev/next/today, month↔week
# toggle) and the 7-column day grid. Navigation links target the "calendar"
# Turbo Frame so only the grid swaps.
class Calendar::GridComponent < ViewComponent::Base
  def initialize(calendar:)
    @calendar = calendar
  end

  def day_names = Calendar::DAY_NAMES

  def weeks = @calendar.weeks

  def title = @calendar.title

  def previous_path = path_for(date: @calendar.previous_date)
  def next_path     = path_for(date: @calendar.next_date)
  def today_path    = path_for(date: Date.current)

  def month_path = path_for(view: "month")
  def week_path  = path_for(view: "week")

  def month? = @calendar.month?
  def week? = @calendar.week?

  def grid_classes
    "calendar-grid #{@calendar.week? ? 'calendar-grid--week' : 'calendar-grid--month'}"
  end

  private
    def path_for(view: @calendar.view, date: @calendar.date)
      helpers.calendar_path(view: view, date: date.iso8601)
    end
end
