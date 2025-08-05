#!/bin/bash
STAGE_TYPE=$1
BOT_TOKEN="7415721712:AAHX2N9d3z1lccXNlgn0E61cM2ZoEOWqoew"
CHAT_ID="895117639"

sleep 5

if [ "$CI_JOB_STATUS" == "success" ]; then
  MESSAGE="$STAGE_TYPE  $CI_JOB_NAME SUCCESS ✅ $CI_PROJECT_URL/pipelines"
else
  MESSAGE="$STAGE_TYPE $CI_JOB_NAME ERROR 🚫 $CI_PROJECT_URL/pipelines"
fi

curl -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" -d chat_id=$CHAT_ID -d text="$MESSAGE"
