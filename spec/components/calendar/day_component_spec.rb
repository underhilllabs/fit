require "rails_helper"

RSpec.describe Calendar::DayComponent, type: :component do
  let(:user) { create(:user) }
  let(:type) { user.activity_types.first }
  let(:calendar) { Calendar.new(user: user, date: Date.new(2026, 6, 15), view: "month") }

  it "renders the day number and an add link prefilled with the date" do
    render_inline(described_class.new(calendar: calendar, day: Date.new(2026, 6, 10)))

    expect(page).to have_css(".calendar-day__number", text: "10")
    expect(page).to have_css("a.calendar-day__add[href*='performed_on=2026-06-10']")
  end

  it "renders a chip for each activity on that day" do
    create(:activity, user: user, activity_type: type, performed_on: Date.new(2026, 6, 10))
    create(:activity, user: user, activity_type: type, performed_on: Date.new(2026, 6, 10))
    calendar.activities_on(Date.new(2026, 6, 10)) # warm the grouping

    render_inline(described_class.new(calendar: calendar, day: Date.new(2026, 6, 10)))
    expect(page).to have_css(".activity-chip", count: 2)
  end

  it "flags days outside the current month" do
    render_inline(described_class.new(calendar: calendar, day: Date.new(2026, 5, 31)))
    expect(page).to have_css(".calendar-day--outside")
  end
end
