# Plain Ruby object that builds a month- or week-at-a-glance grid for a user,
# preloading the relevant activities (grouped by day) so views avoid N+1 queries.
class Calendar
  VIEWS = %w[ month week ].freeze
  WEEK_START = :sunday
  DAY_NAMES = %w[ Sun Mon Tue Wed Thu Fri Sat ].freeze

  attr_reader :user, :date, :view

  def initialize(user:, date: Date.current, view: "month")
    @user = user
    @date = date.to_date
    @view = VIEWS.include?(view.to_s) ? view.to_s : "month"
  end

  def month? = view == "month"
  def week? = view == "week"

  # Rows of 7 Date objects covering the visible range.
  def weeks
    (start_date..end_date).each_slice(7).to_a
  end

  def activities_on(day)
    activities_by_day.fetch(day, [])
  end

  def in_current_period?(day)
    week? || day.month == date.month
  end

  def today?(day) = day == Date.current

  # Total minutes for the week, skipping activity types (e.g. Sauna) that
  # are excluded from the weekly goal.
  def week_minutes(week)
    week.sum do |day|
      activities_on(day).select { |a| a.activity_type.counts_toward_goal? }.sum { |a| a.duration_minutes.to_i }
    end
  end

  # Red/amber/green status for a week's total exercise minutes vs. the
  # user's goals, or nil for weeks that haven't started yet.
  def week_status(week)
    return nil if week.first > Date.current

    total = week_minutes(week)
    return "green" if total >= user.weekly_minutes_goal
    return "amber" if total >= user.weekly_minutes_minimum
    "red"
  end

  def title
    month? ? date.strftime("%B %Y") : "Week of #{start_date.strftime("%b %-d, %Y")}"
  end

  def previous_date = month? ? date.prev_month : date - 7
  def next_date     = month? ? date.next_month : date + 7

  private
    def start_date
      anchor = month? ? date.beginning_of_month : date
      anchor.beginning_of_week(WEEK_START)
    end

    def end_date
      anchor = month? ? date.end_of_month : date
      anchor.end_of_week(WEEK_START)
    end

    def activities_by_day
      @activities_by_day ||= user.activities
        .includes(:activity_type)
        .performed_between(start_date..end_date)
        .group_by(&:performed_on)
    end
end
