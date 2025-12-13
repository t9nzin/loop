class RemoveRecoverableFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :reset_password_token
    remove_column :users, :reset_password_sent_at
  end
end
