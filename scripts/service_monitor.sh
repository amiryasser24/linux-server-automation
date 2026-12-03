#!/bin/bash

LOG_FILE="/var/log/service_monitor.log"
SERVICE="nginx"
MAX_ATTEMPTS=3
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

if systemctl is-active --quiet "$SERVICE"
then
	echo "$TIMESTAMP OK: $SERVICE is running" >> "$LOG_FILE"
else
	echo "$TIMESTAMP ERROR: $SERVICE is not running" >> "$LOG_FILE"

	ATTEMPT=1

	while [ "$ATTEMPT" -le "$MAX_ATTEMPTS" ]
	do
		echo "$TIMESTAMP INFO: restart attempt $ATTEMPT of $MAX_ATTEMPTS" >> "$LOG_FILE"
		systemctl start "$SERVICE"
		sleep 5 

		if systemctl is-active --quiet "$SERVICE"
		then
			 echo "$TIMESTAMP INFO: $SERVICE started successfully on attempt $ATTEMPT" >> "$LOG_FILE"
            	exit 0
        	fi
		ATTEMPT=$((ATTEMPT + 1))
	done
	echo "$TIMESTAMP ERROR: failed to start $SERVICE after $MAX_ATTEMPTS attempts" >> "$LOG_FILE"
  	exit 1
fi




