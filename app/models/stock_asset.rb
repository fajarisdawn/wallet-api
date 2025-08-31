class StockAsset < ApplicationRecord
  belongs_to :wallet
  belongs_to :wallet_transaction, class_name: "WalletTransaction", foreign_key: "wallet_transaction_id"
end
