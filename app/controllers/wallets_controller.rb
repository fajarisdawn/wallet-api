class WalletsController < ApplicationController
    before_action :authorize_request  # Ensure JWT-based authorization

    # Action to create a wallet for the current user
    def create
      begin
        wallet = Wallet.new(wallet_params)
        wallet.owner = @current_user  # Set the owner of the wallet to the current user

        if wallet.save
          renderResponse(201, "Success fetch wallet", true, :created, wallet)
        else
          renderResponse(422, wallet.errors.full_messages, false, :unprocessable_content, nil)
        end
      rescue ActiveRecord::RecordNotUnique
        renderResponse(422, "You can only have one wallet", false, :unprocessable_content, nil)
      end
    end

    # Action to retrieve the current user's wallet
    def get
      wallet = Wallet.find_by(owner: @current_user)
      if wallet
        renderResponse(200, "Success fetch wallet", true, :ok, wallet.as_json(include: :stock_assets))
      else
        renderResponse(404, "Wallet not found", false, :not_found, nil)
      end
    end

    private

    # Strong parameters for wallet creation
    def wallet_params
      params.require(:wallet).permit(:balance)
    end
end
