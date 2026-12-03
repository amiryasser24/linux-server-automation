#!/bin/bash

LOG_FILE="/var/log/backup.log"
BACKUP_DIR="/backup"
SOURCES="/data/web /etc/nginx /etc/ssh/sshd_config /etc/fstab"
RETENTION=7
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
DATE_TAG=$(date "+%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="$BACKUP_DIR/backup_$DATE_TAG.tar.gz"

if ! mountpoint -q "$BACKUP_DIR"
then
	echo "$TIMESTAMP ERROR: $BACKUP_DIR is not mounted" >> "$LOG_FILE"
	exit 1
fi

if tar -czf "$BACKUP_FILE" $SOURCES >> "$LOG_FILE" 2>&1
then
	echo "$TIMESTAMP INFO: backup created $BACKUP_FILE" >> "$LOG_FILE"
else
	echo "$TIMESTAMP ERROR: backup failed" >> "$LOG_FILE"
    exit 1
fi

ls -1t "$BACKUP_DIR"/backup_*.tar.gz | tail -n +$((RETENTION + 1)) | xargs -r rm -f

echo "$TIMESTAMP INFO: retention applied, keeping last $RETENTION backups" >> "$LOG_FILE"

