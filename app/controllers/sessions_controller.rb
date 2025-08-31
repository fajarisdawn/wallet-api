# app/controllers/sessions_controller.rb
class SessionsController < ApplicationController
  before_action :authorize_request, except: [ :create ]
  before_action :getUser

  def create
    if @user.present?
      token = JsonWebToken.encode(user_id: @user.id)
      signin(@user, token)
    else
      unless params[:user][:username].nil? && params[:user][:password].nil?
        newUser = User.new(
          username: params[:user][:username],
          password: params[:user][:password],
          last_login_at: Time.now,
          token: token
        )
        if newUser.save
          token = JsonWebToken.encode(user_id: newUser.id)
          signin(newUser, token) if newUser.present?
        else
          renderResponse(422, newUser.errors.full_messages, false, :unprocessable_content, nil)
        end
      else
        renderResponse(422, "Invalid password and username", false, :unprocessable_content, nil)
      end
    end
  end

  def destroy
    if @user.present?
      if @user.update(
        token: "",
        last_logout_at: Time.now
      )
        renderResponse(200, "Logout success", true, :ok, nil)
      else
        renderResponse(400, @current_user.errors.full_messages, true, :unprocessable_content, nil)
      end
    end
  end

  private

  def signin(user, token)
    if user&.authenticate(params[:user][:password])
      user.update({ token: token })
      add_headers(token)
      renderResponse(200, "Logged in success", true, :ok, params[:user])
    else
      renderResponse(401, "Invalid password and username", false, :unauthorized, nil)
    end
  end

  def add_headers(token)
    response.header["Token"] = "Bearer #{token}"
    response.header["expired"] = "#{24.hours.from_now.strftime('%m-%d-%Y %H:%M')}"
  end

  def getUser
    user = User.find_by(username: params[:user][:username])
    @user = user
  end

  def signin_params
    params.require(:user).permit(:username, :password, :login_at)
  end
end
