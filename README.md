# CloudWatch Logs Insights History

A shell script to retrieve CloudWatch Logs Insights query history with statistics including data scanned and records matched.

## Features

- Get query history for specific log groups
- Filter by date range
- Show data scanned and records matched for each query
- Tab-separated output for easy processing
- Configurable AWS profile and region
- Configurable maximum number of queries to retrieve

## Prerequisites

- AWS CLI installed and configured
- `jq` command-line JSON processor
- Appropriate AWS permissions for CloudWatch Logs

## Usage

```bash
./log-insights-history.sh [profile] [region] [log-group] [date-from] [date-to] [max-items]
```

### Parameters

1. **profile** (default: "tam-demo") - AWS profile name
2. **region** (default: "us-west-2") - AWS region
3. **log-group** (default: "/aws/lambda/my-function") - CloudWatch log group name
4. **date-from** (default: "2026-05-01") - Start date in YYYY-MM-DD format
5. **date-to** (default: "2026-05-07") - End date in YYYY-MM-DD format
6. **max-items** (default: 1000) - Maximum number of queries to retrieve

> **Note:** `max-items` limits the API response (most recent queries first), then `date-from`/`date-to` filter that result client-side. If your target date range is far in the past, increase `max-items` to ensure those queries are included in the initial API response.

### Examples

```bash
# Use all defaults
./log-insights-history.sh

# Specify profile and region
./log-insights-history.sh "my-profile" "us-east-1"

# Full specification with 200 max queries
./log-insights-history.sh "tam-demo" "us-west-2" "/aws/lambda/CorgiGuard-Feedback-Get" "2024-11-01" "2025-11-06" 200

# Get only last 10 queries
./log-insights-history.sh "tam-demo" "us-west-2" "/aws/lambda/my-function" "2024-01-01" "2025-12-31" 10
```

## Output Format

Tab-separated values with columns:
- **QueryId**: CloudWatch Logs Insights query ID
- **DataScanned**: Bytes of data scanned
- **RecordsMatched**: Number of log records matched

Example output:
```
QueryId	DataScanned	RecordsMatched
b7febebe-3097-4578-afb8-ee507eda92fd	6499.0	50.0
fbdd0f18-f719-45ef-9eba-542fcff4103c	0.0	0.0
```

## Notes

- Script retrieves up to specified max-items (default 1000) most recent queries
- Date filtering uses CloudWatch's millisecond timestamps
- Queries with 0 data scanned typically failed or returned no results
- Output can be piped to files or other tools for further processing
