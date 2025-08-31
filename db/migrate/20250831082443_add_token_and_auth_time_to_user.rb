class AddTokenAndAuthTimeToUser < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :token, :string
    add_column :users, :last_login_at, :datetime
    add_column :users, :last_logout_at, :datetime
  end
end
