#!/bin/sh
SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"

date >> $SPLOG_FILE
echo "$1" >> $SPLOG_FILE