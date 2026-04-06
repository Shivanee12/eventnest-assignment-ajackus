require 'rails_helper'

RSpec.describe "Api::V1::Bookmarks", type: :request do
  let(:attendee) { create(:user) }
  let(:organizer) { create(:user, :organizer) }
  let(:event) { create(:event) }

  def auth_headers(user)
    token = user.generate_jwt
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /api/v1/bookmarks" do
    it "returns user's bookmarks" do
      bookmark = create(:bookmark, user: attendee, event: event)

      get "/api/v1/bookmarks", headers: auth_headers(attendee)

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(1)
      expect(data[0]["event"]["id"]).to eq(event.id)
    end

    it "returns empty array when no bookmarks" do
      get "/api/v1/bookmarks", headers: auth_headers(attendee)

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data).to eq([])
    end

    it "requires authentication" do
      get "/api/v1/bookmarks"

      expect(response).to have_http_status(:unauthorized)
    end

    it "requires attendee role" do
      get "/api/v1/bookmarks", headers: auth_headers(organizer)

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data).to eq([])
    end
  end

  describe "POST /api/v1/events/:event_id/bookmark" do
    it "creates a bookmark" do
      post "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

      expect(response).to have_http_status(:created)
      data = JSON.parse(response.body)
      expect(data["message"]).to eq("Event bookmarked successfully")
      expect(data["bookmark"]["event"]["id"]).to eq(event.id)
    end

    it "returns error for non-existent event" do
      post "/api/v1/events/999/bookmark", headers: auth_headers(attendee)

      expect(response).to have_http_status(:not_found)
      data = JSON.parse(response.body)
      expect(data["error"]).to eq("Event not found")
    end

    it "prevents duplicate bookmarks" do
      create(:bookmark, user: attendee, event: event)

      post "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

      expect(response).to have_http_status(:unprocessable_entity)
      data = JSON.parse(response.body)
      expect(data["errors"]).to include("User has already been taken")
    end

    it "requires authentication" do
      post "/api/v1/events/#{event.id}/bookmark"

      expect(response).to have_http_status(:unauthorized)
    end

    it "requires attendee role" do
      post "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(organizer)

      expect(response).to have_http_status(:forbidden)
      data = JSON.parse(response.body)
      expect(data["error"]).to eq("Only attendees can manage bookmarks")
    end
  end

  describe "DELETE /api/v1/events/:event_id/bookmark" do
    it "destroys a bookmark" do
      bookmark = create(:bookmark, user: attendee, event: event)

      delete "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["message"]).to eq("Event unbookmarked successfully")
      expect(Bookmark.exists?(bookmark.id)).to be_falsey
    end

    it "returns error when bookmark not found" do
      delete "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

      expect(response).to have_http_status(:not_found)
      data = JSON.parse(response.body)
      expect(data["error"]).to eq("Bookmark not found")
    end

    it "requires authentication" do
      delete "/api/v1/events/#{event.id}/bookmark"

      expect(response).to have_http_status(:unauthorized)
    end

    it "requires attendee role" do
      delete "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(organizer)

      expect(response).to have_http_status(:forbidden)
      data = JSON.parse(response.body)
      expect(data["error"]).to eq("Only attendees can manage bookmarks")
    end
  end
end
