require "rails_helper"

RSpec.describe User, type: :model do
  it "seeds the default activity types after creation" do
    user = create(:user)

    expect(user.activity_types.count).to eq(ActivityType::DEFAULTS.size)
    expect(user.activity_types.pluck(:name)).to include("Running", "Cycling", "Swimming")
  end

  it "destroys dependent activities and activity types" do
    user = create(:user)
    create(:activity, user: user, activity_type: user.activity_types.first)

    expect { user.destroy }.to change(Activity, :count).by(-1)
    expect(ActivityType.where(user_id: user.id)).to be_empty
  end

  it "normalizes the email address" do
    user = create(:user, email_address: "  MixedCase@Example.COM ")
    expect(user.email_address).to eq("mixedcase@example.com")
  end
end
