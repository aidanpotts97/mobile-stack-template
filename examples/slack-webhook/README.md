# Optional: post a note to Slack

Use this when there is no backend and a form only needs to land in a Slack channel. The code is `suggest.ts` and `suggest-env.ts` in the app root. The Feedback tab already says submissions are not set up until a webhook exists.

## Warning

A value whose name starts with `EXPO_PUBLIC_` is baked into the app. Anyone who installs the app can read it. A Slack Incoming Webhook in that variable is **not a secret**. People who extract it can post to that channel. The client waits 30 seconds between sends. That is not real protection. When the message must stay private, use `backend/` instead and keep the webhook on the server.

## Set it up

1. Create an Incoming Webhook: [Slack's webhook page](https://api.slack.com/messaging/webhooks).
2. Save the URL as the EAS environment variable `EXPO_PUBLIC_SLACK_WEBHOOK_URL` on production (visibility **sensitive**). Page: your project → Environment variables, documented at [Create and manage environment variables](https://docs.expo.dev/eas/environment-variables/manage/).
3. The cloud publish script writes that URL into `suggest-env.ts` for that publish only. The committed file stays empty.
4. `app.ts` already grants `net.fetch https://hooks.slack.com`, so turning the URL on does not need a new binary.

Do not commit the URL. Do not paste it into a public issue.

## Check

Send one note from the app. It shows up in the Slack channel. With no variable, the Feedback tab still says "Submissions aren't set up yet".
