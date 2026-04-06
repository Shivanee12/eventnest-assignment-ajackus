class Api::V1::BookmarksController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_attendee!, only: [:create, :destroy]

  def index
    bookmarks = current_user.bookmarks.includes(:event)
    render json: bookmarks.as_json(include: :event)
  end

  def create
    event = Event.find_by(params[:event_id])
    bookmark = current_user.bookmarks.build(event: event)
    if bookmark.save
      render json: { message: "Event bookmarked successfully", bookmark: bookmark.as_json(include: :event) }, status: :created
    else
      render json: { errors: bookmark.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    bookmark = current_user.bookmarks.find_by(event_id: params[:event_id])
    return render json: { error: "Bookmark not found" }, status: :not_found unless bookmark

    bookmark.destroy
    render json: { message: "Event unbookmarked successfully" }
  end

  private

  def authorize_attendee!
    unless current_user.attendee?
      render json: { error: "Only attendees can manage bookmarks" }, status: :forbidden
    end
  end
end
