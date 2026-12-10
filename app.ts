import type { Answer, Result, Sources } from './app.contract.d.ts';
import { webhookUrl } from './suggest.ts';

// The Slack host is granted now so a later over-the-air update can turn
// submissions on without a new binary. The URL itself stays empty until an
// EAS environment variable fills suggest-env.ts at publish time.
export const grants = "net.fetch https://hooks.slack.com";

const sources: Sources = {
  greeting: ([name]): Result<'greeting'> => ({ text: `Hello from ${name}.` }),
  slackConfig: (): Result<'slackConfig'> => ({ configured: webhookUrl() !== '' }),
};

export const answer: Answer = (source, args, store, storage, native) =>
  sources[source](args, store, storage, native);
