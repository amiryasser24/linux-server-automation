#!/bin/bash

if [ -z "$1" ]
then
    echo "Usage: sudo $0 <path-to-yaml-file>"
    exit 1
fi

YAML_FILE="$1"

if [ "$(id -u)" -ne 0 ]
then
    echo "Error: run this script with sudo"
    exit 1
fi

if ! command -v yq &> /dev/null
then
    echo "Error: yq is not installed"
    exit 1
fi

if [ ! -f "$YAML_FILE" ]
then
    echo "Error: file not found: $YAML_FILE"
    exit 1
fi

yq '.groups[] | .name as $g | .users[] | $g + " " + .name + " " + .shell' "$YAML_FILE" | while read -r group user shell
do

	if ! getent group "$group" > /dev/null
	then
		groupadd "$group"
		echo "Group created: $group"
	else
		echo "Group exists: $group"
	fi

	if id "$user" &> /dev/null
       	then
        	echo "User exists, skipping: $user"
        continue
    	fi

useradd -m -s "$shell" -G "$group" "$user"
password=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 12)
echo "$user:$password" | chpasswd
chage -d 0 "$user"
echo "User created: $user (group: $group) - temporary password: $password"
done












