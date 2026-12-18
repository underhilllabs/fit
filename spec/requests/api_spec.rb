require "rails_helper"

RSpec.describe "Android API", type: :request do
  let(:user) { create(:user) }
  let(:credentials) { { email_address: user.email_address, password: "password123" } }
  let(:headers) do
    post "/api/session", params: credentials, as: :json
    { "Authorization" => "Bearer #{response.parsed_body.fetch("token")}" }
  end

  it "requires a valid mobile session and revokes it on sign out" do
    post "/api/session", params: credentials.merge(password: "wrong"), as: :json
    expect(response).to have_http_status(:unauthorized)
    get "/api/activities"
    expect(response).to have_http_status(:unauthorized)
    delete "/api/session", headers: headers
    expect(response).to have_http_status(:no_content)
    get "/api/activities", headers: headers
    expect(response).to have_http_status(:unauthorized)
  end

  it "accepts the mobile token alongside proxy authentication" do
    basic = { "Authorization" => ActionController::HttpAuthentication::Basic.encode_credentials("gate", "pass") }
    get "/api/activities", headers: basic
    expect(response).to have_http_status(:unauthorized)

    token = headers.fetch("Authorization").delete_prefix("Bearer ")
    protected_headers = basic.merge("X-Fitly-Token" => token)
    get "/api/activities", params: { date: "2026-06-27" }, headers: protected_headers
    expect(response).to have_http_status(:ok)
    delete "/api/session", headers: protected_headers
    expect(response).to have_http_status(:no_content)
    get "/api/activities", headers: protected_headers
    expect(response).to have_http_status(:unauthorized)
  end

  it "returns the goal setting for each type and keeps excluded activities visible" do
    included = user.activity_types.first
    sauna = user.activity_types.create!(name: "Sauna", color: "#f90", counts_toward_goal: false)
    session = create(:activity, user: user, activity_type: sauna)

    get "/api/activities", headers: headers, params: { date: session.performed_on.iso8601 }

    types = response.parsed_body.fetch("types").index_by { |type| type.fetch("id") }
    expect(types.fetch(included.id).fetch("counts_toward_goal")).to be(true)
    expect(types.fetch(sauna.id).fetch("counts_toward_goal")).to be(false)
    expect(response.parsed_body.fetch("activities").pluck("id")).to eq([ session.id ])
  end

  it "shares weekly data and edits with the web account" do
    type = user.activity_types.first
    data = { activity_type_id: type.id, performed_on: "2026-06-21", duration_minutes: 15 }
    post "/api/activities", headers: headers, params: { activity: data }, as: :json
    expect(response).to have_http_status(:no_content)
    activity = user.activities.sole
    put "/api/activities/#{activity.id}", headers: headers, params: { activity: { duration_minutes: 20 } }, as: :json
    create(:activity, performed_on: activity.performed_on)
    create(:activity, user: user, activity_type: type, performed_on: "2026-06-28")
    get "/api/activities", headers: headers, params: { date: "2026-06-27" }
    expect(response.parsed_body["activities"].pluck("duration_minutes")).to eq([ 20 ])
    expect(response.parsed_body["goal"]).to eq(user.weekly_minutes_goal)
    expect(response.parsed_body["types"].pluck("id")).to include(type.id)
    delete "/api/activities/#{activity.id}", headers: headers
    expect(user.activities.exists?(activity.id)).to be(false)
  end

  it "rejects another user's activities and types" do
    other = create(:activity)
    delete "/api/activities/#{other.id}", headers: headers
    expect(response).to have_http_status(:not_found)
    post "/api/activities", headers: headers, as: :json,
      params: { activity: { activity_type_id: other.activity_type_id, performed_on: "2026-06-21" } }
    expect(response).to have_http_status(:unprocessable_content)
  end
end
