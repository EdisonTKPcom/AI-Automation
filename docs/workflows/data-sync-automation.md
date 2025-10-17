# Data Sync Automation Workflow

## Overview

This workflow automatically synchronizes data between systems on a schedule, transforms and enriches data using AI, and maintains sync logs for monitoring and reporting.

## Features

- **Scheduled Execution**: Runs every 6 hours automatically
- **Incremental Sync**: Only syncs new/updated records
- **Data Transformation**: Cleans and normalizes data
- **AI Enrichment**: Adds insights and recommendations
- **Multi-System Support**: APIs, databases, webhooks
- **Error Handling**: Logs failures and retries
- **Performance Monitoring**: Tracks sync metrics
- **Daily Reports**: Email summaries of sync activity

## Workflow Process

```
Schedule → Fetch Data → Transform → AI Enrich → API Sync → Log → Cache → Report
```

## Use Cases

1. **CRM Synchronization**: Sync customer data between platforms
2. **Inventory Management**: Update stock levels across systems
3. **Analytics Pipeline**: Feed data to analytics tools
4. **Data Warehouse**: ETL processes for reporting
5. **Multi-Platform Integration**: Keep multiple systems in sync

## Setup

### 1. Prerequisites

- Source database/API configured
- Target API/system access
- OpenAI API key (for enrichment)
- Redis (for caching)
- MongoDB (for logging)

### 2. Database Schemas

#### Source Table Example

```sql
CREATE TABLE source_table (
    id SERIAL PRIMARY KEY,
    external_id VARCHAR(255),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    status VARCHAR(50),
    metadata JSONB,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    synced_at TIMESTAMP
);

CREATE INDEX idx_source_updated ON source_table(updated_at);
CREATE INDEX idx_source_synced ON source_table(synced_at);
```

#### Sync Status Table

```sql
CREATE TABLE synced_records (
    id SERIAL PRIMARY KEY,
    record_id INTEGER NOT NULL,
    sync_status VARCHAR(50),
    target_response JSONB,
    error_message TEXT,
    synced_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    retry_count INTEGER DEFAULT 0
);

CREATE INDEX idx_sync_status ON synced_records(sync_status);
CREATE INDEX idx_sync_record ON synced_records(record_id);
```

### 3. MongoDB Collection

```javascript
// sync_logs collection
{
  sync_id: "uuid",
  timestamp: ISODate(),
  records_processed: 150,
  records_synced: 148,
  records_failed: 2,
  duration_ms: 5432,
  status: "completed",
  errors: []
}
```

### 4. Configuration

Update `.env` with:

```env
# Source Database
DB_POSTGRESDB_HOST=source-db-host
DB_POSTGRESDB_DATABASE=source_db

# Target API
TARGET_API_URL=https://api.target-system.com
TARGET_API_KEY=your_api_key

# MongoDB for Logging
MONGODB_URI=mongodb://localhost:27017/automation_logs

# Redis for Caching
REDIS_HOST=localhost
REDIS_PORT=6379

# Notification Webhook
WEBHOOK_NOTIFICATION_URL=https://your-webhook.com/notify
```

### 5. Import and Activate

```bash
./scripts/import-workflows.sh flows/examples/
```

Activate the workflow in n8n interface.

## Data Transformation

### Transform Logic Example

```javascript
// In Transform Data node
const items = $input.all();
const transformed = [];

for (const item of items) {
  const data = item.json;
  
  // Clean and normalize
  transformed.push({
    json: {
      // Map fields
      id: data.id,
      external_id: data.external_id,
      
      // Combine fields
      full_name: `${data.first_name} ${data.last_name}`,
      
      // Normalize data
      email: data.email.toLowerCase().trim(),
      
      // Add metadata
      metadata: {
        source: 'n8n-sync',
        synced_at: new Date().toISOString(),
        original_updated: data.updated_at
      },
      
      // Computed fields
      is_active: data.status === 'active',
      days_since_update: Math.floor(
        (Date.now() - new Date(data.updated_at)) / (1000 * 60 * 60 * 24)
      )
    }
  });
}

return transformed;
```

## AI Enrichment

### Enrichment Prompt Example

```
Analyze this customer record and provide insights:

Name: {{$json["full_name"]}}
Email: {{$json["email"]}}
Status: {{$json["status"]}}
Last Activity: {{$json["days_since_update"]}} days ago

Provide:
1. Customer Segment (enterprise, mid-market, small-business, individual)
2. Engagement Likelihood (high, medium, low)
3. Churn Risk (low, medium, high, critical)
4. Recommended Next Action
5. Priority Score (1-10)

Format as JSON.
```

### Parse AI Response

```javascript
// Parse AI enrichment
const aiResponse = $json.ai_response;
const parsed = JSON.parse(aiResponse);

return [{
  json: {
    ...$json,
    segment: parsed.customer_segment,
    engagement_likelihood: parsed.engagement_likelihood,
    churn_risk: parsed.churn_risk,
    recommended_action: parsed.recommended_action,
    priority_score: parsed.priority_score
  }
}];
```

## API Integration

### Target API Configuration

```javascript
// HTTP Request node settings
{
  method: 'POST',
  url: '{{$env.TARGET_API_URL}}/api/customers',
  authentication: 'headerAuth',
  headers: {
    'Authorization': 'Bearer {{$env.TARGET_API_KEY}}',
    'Content-Type': 'application/json'
  },
  body: {
    data: '={{$json}}'
  },
  options: {
    batching: {
      batchSize: 10,  // Send 10 records per request
      batchInterval: 1000  // Wait 1s between batches
    },
    retry: {
      maxRetries: 3,
      retryInterval: 5000
    }
  }
}
```

## Error Handling

### Retry Logic

```javascript
// In error workflow
const maxRetries = 3;
const currentRetry = $json.retry_count || 0;

if (currentRetry < maxRetries) {
  // Schedule retry
  return [{
    json: {
      ...$json,
      retry_count: currentRetry + 1,
      retry_scheduled: new Date(Date.now() + (5000 * Math.pow(2, currentRetry)))
    }
  }];
} else {
  // Mark as failed
  return [{
    json: {
      ...$json,
      status: 'failed',
      error: 'Max retries exceeded'
    }
  }];
}
```

## Monitoring and Logging

### Sync Statistics Query

```javascript
// MongoDB aggregation
db.sync_logs.aggregate([
  {
    $match: {
      timestamp: {
        $gte: new Date(Date.now() - 24*60*60*1000)
      }
    }
  },
  {
    $group: {
      _id: null,
      total_syncs: { $sum: 1 },
      total_records: { $sum: "$records_synced" },
      total_failed: { $sum: "$records_failed" },
      avg_duration: { $avg: "$duration_ms" },
      success_rate: {
        $avg: {
          $cond: [
            { $eq: ["$status", "completed"] },
            1,
            0
          ]
        }
      }
    }
  }
])
```

### Performance Metrics

Track these metrics:
- Records processed per sync
- Success rate percentage
- Average sync duration
- Failed record count
- API response times
- AI enrichment costs

## Caching Strategy

### Redis Cache Usage

```javascript
// Check cache before API call
const cacheKey = `sync_${$json.record_id}_${$json.updated_at}`;
const cached = await redis.get(cacheKey);

if (cached) {
  // Use cached result
  return [{ json: JSON.parse(cached) }];
} else {
  // Process and cache result
  const result = await processRecord($json);
  await redis.set(cacheKey, JSON.stringify(result), 'EX', 86400);
  return [{ json: result }];
}
```

## Scheduling Options

### Change Schedule

Modify Schedule Trigger node:

```javascript
// Every hour
{ interval: [{ field: "hours", hoursInterval: 1 }] }

// Every day at 2 AM
{ interval: [{ field: "hours", hoursInterval: 24 }], hour: 2 }

// Every 15 minutes
{ interval: [{ field: "minutes", minutesInterval: 15 }] }

// Weekdays only at 9 AM
{ interval: [{ field: "days", daysInterval: 1 }], 
  hour: 9,
  dayOfWeek: [1,2,3,4,5] }
```

## Customization Examples

### Add Data Validation

```javascript
// Validation node
const errors = [];

if (!$json.email || !isValidEmail($json.email)) {
  errors.push('Invalid email');
}

if (!$json.name || $json.name.length < 2) {
  errors.push('Invalid name');
}

if (errors.length > 0) {
  return [{
    json: {
      ...$json,
      validation_errors: errors,
      sync_status: 'validation_failed'
    }
  }];
}

return [{ json: $json }];
```

### Add Rate Limiting

```javascript
// Rate limiter using Redis
const rateLimitKey = `rate_limit_${Date.now()}`;
const currentCount = await redis.incr(rateLimitKey);
await redis.expire(rateLimitKey, 60);  // Per minute

if (currentCount > 100) {
  // Wait before continuing
  await new Promise(resolve => setTimeout(resolve, 1000));
}
```

### Selective Sync

```javascript
// Only sync specific records
const shouldSync = (record) => {
  // Sync if updated in last 6 hours
  if (record.updated_at > Date.now() - 6*60*60*1000) return true;
  
  // Or if high priority
  if (record.priority === 'high') return true;
  
  // Or if never synced
  if (!record.synced_at) return true;
  
  return false;
};

return items.filter(item => shouldSync(item.json));
```

## Daily Report

### Report Email Content

```
Subject: Data Sync Report - {{date}}

Summary for {{date}}:

✓ Total Syncs: {{total_syncs}}
✓ Records Synced: {{records_synced}}
✗ Records Failed: {{records_failed}}
⏱ Average Duration: {{avg_duration}}ms
📊 Success Rate: {{success_rate}}%

Top Issues:
{{#each errors}}
- {{this.message}} ({{this.count}} occurrences)
{{/each}}

Performance Trends:
- Peak sync time: {{peak_time}}
- Slowest operation: {{slowest_op}}
- Most failed records: {{failed_category}}

Recommendations:
{{#if high_failure_rate}}
⚠️ Failure rate above threshold - investigate API issues
{{/if}}
{{#if slow_performance}}
⚠️ Sync duration increasing - consider optimization
{{/if}}
```

## Best Practices

### Data Sync

1. **Incremental Only**: Only sync changed records
2. **Batch Processing**: Process in batches to avoid timeouts
3. **Idempotent Operations**: Safe to run multiple times
4. **Conflict Resolution**: Define merge strategy
5. **Audit Trail**: Log all changes

### Performance

1. **Index Databases**: Ensure proper indexes exist
2. **Limit Result Sets**: Use pagination
3. **Parallel Processing**: Process independent items in parallel
4. **Cache Frequently Used Data**: Reduce API calls
5. **Monitor Resource Usage**: CPU, memory, network

### Reliability

1. **Error Handling**: Catch and log all errors
2. **Retry Logic**: Exponential backoff for failures
3. **Dead Letter Queue**: Store problematic records
4. **Health Checks**: Monitor sync health
5. **Alerting**: Notify on critical failures

## Troubleshooting

### Sync Failures

```sql
-- Find failed records
SELECT record_id, error_message, retry_count
FROM synced_records
WHERE sync_status = 'failed'
ORDER BY synced_at DESC
LIMIT 10;

-- Retry failed records
UPDATE source_table
SET synced_at = NULL
WHERE id IN (
  SELECT record_id FROM synced_records 
  WHERE sync_status = 'failed'
);
```

### Performance Issues

```javascript
// Add timing measurements
const startTime = Date.now();

// ... sync operations ...

const duration = Date.now() - startTime;
console.log(`Sync completed in ${duration}ms`);

if (duration > 60000) {
  // Alert if taking > 1 minute
  sendAlert('Sync performance degraded');
}
```

### Data Inconsistencies

```sql
-- Compare record counts
SELECT 
  (SELECT COUNT(*) FROM source_table) as source_count,
  (SELECT COUNT(*) FROM synced_records WHERE sync_status = 'success') as synced_count,
  (SELECT COUNT(*) FROM source_table) - 
  (SELECT COUNT(*) FROM synced_records WHERE sync_status = 'success') as difference;
```

## Advanced Features

### Change Data Capture (CDC)

```javascript
// Track changes
const changes = {
  inserted: [],
  updated: [],
  deleted: []
};

// Compare with previous snapshot
const previous = await loadPreviousSnapshot();
const current = $input.all();

// Detect changes
changes.inserted = current.filter(c => 
  !previous.find(p => p.id === c.id)
);

changes.updated = current.filter(c => 
  previous.find(p => p.id === c.id && p.hash !== c.hash)
);

changes.deleted = previous.filter(p => 
  !current.find(c => c.id === p.id)
);
```

### Bi-Directional Sync

```javascript
// Sync both directions
const lastSync = await getLastSyncTime();

// Sync A → B
const aChanges = await fetchChanges('systemA', lastSync);
await syncTo('systemB', aChanges);

// Sync B → A
const bChanges = await fetchChanges('systemB', lastSync);
await syncTo('systemA', bChanges);

// Resolve conflicts
await resolveConflicts(aChanges, bChanges);
```

## Next Steps

1. Set up monitoring dashboards
2. Implement conflict resolution strategies
3. Add data quality checks
4. Create backup sync workflows
5. Optimize for larger datasets
6. Add real-time sync triggers
