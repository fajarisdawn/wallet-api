class UsersController < ApplicationController
  before_action :authorize_request
  before_action :find_user, except: %i[index]

  def index
    users = User.select(:id, :username)  # Only select id and username
    unless users.nil?
      renderResponse(200, "Success fetch users", true, :ok, users)
    else
      renderResponse(422, "Failed fetch users", true, :unprocessable_entity, nil)
    end
  end

  private

  def find_user
    @user = User.find_by_username!(params[:_username])
    rescue ActiveRecord::RecordNotFound
      renderResponse(404, @user.errors.full_message, :not_foound, nil)
  end

  def user_params
    params.permit(
      :username, :password, :password_confirmation
    )
  end
end
