#!/bin/bash

LOG_FILE="/var/log/log_cleanup.log"
LOG_DIR="/var/log"
LOGS="system_monitor disk_monitor service_monitor backup"
RETENTION_DAYS=30
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
DATE_TAG=$(date "+%Y-%m-%d_%H-%M-%S")

for NAME in $LOGS 
do
	FILE="$LOG_DIR/$NAME.log"
	find "$LOG_DIR" -maxdepth 1 -name "$NAME.log.*.gz" -mtime +"$RETENTION_DAYS" -delete

	if [ ! -s "$FILE" ]
	then
		echo "$TIMESTAMP INFO: $FILE is empty or missing, skipped" >> "$LOG_FILE"
		continue
	fi

	if gzip -c "$FILE" > "$FILE.$DATE_TAG.gz"
	then
		truncate -s 0 "$FILE"
	        echo "$TIMESTAMP INFO: $FILE archived to $FILE.$DATE_TAG.gz and emptied" >> "$LOG_FILE"
	else
	        echo "$TIMESTAMP ERROR: failed to archive $FILE" >> "$LOG_FILE"
	fi
done


