# A single color-coded block representing one logged activity. Clicking it opens
# the edit form in the "modal" Turbo Frame. Reused in calendar day cells.
class ActivityChipComponent < ViewComponent::Base
  def initialize(activity:)
    @activity = activity
    @type = activity.activity_type
  end

  def tooltip
    [ @type.name, @activity.formatted_duration, @activity.formatted_distance ].compact.join(" · ")
  end

  # Pick black/white text for legible contrast against the chip color.
  def text_color
    hex = @type.color.delete("#")
    hex = hex.chars.map { |c| c * 2 }.join if hex.length == 3
    r, g, b = hex.scan(/../).map { |h| h.to_i(16) }
    luminance = (0.299 * r + 0.587 * g + 0.114 * b)
    luminance > 150 ? "#111827" : "#ffffff"
  end
end
