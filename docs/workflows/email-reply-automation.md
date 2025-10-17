# Email Reply Automation Workflow

## Overview

This workflow monitors your email inbox, analyzes incoming support emails using AI, categorizes them, generates intelligent replies, and alerts your team about critical issues.

## Features

- **Automatic Email Monitoring**: Polls inbox every minute
- **AI-Powered Analysis**: Categorizes emails and determines urgency
- **Smart Reply Generation**: Creates contextual, professional responses
- **Priority Alerting**: Notifies team of critical issues
- **Ticket Management**: Stores all interactions in database
- **Sentiment Analysis**: Tracks customer satisfaction

## Workflow Process

```
Email Inbox → Filter → AI Analysis → Parse → Generate Reply → Check Priority → Send/Alert
```

## Setup

### 1. Prerequisites

- IMAP-enabled email account
- OpenAI API key
- PostgreSQL database
- Slack webhook (optional)

### 2. Database Schema

```sql
CREATE TABLE support_tickets (
    id SERIAL PRIMARY KEY,
    email_from VARCHAR(255) NOT NULL,
    subject TEXT NOT NULL,
    category VARCHAR(50),
    urgency VARCHAR(20),
    sentiment VARCHAR(20),
    status VARCHAR(20) DEFAULT 'new',
    reply_sent_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_tickets_created ON support_tickets(created_at);
CREATE INDEX idx_tickets_urgency ON support_tickets(urgency);
CREATE INDEX idx_tickets_status ON support_tickets(status);
```

### 3. Email Configuration

Update `.env` with your email settings:

```env
# For Gmail
EMAIL_IMAP_HOST=imap.gmail.com
EMAIL_IMAP_PORT=993
EMAIL_IMAP_USER=your_email@gmail.com
EMAIL_IMAP_PASSWORD=your_app_password

# SMTP for sending replies
EMAIL_SMTP_HOST=smtp.gmail.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=your_email@gmail.com
EMAIL_SMTP_PASSWORD=your_app_password
```

### 4. Configure Workflow

1. Import the workflow
2. Update Email Trigger node with credentials
3. Configure OpenAI nodes with API key
4. Set database connection
5. Add Slack webhook URL if using

### 5. Activate

Toggle the workflow to active in n8n interface.

## Email Categories

The AI categorizes emails into:

- **Technical**: Bug reports, feature issues, errors
- **Billing**: Payment, invoicing, subscription questions
- **General**: Information requests, general questions
- **Feature Request**: Product enhancement suggestions

## Urgency Levels

- **Critical**: System down, data loss, security issues
- **High**: Blocking issues, important deadlines
- **Medium**: Non-blocking issues, general concerns
- **Low**: Questions, suggestions, minor issues

## Sentiment Detection

- **Positive**: Happy customers, compliments
- **Neutral**: Factual inquiries
- **Negative**: Complaints, frustration

## Reply Generation

The AI generates replies that:
- Acknowledge the customer's concern
- Provide helpful information or next steps
- Match the urgency level
- Maintain professional tone
- Include appropriate call-to-action

### Example Inputs and Outputs

#### Input Email
```
From: customer@example.com
Subject: Website login not working
Body: I've been trying to log into my account for the past hour 
and keep getting an error message. This is urgent as I need to 
access my project files for a client meeting this afternoon.
```

#### AI Analysis
```
Category: technical
Urgency: high
Sentiment: negative
Key Issues: login error, time-sensitive need
```

#### Generated Reply
```
Dear Customer,

Thank you for reaching out. I understand the urgency of your 
situation, especially with your client meeting this afternoon.

I've escalated your login issue to our technical team with high 
priority. In the meantime, you can try these steps:

1. Clear your browser cache and cookies
2. Try accessing from an incognito/private window
3. Reset your password using the "Forgot Password" link

Our team will investigate the error and contact you within the 
next hour with a resolution.

If you need immediate access to your project files, please reply 
with your account email and project name, and we can arrange an 
alternative delivery method.

Best regards,
Support Team
```

## Customization

### Modify Reply Tone

Edit the OpenAI prompt in "Generate Reply" node:

```
Generate a [friendly/formal/casual] email reply...
```

### Add Custom Categories

Update the analysis prompt to include your categories:

```
Categorize as: technical, billing, general, feature_request, 
sales, partnership, or other
```

### Adjust Alert Threshold

Change when team gets alerted:
1. Find "Is Critical?" node
2. Modify conditions (e.g., urgency = high OR negative sentiment)

### Add Auto-Response Rules

Create IF nodes for specific scenarios:

```
IF subject contains "password reset"
  → Send password reset instructions
ELSE
  → Normal AI processing
```

## Monitoring

### View Ticket Stats

```sql
-- Tickets by category
SELECT category, COUNT(*) as count
FROM support_tickets
WHERE created_at > NOW() - INTERVAL '7 days'
GROUP BY category;

-- Average response time
SELECT AVG(reply_sent_at - created_at) as avg_response_time
FROM support_tickets
WHERE reply_sent_at IS NOT NULL;

-- Sentiment distribution
SELECT sentiment, COUNT(*) as count
FROM support_tickets
WHERE created_at > NOW() - INTERVAL '30 days'
GROUP BY sentiment;
```

### Dashboard Metrics

Track these KPIs:
- Response time by urgency level
- Resolution rate
- Customer sentiment trend
- Category distribution
- Peak support hours

## Best Practices

### Email Management

1. **Separate Support Inbox**: Use dedicated email for automation
2. **Folder Organization**: Create folders for processed emails
3. **Backup**: Keep copies of all emails
4. **Privacy**: Ensure compliance with data protection laws

### AI Response Quality

1. **Review Regularly**: Check AI-generated replies weekly
2. **Fine-tune Prompts**: Adjust based on customer feedback
3. **Human Oversight**: Have team review critical replies
4. **A/B Testing**: Test different prompt variations

### Performance

1. **Polling Frequency**: Adjust based on email volume
2. **Batch Processing**: Process multiple emails at once
3. **API Limits**: Monitor OpenAI usage and costs
4. **Database Cleanup**: Archive old tickets monthly

## Troubleshooting

### Emails Not Being Processed

- Verify IMAP credentials
- Check email account allows IMAP
- Review firewall/security settings
- Check workflow execution logs

### Poor Reply Quality

- Increase context in AI prompt
- Use GPT-4 instead of GPT-3.5
- Provide more examples in prompt
- Add domain-specific knowledge

### Missing Alerts

- Verify Slack webhook URL
- Check notification conditions
- Review error logs
- Test webhook manually

## Integration Examples

### CRM Integration

Add node to create CRM ticket:

```javascript
// In Code node
const ticket = {
  contact_email: $json.from,
  subject: $json.subject,
  priority: $json.urgency,
  category: $json.category,
  source: 'email-automation'
};

// Send to CRM API
return [{ json: ticket }];
```

### Knowledge Base Lookup

Before AI reply, search knowledge base:

```javascript
// Search for relevant articles
const searchQuery = $json.subject + ' ' + $json.text;
const articles = await searchKnowledgeBase(searchQuery);

if (articles.length > 0) {
  // Include article links in reply
  $json.suggested_articles = articles;
}
```

## Advanced Features

### Multi-Language Support

Add translation node:

```javascript
// Detect language
const detectedLang = detectLanguage($json.text);

// Generate reply in detected language
const prompt = `Generate reply in ${detectedLang} language...`;
```

### Escalation Rules

Auto-escalate based on criteria:

```javascript
if ($json.urgency === 'critical' || 
    $json.sentiment === 'negative' && 
    $json.customer_tier === 'enterprise') {
  // Create urgent ticket
  // Notify manager
  // Set SLA timer
}
```

### Follow-up Automation

Schedule follow-ups:

```javascript
// If no response in 48 hours
scheduleWorkflow({
  workflow: 'follow-up-email',
  delay: '48h',
  data: { ticket_id: $json.id }
});
```

## Metrics & Reporting

### Weekly Report Query

```sql
SELECT 
  DATE(created_at) as date,
  COUNT(*) as total_tickets,
  SUM(CASE WHEN urgency = 'critical' THEN 1 ELSE 0 END) as critical,
  SUM(CASE WHEN urgency = 'high' THEN 1 ELSE 0 END) as high,
  AVG(CASE WHEN sentiment = 'positive' THEN 1 
           WHEN sentiment = 'neutral' THEN 0.5 
           ELSE 0 END) as satisfaction_score
FROM support_tickets
WHERE created_at > NOW() - INTERVAL '7 days'
GROUP BY DATE(created_at)
ORDER BY date DESC;
```

## Security Considerations

1. **Credential Storage**: Use n8n credentials manager
2. **Email Encryption**: Use SSL/TLS for IMAP/SMTP
3. **Data Retention**: Follow GDPR/privacy laws
4. **Access Control**: Limit who can modify workflow
5. **Audit Logging**: Track all email accesses

## Next Steps

1. Set up automated follow-ups for unresolved tickets
2. Create customer satisfaction surveys
3. Implement ticket routing to specialists
4. Build analytics dashboard
5. Add chatbot integration for instant responses
