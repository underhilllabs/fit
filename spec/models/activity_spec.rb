require "rails_helper"

RSpec.describe Activity, type: :model do
  it "requires a performed_on date" do
    activity = build(:activity, performed_on: nil)
    expect(activity).not_to be_valid
    expect(activity.errors[:performed_on]).to be_present
  end

  it "rejects non-positive durations" do
    expect(build(:activity, duration_minutes: 0)).not_to be_valid
    expect(build(:activity, duration_minutes: 45)).to be_valid
    expect(build(:activity, duration_minutes: nil)).to be_valid
  end

  it "rejects negative distances and unknown units" do
    expect(build(:activity, distance: -1)).not_to be_valid
    expect(build(:activity, distance_unit: "furlongs")).not_to be_valid
  end

  it "rejects an activity_type belonging to a different user" do
    user = create(:user)
    other_type = create(:activity_type)
    activity = build(:activity, user: user, activity_type: other_type)

    expect(activity).not_to be_valid
    expect(activity.errors[:activity_type]).to include("is not one of your activity types")
  end

  it "scopes performed_between to a date range" do
    user = create(:user)
    type = user.activity_types.first
    in_range = create(:activity, user: user, activity_type: type, performed_on: Date.new(2026, 6, 15))
    out_range = create(:activity, user: user, activity_type: type, performed_on: Date.new(2026, 7, 15))

    results = user.activities.performed_between(Date.new(2026, 6, 1)..Date.new(2026, 6, 30))
    expect(results).to include(in_range)
    expect(results).not_to include(out_range)
  end
end
