#!/bin/bash

LOG_FILE="/var/log/disk_monitor.log"
THRESHOLD=80
VG_NAME="vg_data"
LV_PATH="/dev/vg_data/lv_data"
LV_MOUNT="/data"
EXTEND_SIZE="1G"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

extend_lv() {
	FREE_MB=$(vgs --noheadings --units m --nosuffix -o vg_free "$VG_NAME" | tr -d '<> ' | awk '{print int($1)}')

	if [ "$FREE_MB" -ge 1024 ]
	then
		if lvextend -r -L +"$EXTEND_SIZE" "$LV_PATH" >> "$LOG_FILE" 2>&1
		then
			echo "$TIMESTAMP INFO: $LV_PATH extended by $EXTEND_SIZE" >> "$LOG_FILE"
		else
			echo "$TIMESTAMP ERROR: failed to extend $LV_PATH" >> "$LOG_FILE"
		fi
	else
		echo "$TIMESTAMP ERROR: no free space left in $VG_NAME" >> "$LOG_FILE"
	fi
}

df -h --output=target,pcent -x tmpfs -x devtmpfs -x efivarfs | tail -n +2 | while read MOUNT USAGE
do

PERCENT=${USAGE%\%}

if [ "$PERCENT" -ge "$THRESHOLD" ]
then
	echo "$TIMESTAMP WARNING: $MOUNT is at ${PERCENT}%" >> "$LOG_FILE"
	
	if [ "$MOUNT" = "$LV_MOUNT" ]
	then
		extend_lv
	fi
else
        echo "$TIMESTAMP OK: $MOUNT is at ${PERCENT}%" >> "$LOG_FILE"
    fi
done


