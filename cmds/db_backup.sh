PSQL_DB_FILE="public/robeats_db_prod.psql"
SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"

date >> $SPLOG_FILE
echo "beginning pg_dump" >> $SPLOG_FILE

rm $PSQL_DB_FILE
pg_dump -v -o -F c -U spotco -h localhost robeats_db_prod -f $PSQL_DB_FILE --exclude-table-data="player_song_stats" --exclude-table-data="song_shop_purchases" --exclude-table-data="daily_mission_progresses" --exclude-table-data="match_end_evts" --exclude-table-data="match_end_evt_players" --exclude-table-data="player_equipped_dances" --exclude-table-data="weekly_mission_progresses" --exclude-table-data="player_loadouts" --exclude-table-data="gear_shop_purchases" --exclude-table-data="dance_shop_sales" --exclude-table-data="player_equipped_elements" --exclude-table-data="report_events" --exclude-table-data="web_npc_visits" --exclude-table-data="server_instances"

date >> $SPLOG_FILE
echo "pg_dump finished" >> $SPLOG_FILE