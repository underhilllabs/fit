require "rails_helper"

RSpec.describe "ActivityTypes", type: :request do
  let(:user) { create(:user) }

  it "requires authentication" do
    get activity_types_path
    expect(response).to redirect_to(new_session_path)
  end

  describe "when signed in" do
    before { sign_in(user) }

    it "lists only the current user's types" do
      mine = create(:activity_type, user: user, name: "Bouldering")
      theirs = create(:activity_type, name: "Rowing")

      get activity_types_path
      expect(response.body).to include("Bouldering")
      expect(response.body).not_to include("Rowing")
    end

    it "creates a color-coded type" do
      expect {
        post activity_types_path, params: { activity_type: { name: "Pilates", color: "#10b981", icon: "🧘" } }
      }.to change(user.activity_types, :count).by(1)
      expect(response).to redirect_to(activity_types_path)
    end

    it "rejects an invalid color" do
      post activity_types_path, params: { activity_type: { name: "Bad", color: "notacolor" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "cannot edit another user's type" do
      theirs = create(:activity_type)
      get edit_activity_type_path(theirs)
      expect(response).to have_http_status(:not_found)
    end
  end
end
