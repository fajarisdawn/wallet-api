class WalletTransactionsController < ApplicationController
  before_action :authorize_request
  before_action :set_wallet

  def list
    if @wallet.present?
      transactions = @wallet.wallet_transactions.order(created_at: :desc)
      renderResponse(200, "Successed fetch transcations", true, :ok, transactions.as_json(include: :stock_asset))

      # school.to_json(include: { head_office: { include :class_rooms } })
    else
      renderResponse(422, "You don't have any wallet, please create one", false, :unprocessable_content, nill)
    end
  end

  def create
    # Dynamically find the class based on transaction type

    transaction_type = params[:transaction_type].capitalize + "Transaction"
    transaction_class = transaction_type.constantize

    # Check if the class exists and inherits from WalletTransaction
    unless transaction_class && transaction_class < WalletTransaction
      renderResponse(422, "Invalid transaction type", false, :unprocessable_content, nil)
      return
    end


    case transaction_type
    when "DebitTransaction"
      @wallet.update(
        balance: @wallet.balance - params[:amount]
      )

      transaction = transaction_class.new({
        wallet: @wallet,
        transaction_type: params[:transaction_type],
        amount: params[:amount]
        # stock_symbol: params[:stock_symbol],
        # buy_price: params[:buy_price],
        # sell_price: params[:sell_price]
      })
      if transaction.save
        stock = StockAsset.new(wallet: @wallet, wallet_transaction: transaction, stock_symbol: params[:stock_symbol], buy_price: params[:buy_price], equity: params[:amount])
        if stock.save
          renderResponse(200, "#{params[:transaction_type].capitalize} Transaction successful", true, :ok, transaction)
        else
          renderResponse(422, stock.errors.full_messages, false, :unprocessable_content, nil)
        end
      else
        renderResponse(422, transaction.errors.full_messages, false, :unprocessable_content, nil)
      end
    when "CreditTransaction"
      transaction = transaction_class.new(transaction_params.merge(wallet: @wallet, transaction_type: params[:transaction_type]))
      if transaction.save
        @wallet.update(
          balance: @wallet.balance + params[:amount]
        )
        renderResponse(200, "#{params[:transaction_type].capitalize} Transaction successful", true, :ok, transaction)
      else
        renderResponse(422, transaction.errors.full_messages, false, :unprocessable_content, nil)
      end
    when "TransferTransaction"
      target_wallet = Wallet.find_by_id(params[:target_wallet_id])
      transaction = transaction_class.new(transaction_params.merge(wallet: @wallet, transaction_type: params[:transaction_type]))
      debit_transaction = CreditTransaction.new(transaction_params.merge(wallet: target_wallet, transaction_type: "credit"))
      @wallet.update(
        balance: Integer(@wallet.balance) - params[:amount]
      )
      target_wallet.update(
        balance: Integer(target_wallet.balance) + params[:amount]
      )

      if transaction.save && debit_transaction.save
        renderResponse(200, "Transaction successful", true, :ok, transaction)
      else
        renderResponse(422, transaction.errors.full_messages, false, :unprocessable_content, nil)
      end
    end
  end

  private

  def transaction_params
    # Ensure transaction_type is permitted
    params.permit(:amount, :source_wallet_id, :target_wallet_id, :transaction_type, :stock_symbol, :buy_price, :sell_price)
  end

  def set_wallet
    @wallet = Wallet.find_by(owner: @current_user)
    renderResponse(404, "Wallet not found", false, :not_found, nil) unless @wallet
  end
end
