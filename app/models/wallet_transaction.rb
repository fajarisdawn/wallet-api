# app/models/wallet_transaction.rb
class WalletTransaction < ApplicationRecord
  # Associations
  belongs_to :wallet
  has_one :stock_asset, dependent: :destroy

  # Validations
  validates :amount, presence: true, numericality: { other_than: 0 }
  validates :transaction_type, presence: true
  validates :wallet, presence: true
  validates :stock_symbol, presence: false
  validates :buy_price, presence: false
  validates :sell_price, presence: false

  validate :validate_amount_based_on_transaction_type

  private

  def validate_amount_based_on_transaction_type
    if transaction_type == "credit" && amount < 0
      errors.add(:amount, "must be positive for credit transactions")
    elsif transaction_type == "debit" && amount > 0
      errors.add(:amount, "must be negative for debit transactions")
    end
  end
end
