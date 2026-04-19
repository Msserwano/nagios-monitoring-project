#!/bin/bash
USAGE=$(df / | grep / | awk '{print $5}' | sed 's/%//')

if [ $USAGE -ge 90 ]; then
  echo "CRITICAL - Disk usage is ${USAGE}%"
  exit 2
elif [ $USAGE -ge 75 ]; then
  echo "WARNING - Disk usage is ${USAGE}%"
  exit 1
else
  echo "OK - Disk usage is ${USAGE}%"
  exit 0
fi
