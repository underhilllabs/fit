require "rails_helper"

RSpec.describe "Activity logging", type: :system, js: true do
  let(:user) { create(:user) }

  it "lets a user log an activity and see a color-coded chip on the calendar" do
    type = user.activity_types.find_by(name: "Running")
    sign_in_as(user)

    expect(page).to have_css(".calendar__toolbar")
    expect(page).to have_content(Date.current.strftime("%B %Y"))

    # Open the modal form from the page heading and log an activity.
    click_link "Log activity"
    within ".modal" do
      select "Running", from: "Activity"
      fill_in "Duration (min)", with: "30"
      click_button "Log activity"
    end

    # Turbo Stream swaps the calendar; the chip appears without a full reload.
    expect(page).to have_css(".activity-chip", text: "Running")
    # ...and the Recent activity panel updates in place, too.
    expect(page).to have_css("#recent-activity .activity-row__name", text: "Running")
    expect(page).not_to have_css(".modal")
    expect(user.activities.count).to eq(1)
  end

  it "shows recent activities and links to the full Activities page" do
    type = user.activity_types.find_by(name: "Cycling")
    create(:activity, user: user, activity_type: type, performed_on: Date.current, duration_minutes: 75)
    sign_in_as(user)

    within "#recent-activity" do
      expect(page).to have_css(".activity-row__name", text: "Cycling")
      click_link "View all"
    end

    expect(page).to have_current_path(activities_path)
    expect(page).to have_css("#activities-list .activity-row__name", text: "Cycling")
  end

  it "navigates between month and week views within the Turbo Frame" do
    sign_in_as(user)

    expect(page).to have_css(".calendar-grid--month")
    click_link "Week"
    expect(page).to have_css(".calendar-grid--week")
    expect(page).to have_css(".calendar-grid--week .calendar-day", count: 7)
  end

  it "lets a user create a new color-coded activity type" do
    sign_in_as(user)

    click_link "Activity Types"
    click_link "New type"
    fill_in "Name", with: "Bouldering"
    find("#activity_type_color_hex").set("#10b981")
    click_button "Create Activity type"

    expect(page).to have_content("Bouldering")
    expect(user.activity_types.find_by(name: "Bouldering").color).to eq("#10b981")
  end
end
