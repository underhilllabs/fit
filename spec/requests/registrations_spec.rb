require "rails_helper"

RSpec.describe "Registrations", type: :request do
  it "creates a user, seeds their activity types, and signs them in" do
    expect {
      post registration_path, params: {
        user: { email_address: "newbie@example.com", password: "password123", password_confirmation: "password123" }
      }
    }.to change(User, :count).by(1)

    user = User.find_by(email_address: "newbie@example.com")
    expect(user.activity_types.count).to eq(ActivityType::DEFAULTS.size)
    expect(response).to redirect_to(root_url)

    # Session cookie was set: a follow-up request is authenticated.
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "re-renders the form on invalid input" do
    post registration_path, params: { user: { email_address: "bad", password: "x", password_confirmation: "y" } }
    expect(response).to have_http_status(:unprocessable_content)
  end
end
