#!/bin/bash
echo -e "QueryId\tDataScanned\tRecordsMatched"
PROFILE=${1:-"tam-demo"}
REGION=${2:-"us-west-2"}
LOG_GROUP=${3:-"/aws/lambda/my-function"}
DATE_FROM=${4:-"2026-05-01"}
DATE_TO=${5:-"2026-05-07"}
MAX_ITEMS=${6:-1000}
FROM_EPOCH=$(date -j -f "%Y-%m-%d" "$DATE_FROM" "+%s" 2>/dev/null || echo "0")000
TO_EPOCH=$(date -j -f "%Y-%m-%d" "$DATE_TO" "+%s" 2>/dev/null || echo "9999999999")000
aws logs describe-queries --profile "$PROFILE" --region "$REGION" --max-items "$MAX_ITEMS" --log-group-name "$LOG_GROUP" --query "queries[?createTime >= \`$FROM_EPOCH\` && createTime <= \`$TO_EPOCH\`].queryId" --output text | tr '\t' '\n' | while read query_id; do
  [ -n "$query_id" ] && {
    stats=$(aws logs get-query-results --profile "$PROFILE" --region "$REGION" --query-id "$query_id" --query "statistics" --output json 2>/dev/null)
    echo -e "$query_id\t$(echo "$stats" | jq -r ".bytesScanned // 0")\t$(echo "$stats" | jq -r ".recordsMatched // 0")"
  }
done
