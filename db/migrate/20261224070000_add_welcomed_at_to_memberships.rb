# A new member sees a welcome page once. Everyone who is already a member knows the site, so they are marked as
# welcomed now and never see it.
class AddWelcomedAtToMemberships < ActiveRecord::Migration[8.0]
  def up
    add_column :memberships, :welcomed_at, :datetime
    execute "UPDATE memberships SET welcomed_at = CURRENT_TIMESTAMP"
  end

  def down
    remove_column :memberships, :welcomed_at
  end
end
