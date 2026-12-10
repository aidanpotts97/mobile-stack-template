// Optional submissions. They post to a Slack Incoming Webhook
// (EXPO_PUBLIC_SLACK_WEBHOOK_URL) when one is configured.
//
// Anything shipped inside the app can be read by anyone who has the app.
// A webhook URL in this bundle is not a secret. Rate-limit on the client,
// and prefer a backend when the message must stay private.

import { slackWebhookFromBuild } from "./suggest-env.ts";

export const appVersion = "1.0.0";

export type Suggestion = {
  name: string;
  website: string;
  category: string;
  stage: string;
  notes: string;
  by: string;
};

export type SuggestOutcome = {
  ok: boolean;
  error: string;
};

const waitMs = 30_000;
let lastAttempt = 0;

declare const process: { env: { EXPO_PUBLIC_SLACK_WEBHOOK_URL?: string } };

function readProcessEnv(): string {
  try {
    const value = process.env.EXPO_PUBLIC_SLACK_WEBHOOK_URL;
    return typeof value === "string" ? value : "";
  } catch {
    return "";
  }
}

export function webhookUrl(override?: string): string {
  if (override !== undefined) return override.trim();
  return (readProcessEnv() || slackWebhookFromBuild).trim();
}

export function escapeMrkdwn(value: string): string {
  return value.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");
}

export function suggestionPayload(input: Suggestion, version = appVersion) {
  const name = input.name.trim();
  const notes = input.notes.trim();
  const by = input.by.trim() || "—";
  return {
    text: `New note: ${name}`,
    blocks: [
      {
        type: "header",
        text: { type: "plain_text", text: `New note: ${name}` },
      },
      {
        type: "section",
        text: { type: "mrkdwn", text: escapeMrkdwn(notes) },
      },
      {
        type: "context",
        elements: [{ type: "mrkdwn", text: `From ${escapeMrkdwn(by)} · app ${escapeMrkdwn(version)}` }],
      },
    ],
  };
}

export async function postSuggestion(
  input: Suggestion,
  url: string,
  fetchImpl: typeof fetch = fetch,
  now = Date.now(),
): Promise<SuggestOutcome> {
  const name = input.name.trim();
  const notes = input.notes.trim();
  if (name === "" || notes === "") return { ok: false, error: "Add a title and a note." };
  if (url.trim() === "") return { ok: false, error: "Submissions aren't set up yet" };
  if (now - lastAttempt < waitMs) return { ok: false, error: "Please wait 30 seconds before sending another note." };
  lastAttempt = now;
  try {
    const response = await fetchImpl(url, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify(suggestionPayload(input)),
    });
    if (!response.ok) {
      lastAttempt = 0;
      return { ok: false, error: "Slack didn't accept the note. Try again." };
    }
    return { ok: true, error: "" };
  } catch {
    lastAttempt = 0;
    return { ok: false, error: "Couldn't reach Slack. Try again." };
  }
}

export function resetSuggestLimit() {
  lastAttempt = 0;
}
