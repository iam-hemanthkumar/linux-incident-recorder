#!/bin/bash
interval="${INTERVAL:-5}"    # use INTERVAL if set, otherwise 5

while true; do
    echo "app is running and time: $(TZ='Asia/Kolkata' date +'%T %Z')"
    sleep "$interval" || exit 1    # invalid value makes sleep fail, so exit with error
done
