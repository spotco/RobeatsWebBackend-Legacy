class AddNakedScoreToMatchEndEvtPlayer < ActiveRecord::Migration[5.1]
  def change
    add_column :match_end_evt_players, :naked_score, :float
  end
end
