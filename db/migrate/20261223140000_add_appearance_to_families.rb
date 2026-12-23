# Each family chooses its own look: an accent color, a background color, a logo and a favicon. The images live in
# the database, so a site needs no file disk or object storage to hold them.
class AddAppearanceToFamilies < ActiveRecord::Migration[8.0]
  def change
    add_column :families, :accent, :string
    add_column :families, :background, :string
    create_table :family_assets do |t|
      t.references :family, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :content_type, null: false
      t.binary :data, null: false
      t.timestamps
    end
    add_index :family_assets, %i[family_id kind], unique: true
  end
end
