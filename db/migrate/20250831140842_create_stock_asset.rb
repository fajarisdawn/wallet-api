class CreateStockAsset < ActiveRecord::Migration[8.0]
  def change
    create_table :stock_assets do |t|
      t.references :wallet, null: false, foreign_key: true
      t.references :wallet_transaction, null: false, foreign_key: true
      t.string :stock_symbol
      t.decimal :buy_price
      t.decimal :sell_price
      t.decimal :equity

      t.timestamps
    end
  end
end
