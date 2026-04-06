require "rails_helper"

RSpec.describe Api::V1::EventsController, type: :request do
  let(:organizer) { create(:user, :organizer) }
  let(:attendee) { create(:user) }

  def auth_headers(user)
    token = user.generate_jwt
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /api/v1/events" do
    it "returns published upcoming events" do
      create(:event, status: "published", starts_at: 1.week.from_now, ends_at: 1.week.from_now + 3.hours)
      create(:event, status: "draft", starts_at: 2.weeks.from_now, ends_at: 2.weeks.from_now + 3.hours)

      get "/api/v1/events"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(1)
    end

    it "prevents SQL injection in search parameter" do
      create(:event, title: "Safe Event", status: "published", starts_at: 1.week.from_now)
      create(:event, title: "Draft Event", status: "draft", starts_at: 1.week.from_now)

      # Test SQL injection attempt
      get "/api/v1/events", params: { search: "') OR 1=1 --" }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      # Should return empty array since no events match the literal search term
      expect(data.length).to eq(0)
    end

    it "prevents SQL injection in sort_by parameter" do
      event1 = create(:event, title: "Event A", status: "published", starts_at: 1.week.from_now)
      event2 = create(:event, title: "Event B", status: "published", starts_at: 2.weeks.from_now)

      # Test SQL injection attempt - should be ignored and use default sort
      get "/api/v1/events", params: { sort_by: "1; DROP TABLE users --" }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      # Should return events sorted by default (starts_at ASC)
      expect(data.length).to eq(2)
      expect(data[0]["id"]).to eq(event1.id)
      expect(data[1]["id"]).to eq(event2.id)
    end

    it "allows sorting by whitelisted columns" do
      event1 = create(:event, title: "Zebra Event", status: "published", starts_at: 1.week.from_now)
      event2 = create(:event, title: "Apple Event", status: "published", starts_at: 1.week.from_now)

      # Sort by title ASC
      get "/api/v1/events", params: { sort_by: "title ASC" }
      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data[0]["title"]).to eq("Apple Event")
      expect(data[1]["title"]).to eq("Zebra Event")

      # Sort by title DESC
      get "/api/v1/events", params: { sort_by: "title DESC" }
      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data[0]["title"]).to eq("Zebra Event")
      expect(data[1]["title"]).to eq("Apple Event")
    end

    it "defaults to safe sort when invalid column is provided" do
      event1 = create(:event, title: "Event A", status: "published", starts_at: 1.week.from_now)
      event2 = create(:event, title: "Event B", status: "published", starts_at: 2.weeks.from_now)

      # Invalid column name - should default to starts_at ASC
      get "/api/v1/events", params: { sort_by: "nonexistent_column ASC" }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      # Should default to starts_at ASC ordering
      expect(data[0]["id"]).to eq(event1.id)
      expect(data[1]["id"]).to eq(event2.id)
    end
  end

  describe "GET /api/v1/events/:id" do
    let(:event) { create(:event, user: organizer) }

    it "returns event details" do
      get "/api/v1/events/#{event.id}"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["id"]).to eq(event.id)
      expect(data["title"]).to eq(event.title)
    end

    it "includes bookmark count for organizer" do
      create(:bookmark, event: event)
      create(:bookmark, event: event)

      get "/api/v1/events/#{event.id}", headers: auth_headers(organizer)

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["bookmark_count"]).to eq(2)
    end

    it "does not include bookmark count for non-organizer" do
      create(:bookmark, event: event)

      get "/api/v1/events/#{event.id}", headers: auth_headers(attendee)

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data).not_to have_key("bookmark_count")
    end

    it "does not include bookmark count for unauthenticated user" do
      create(:bookmark, event: event)

      get "/api/v1/events/#{event.id}"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data).not_to have_key("bookmark_count")
    end
  end

  describe "POST /api/v1/events" do
    it "creates an event" do
      event_params = {
        event: {
          title: "Test Event",
          description: "A test event",
          venue: "Test Venue, Mumbai",
          starts_at: 1.week.from_now,
          ends_at: 1.week.from_now + 3.hours,
          category: "conference"
        }
      }

      post "/api/v1/events", params: event_params, headers: auth_headers(attendee)

      expect(response).to have_http_status(:created)
    end
  end

  describe "PUT /api/v1/events/:id" do
    it "updates an event" do
      event = create(:event, user: organizer)

      put "/api/v1/events/#{event.id}",
        params: { event: { title: "Updated Title" } },
        headers: auth_headers(organizer)

      expect(response).to have_http_status(:ok)
    end
  end

  describe "DELETE /api/v1/events/:id" do
    it "deletes an event" do
      event = create(:event, user: organizer)

      delete "/api/v1/events/#{event.id}", headers: auth_headers(organizer)

      expect(response).to have_http_status(:no_content)
    end
  end
end
