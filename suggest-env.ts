// Filled only on the publish machine, from EXPO_PUBLIC_SLACK_WEBHOOK_URL.
// The committed value is empty. A build without that variable tells people
// submissions are not set up. Never commit a webhook URL.
export const slackWebhookFromBuild = "";
