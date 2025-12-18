class CreateNoteskins < ActiveRecord::Migration[5.1]
  def change
    add_column :players, :note_basecolor1, :int, :default => 1303294
    add_column :players, :note_basecolor2, :int, :default => 1303294
    add_column :players, :note_basecolor3, :int, :default => 1303294
    add_column :players, :note_basecolor4, :int, :default => 1303294
    add_column :players, :note_fevercolor1, :int, :default => 16774239
    add_column :players, :note_fevercolor2, :int, :default => 16774239
    add_column :players, :note_fevercolor3, :int, :default => 16774239
    add_column :players, :note_fevercolor4, :int, :default => 16774239
    add_column :players, :note_fevericon, :int, :default => 0
  end
end