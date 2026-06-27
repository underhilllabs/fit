require "rails_helper"

RSpec.describe "Activities", type: :request do
  let(:user) { create(:user) }
  let(:type) { user.activity_types.first }

  it "requires authentication" do
    get new_activity_path
    expect(response).to redirect_to(new_session_path)
  end

  describe "when signed in" do
    before { sign_in(user) }

    it "logs an activity and re-renders the calendar via Turbo Stream" do
      expect {
        post activities_path, params: {
          view: "month", date: "2026-06-27",
          activity: { activity_type_id: type.id, performed_on: "2026-06-27", duration_minutes: 30, distance: 5, distance_unit: "km" }
        }, headers: { "Accept" => "text/vnd.turbo-stream.html" }
      }.to change(user.activities, :count).by(1)

      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("turbo-stream action=\"replace\" target=\"calendar\"")
      expect(response.body).to include("turbo-stream action=\"update\" target=\"modal\"")
    end

    it "rejects invalid input with unprocessable status" do
      post activities_path, params: { activity: { performed_on: "", distance_unit: "km" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "updates and destroys the user's own activity" do
      activity = create(:activity, user: user, activity_type: type)

      patch activity_path(activity), params: { activity: { duration_minutes: 99 } }
      expect(activity.reload.duration_minutes).to eq(99)

      expect { delete activity_path(activity) }.to change(user.activities, :count).by(-1)
    end

    it "cannot access another user's activity" do
      others = create(:activity)

      get edit_activity_path(others)
      expect(response).to have_http_status(:not_found)

      expect { delete activity_path(others) }.not_to change(Activity, :count)
      expect(response).to have_http_status(:not_found)
    end
  end
end
