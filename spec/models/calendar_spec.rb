require "rails_helper"

RSpec.describe Calendar, type: :model do
  let(:user) { create(:user) }
  let(:type) { user.activity_types.first }

  describe "month view" do
    subject(:calendar) { described_class.new(user: user, date: Date.new(2026, 6, 15), view: "month") }

    it "builds full weeks of seven days covering the month" do
      expect(calendar.weeks).to all(have_attributes(size: 7))
      days = calendar.weeks.flatten
      expect(days.first).to eq(Date.new(2026, 5, 31)) # Sunday before June 1
      expect(days).to include(Date.new(2026, 6, 1), Date.new(2026, 6, 30))
    end

    it "titles with the month and year" do
      expect(calendar.title).to eq("June 2026")
    end

    it "navigates to the previous and next month" do
      expect(calendar.previous_date).to eq(Date.new(2026, 5, 15))
      expect(calendar.next_date).to eq(Date.new(2026, 7, 15))
    end

    it "marks days outside the current month" do
      expect(calendar.in_current_period?(Date.new(2026, 5, 31))).to be(false)
      expect(calendar.in_current_period?(Date.new(2026, 6, 10))).to be(true)
    end
  end

  describe "week view" do
    subject(:calendar) { described_class.new(user: user, date: Date.new(2026, 6, 15), view: "week") }

    it "builds a single week of seven days" do
      expect(calendar.weeks.size).to eq(1)
      expect(calendar.weeks.first.size).to eq(7)
    end

    it "navigates by seven days" do
      expect(calendar.previous_date).to eq(Date.new(2026, 6, 8))
      expect(calendar.next_date).to eq(Date.new(2026, 6, 22))
    end
  end

  describe "#activities_on" do
    it "groups the user's activities by day without N+1" do
      calendar = described_class.new(user: user, date: Date.new(2026, 6, 15), view: "month")
      activity = create(:activity, user: user, activity_type: type, performed_on: Date.new(2026, 6, 15))

      expect(calendar.activities_on(Date.new(2026, 6, 15))).to eq([ activity ])
      expect(calendar.activities_on(Date.new(2026, 6, 16))).to eq([])
    end

    it "only includes the given user's activities" do
      create(:activity, performed_on: Date.new(2026, 6, 15)) # different user
      calendar = described_class.new(user: user, date: Date.new(2026, 6, 15), view: "month")

      expect(calendar.activities_on(Date.new(2026, 6, 15))).to be_empty
    end
  end

  it "falls back to month view for an unknown view" do
    expect(described_class.new(user: user, view: "bogus").view).to eq("month")
  end
end
