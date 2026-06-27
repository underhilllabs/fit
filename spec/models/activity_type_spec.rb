require "rails_helper"

RSpec.describe ActivityType, type: :model do
  it "requires a name" do
    type = build(:activity_type, name: nil)
    expect(type).not_to be_valid
    expect(type.errors[:name]).to be_present
  end

  it "requires a valid hex color" do
    expect(build(:activity_type, color: "blue")).not_to be_valid
    expect(build(:activity_type, color: "#abc")).to be_valid
    expect(build(:activity_type, color: "#2563eb")).to be_valid
  end

  it "normalizes the color to lowercase" do
    type = create(:activity_type, color: "#ABCDEF")
    expect(type.color).to eq("#abcdef")
  end

  it "enforces unique names per user (case-insensitive)" do
    user = create(:user)
    create(:activity_type, user: user, name: "Yoga")
    dup = build(:activity_type, user: user, name: "yoga")

    expect(dup).not_to be_valid
    expect(dup.errors[:name]).to be_present
  end

  it "allows the same name for different users" do
    create(:activity_type, name: "Yoga")
    expect(build(:activity_type, name: "Yoga")).to be_valid
  end
end
