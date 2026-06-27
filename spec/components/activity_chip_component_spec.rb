require "rails_helper"

RSpec.describe ActivityChipComponent, type: :component do
  let(:user) { create(:user) }
  let(:type) { create(:activity_type, user: user, name: "Trail Run", color: "#ef4444", icon: "🏃") }
  let(:activity) { create(:activity, user: user, activity_type: type, duration_minutes: 40, distance: 8.0) }

  it "renders the type name, icon, and color" do
    render_inline(described_class.new(activity: activity))

    expect(page).to have_css(".activity-chip", text: "Trail Run")
    expect(page).to have_text("🏃")
    expect(page).to have_css(".activity-chip[style*='#ef4444']")
  end

  it "links to the edit form inside the modal frame" do
    render_inline(described_class.new(activity: activity))

    expect(page).to have_css("a.activity-chip[href='#{Rails.application.routes.url_helpers.edit_activity_path(activity)}']")
    expect(page).to have_css("a.activity-chip[data-turbo-frame='modal']")
  end

  it "exposes details in the tooltip" do
    render_inline(described_class.new(activity: activity))
    expect(page).to have_css(".activity-chip[title*='40 min']")
    expect(page).to have_css(".activity-chip[title*='8 km']")
  end
end
