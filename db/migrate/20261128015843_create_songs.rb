class CreateSongs < ActiveRecord::Migration[8.0]
  def change
    create_table :songs do |t|
      t.string :title
      t.string :artist
      t.integer :release_year
      t.string :youtube_url
      t.text :description

      t.timestamps
    end
  end
end
