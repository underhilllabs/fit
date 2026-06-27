require "rails_helper"

RSpec.describe Calendar::GridComponent, type: :component do
  let(:user) { create(:user) }

  it "renders weekday headers and a cell for every day in the month grid" do
    calendar = Calendar.new(user: user, date: Date.new(2026, 6, 15), view: "month")
    render_inline(described_class.new(calendar: calendar))

    expect(page).to have_css(".calendar-grid__dayname", count: 7)
    expect(page).to have_css(".calendar-day", count: calendar.weeks.flatten.size)
    expect(page).to have_css(".calendar__title", text: "June 2026")
  end

  it "renders prev/next/today and view-toggle navigation links" do
    calendar = Calendar.new(user: user, date: Date.new(2026, 6, 15), view: "month")
    render_inline(described_class.new(calendar: calendar))

    expect(page).to have_link("Today")
    expect(page).to have_link("Week", href: /view=week/)
    expect(page).to have_css("a.btn-toggle.is-active", text: "Month")
  end

  it "renders seven cells in week view" do
    calendar = Calendar.new(user: user, date: Date.new(2026, 6, 15), view: "week")
    render_inline(described_class.new(calendar: calendar))

    expect(page).to have_css(".calendar-grid--week .calendar-day", count: 7)
  end
end
