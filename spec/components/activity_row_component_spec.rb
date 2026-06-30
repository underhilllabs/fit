require "rails_helper"

RSpec.describe ActivityRowComponent, type: :component do
  let(:user) { create(:user) }
  let(:type) { create(:activity_type, user: user, name: "Trail Run", color: "#ef4444", icon: "🏃") }
  let(:activity) do
    create(:activity, user: user, activity_type: type,
      performed_on: Date.new(2026, 6, 27), duration_minutes: 40, distance: 8.0)
  end

  it "renders the type name, color dot, date, and meta" do
    render_inline(described_class.new(activity: activity))

    expect(page).to have_css(".activity-row__name", text: "Trail Run")
    expect(page).to have_css(".activity-row__dot[style*='#ef4444']")
    expect(page).to have_css(".activity-row__date", text: "Jun 27, 2026")
    expect(page).to have_css(".activity-row__meta", text: "40 min · 8 km")
  end

  it "links to the edit form inside the modal frame" do
    render_inline(described_class.new(activity: activity))

    href = Rails.application.routes.url_helpers.edit_activity_path(activity)
    expect(page).to have_css("a.activity-row[href='#{href}'][data-turbo-frame='modal']")
  end

  it "omits the meta line when there is no duration or distance" do
    bare = create(:activity, user: user, activity_type: type, duration_minutes: nil, distance: nil)
    render_inline(described_class.new(activity: bare))

    expect(page).not_to have_css(".activity-row__meta")
  end
end
