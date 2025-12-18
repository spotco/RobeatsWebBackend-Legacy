class CreateWeeklyLeaderboards < ActiveRecord::Migration[5.1]
  def change
    create_table :weekly_leaderboards do |t|
      t.timestamps
    end
    add_reference :weekly_leaderboards, :song_database, foreign_key: true
    add_column :weekly_leaderboards, :leaderboard_id, :int, :default => 0
    add_column :weekly_leaderboards, :week_id, :int, :default => 0
    add_column :weekly_leaderboards, :entry_cost, :int, :default => 0
    add_column :weekly_leaderboards, :entry_cost_type, :int, :default => 0
    add_column :weekly_leaderboards, :weekly_leaderboard_participations_count, :int, :default => 0
    
    add_index :weekly_leaderboards, [:week_id,:leaderboard_id], unique: true, :name => "w_leaderboards_week_l_id"
    
    create_table :weekly_leaderboard_participations do |t|
      t.timestamps
    end
    add_reference :weekly_leaderboard_participations, :player, foreign_key: true
    add_reference :weekly_leaderboard_participations, :weekly_leaderboard, foreign_key: true, index: { name: "index_w_leaderboard_p_on_w_leaderboard_id" }
    add_column :weekly_leaderboard_participations, :best_score, :int, :default => 0
    add_column :weekly_leaderboard_participations, :best_gearmult, :float, :default => 0
    add_column :weekly_leaderboard_participations, :best_accuracy, :float, :default => 0
    add_column :weekly_leaderboard_participations, :best_gearpower, :int, :default => 0
    add_column :weekly_leaderboard_participations, :attempts, :int, :default => 0
    add_column :weekly_leaderboard_participations, :is_valid, :boolean, :default => true
    add_column :weekly_leaderboard_participations, :reward_claimed, :boolean, :default => false
    
    add_index :weekly_leaderboard_participations, [:player_id,:weekly_leaderboard_id], unique: true, :name => "w_leaderboard_participations_player_l_id"
  end
end
