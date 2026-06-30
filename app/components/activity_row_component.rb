# One activity rendered as a list row (color dot + type, date, duration/distance),
# linking to the edit modal. Used in the calendar's Recent panel and the full
# Activities history page.
class ActivityRowComponent < ViewComponent::Base
  def initialize(activity:)
    @activity = activity
    @type = activity.activity_type
  end

  def meta
    [ @activity.formatted_duration, @activity.formatted_distance ].compact.join(" · ")
  end

  def date_label
    @activity.performed_on.strftime("%b %-d, %Y")
  end
end
