#!/usr/bin/env bash
# LeanVox Speech-to-Text transcription
# Usage: stt.sh <audio-file> [--async] [--features summary] [--language en]
set -euo pipefail

API_BASE="https://api.leanvox.com"
API_KEY="${LEANVOX_API_KEY:?Set LEANVOX_API_KEY}"

FILE=""
ASYNC=false
FEATURES=""
LANGUAGE=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --async) ASYNC=true; shift;;
    --features) FEATURES="$2"; shift 2;;
    --language) LANGUAGE="$2"; shift 2;;
    -*) echo "Unknown option: $1"; exit 1;;
    *) FILE="$1"; shift;;
  esac
done

[[ -z "$FILE" ]] && echo "Usage: stt.sh <audio-file> [--async] [--features summary]" && exit 1
[[ ! -f "$FILE" ]] && echo "File not found: $FILE" && exit 1

# Build multipart form
CURL_ARGS=(-s -X POST "$API_BASE/v1/audio/transcribe" \
  -H "Authorization: Bearer $API_KEY" \
  -F "file=@$FILE")

[[ -n "$FEATURES" ]] && CURL_ARGS+=(-F "features=$FEATURES")
[[ -n "$LANGUAGE" ]] && CURL_ARGS+=(-F "language=$LANGUAGE")

RESPONSE=$(curl "${CURL_ARGS[@]}")

# Check if async job
JOB_ID=$(echo "$RESPONSE" | jq -r '.job_id // empty')
if [[ -n "$JOB_ID" ]]; then
  echo "Async transcription started: $JOB_ID"
  echo "Check status: curl -H 'Authorization: Bearer $API_KEY' $API_BASE/v1/tts/jobs/$JOB_ID"
else
  echo "$RESPONSE" | jq .
fi
