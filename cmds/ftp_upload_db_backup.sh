#!/bin/sh
SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"
HOST=''
USER=''
PASSWD=''
LOCALFILE="public/robeats_db_prod.psql"
hostname="$(dig +short myip.opendns.com @resolver1.opendns.com)"
DIR="public_html/robeats_db_backup/$hostname/"
REMOTEFILE="public_html/robeats_db_backup/$hostname/robeats_db_prod_$1_$2.psql"

date >> $SPLOG_FILE
echo "beginning ftp upload" >> $SPLOG_FILE
echo $REMOTEFILE >> $SPLOG_FILE
stat --format=%s $LOCALFILE >> $SPLOG_FILE

ftp -n $HOST <<END_SCRIPT
quote USER $USER
quote PASS $PASSWD
mkdir $DIR
quit
END_SCRIPT

ftp -n $HOST <<END_SCRIPT
quote USER $USER
quote PASS $PASSWD
put $LOCALFILE $REMOTEFILE
quit
END_SCRIPT

date >> $SPLOG_FILE
echo "ftp upload finished" >> $SPLOG_FILE

exit 0