SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"
PGSQL_DATA_FOLDER="/var/lib/pgsql94/data"

date >> $SPLOG_FILE
echo "beginning basebackup download" >> $SPLOG_FILE

date >> $SPLOG_FILE
echo "beginning basebackup restore" >> $SPLOG_FILE
sudo service postgresql94 stop
sudo -u postgres rm -rf $PGSQL_DATA_FOLDER
sudo -u postgres mkdir $PGSQL_DATA_FOLDER
sudo pg_basebackup94 -h 127.0.0.1 -D $PGSQL_DATA_FOLDER --xlog-method=stream --checkpoint=fast -U spotco -v -P
sudo chown -R postgres $PGSQL_DATA_FOLDER
sudo chmod 700 -R $PGSQL_DATA_FOLDER
sudo service postgresql94 start
date >> $SPLOG_FILE
echo "finished basebackup restore" >> $SPLOG_FILE