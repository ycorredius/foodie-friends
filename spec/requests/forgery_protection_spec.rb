require "rails_helper"

# The test environment turns forgery protection off, so these specs turn it on.
RSpec.describe "Forgery protection", type: :request do
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  let(:user) { create(:user) }
  let(:credentials) { {email_address: user.email_address, password: "password123"} }

  def page_token(path)
    get path
    Nokogiri::HTML(response.body).at_css("meta[name=csrf-token]")["content"]
  end

  def sign_in(token: page_token(new_session_path), headers: {})
    post session_path, params: credentials, headers: {"X-CSRF-Token" => token}.merge(headers)
  end

  describe "web app" do
    it "rejects sign-in without a token" do
      expect { post session_path, params: credentials }.not_to change { user.sessions.count }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "accepts sign-in with a token" do
      sign_in
      expect(response).to redirect_to(root_url)
    end

    it "rejects a valid token sent from another site" do
      sign_in(headers: {"Origin" => "https://evil.example"})
      expect(response).to have_http_status(:unprocessable_content)
      expect(user.sessions).to be_empty
    end

    it "rejects sign-up without a token" do
      params = {user: {first_name: "New", last_name: "User", email_address: "new@example.com",
                       password: "password123", password_confirmation: "password123"}}
      expect { post registration_path, params: params }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "rejects sign-out without a token" do
      sign_in
      expect { delete session_path }.not_to change(Session, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "stops accepting the signed-out page's token after sign-in" do
      old_token = page_token(new_session_path)
      sign_in(token: old_token)
      expect { delete session_path, headers: {"X-CSRF-Token" => old_token} }.not_to change(Session, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "stops accepting the signed-in page's token after sign-out" do
      sign_in
      token = page_token(root_path)
      delete session_path, headers: {"X-CSRF-Token" => token}
      expect(response).to redirect_to(new_session_path)
      sign_in(token: token)
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "JSON API" do
    it "ignores the web app's session cookie" do
      sign_in
      get root_path
      expect(response).to have_http_status(:ok)

      get "/api/v1/me"
      expect(response).to have_http_status(:unauthorized)
      patch "/api/v1/me", params: {user: {first_name: "Forged"}}, as: :json
      expect(response).to have_http_status(:unauthorized)
      expect(user.reload.first_name).to eq("Test")
    end

    it "accepts a bearer token without a CSRF token" do
      token = user.sessions.create!.token
      patch "/api/v1/me", params: {user: {first_name: "Renamed"}}, headers: {"Authorization" => "Bearer #{token}"}, as: :json
      expect(response).to have_http_status(:ok)
      expect(user.reload.first_name).to eq("Renamed")
    end
  end
end
