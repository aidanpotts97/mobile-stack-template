# Phone-only mobile stack

A public template for a new iPhone app that is built entirely from a phone. A cloud coding agent writes the code. Expo's cloud builds, signs, and ships updates. Nobody needs a Mac on a desk.

The app framework is [Exact](https://github.com/expo/exact), not React Native. The starter is a small two-tab app you rename. Day-to-day installs use [AppDrop](https://appdrop.app). Small fixes use a signed Exact update. A server is optional.

**Start here if you are on your phone:** [docs/setup-checklist.md](docs/setup-checklist.md). It is the ordered list of every account, key, and secret, split into what you tap and what the agent does. Each item has the exact page to open.

The long version for the agent is [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md). Rules the agent must follow are in [AGENTS.md](AGENTS.md).

This repository is public. It contains no real project ids, team ids, signing keys, or webhook URLs. Your app should be a **private** copy.

## Stack

| Job | Tool | Where it runs |
|---|---|---|
| Write code | Cursor or Grok Build cloud agents, or Claude Code | Cloud computer, driven from the phone |
| Store code | GitHub | [github.com](https://github.com) |
| App | Exact | Cloud computer. Pin: `pins.env` |
| iPhone build | Expo Build, custom steps in `.eas/build/` | Expo cloud Mac |
| Install without TestFlight | AppDrop | [appdrop.app](https://appdrop.app) |
| Look at a change | Expo Simulators | Expo cloud |
| Small fix, same install | Exact update (`.eas/workflows/ota.yml`) | Expo cloud |
| Watch it on the phone | Expo Services | [App Store](https://apps.apple.com/us/app/expo-services/id6822373026) |
| Optional notes to Slack | Incoming Webhook | Extractable. See [examples/slack-webhook](examples/slack-webhook/README.md) |
| Optional server | Snapback on Fly | [backend](backend/README.md). Off by default |
| TestFlight | Expo Submit | Written, **not proven**. Ask first |

## Start a new app from this template

### You, on a phone

1. Open the [setup checklist](docs/setup-checklist.md) and do the "You do this" items in order. Do not skip ahead.
2. Make a **private** repository from this template: [Use this template](https://github.com/aidanpotts97/mobile-stack-template/generate).
3. Open a cloud agent on that private repository.
   - Cursor / Grok Build: [cursor.com/agents](https://cursor.com/agents) (connect GitHub at [cursor.com/dashboard](https://cursor.com/dashboard)).
   - Claude Code: [claude.ai/code](https://claude.ai/code).
4. Tell the agent: "Walk docs/setup-checklist.md one item at a time. Do not ask me to run anything on my own computer."
5. When the agent sends a link, open it. Passwords stay on Apple's, Expo's, GitHub's, Slack's, or Fly's own page.

Pages you will need, also listed in the checklist:

- [Apple ID](https://appleid.apple.com)
- [Apple Developer enrollment](https://developer.apple.com/programs/enroll/)
- [Expo sign-up](https://expo.dev/signup)
- [Expo access tokens](https://expo.dev/settings/access-tokens)
- [Expo connections (GitHub)](https://expo.dev/settings/connections)
- [Expo environment variables](https://docs.expo.dev/eas/environment-variables/manage/)
- [AppDrop](https://appdrop.app)
- [Expo Services](https://apps.apple.com/us/app/expo-services/id6822373026)
- Slack, only if you want it: [Incoming Webhooks](https://api.slack.com/messaging/webhooks)
- Fly, only if you want a server: [sign up](https://fly.io/app/sign-up), [tokens](https://fly.io/user/personal_access_tokens)

### The cloud agent

1. Read [AGENTS.md](AGENTS.md) and [docs/setup-checklist.md](docs/setup-checklist.md). Ask for one checklist item at a time, with its link.
2. `bash scripts/init.sh` then `bun exact.mjs test web`.
3. Ask for the app name and bundle id. `bash scripts/rename.sh --name "Name" --bundle-id com.example.name`.
4. Create the Expo project (`npx eas-cli@27.1.0 init`). Keep `EXPO_TOKEN` in the agent secret store. Token page: [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens).
5. Generate the update key yourself: `bash scripts/ota-keygen.sh`. Upload `EXACT_UPDATE_PRIVATE_KEY` (file, secret) and `EXACT_UPDATE_PUBLIC_KEY` (sensitive) to the project's [environment variables](https://docs.expo.dev/eas/environment-variables/manage/). The person does not make this key.
6. Link every extra native module **before** the first device build. Over-the-air updates cannot add native code.
7. Build `exact-ios-device` on EAS. Publish the first AppDrop link from that EAS machine (`bash scripts/appdrop.sh`). Save the manage link as the EAS secret `APPDROP_UPDATE_LINK`.
8. Before every update, screenshot-check at 320 points wide, a normal iPhone, landscape, and about 1000 points wide.
9. Do not merge, and do not submit to TestFlight, until they say yes. TestFlight is unproven. Fly is off unless they opt in.

`bash scripts/scan-secrets.sh` before every push.

## What is already in the starter

- Two tabs (Home and Feedback), a sticky bar, an image, an SVG blur and drop shadow, and a native list. Those native pieces are linked so the first phone build can take later design updates.
- Adaptive layout: folded (≤320), phone, landscape, and unfolded (≥900). `layout-mode` in the UI names which one is showing.
- `eas.json` plus `.eas/build/` for the unsigned device app, the simulator app, and an unproven store build.
- `.eas/workflows/ota.yml`, `simulator.yml`, and `device.yml`. All are manual until you turn a push trigger on.
- `scripts/init.sh`, `scripts/rename.sh`, `scripts/appdrop.sh`, `scripts/ota-keygen.sh`, `scripts/ota-push.sh`, `scripts/ota-cloud.sh`.
- Optional Slack form (`suggest.ts`) with an empty webhook.
- Optional Fly + Snapback server in `backend/`. Not deployed from this template.

## Secrets a new app must set

Names only. How to create each one is the [checklist](docs/setup-checklist.md).

| Name | Where | Required |
|---|---|---|
| `EXPO_TOKEN` | Cloud agent secret | Yes |
| `EXACT_UPDATE_PRIVATE_KEY` | EAS production, file secret | Yes. The agent generates it |
| `EXACT_UPDATE_PUBLIC_KEY` | EAS production, sensitive | Yes. The agent generates it |
| `APPDROP_UPDATE_LINK` | EAS production secret | Yes, after the first cloud publish |
| `APP_OTA_DEVICE_BUILD` | EAS production, plain text | Yes, after the first device build |
| `EXPO_PUBLIC_SLACK_WEBHOOK_URL` | EAS production, sensitive | Optional. Extractable |
| `FLY_API_TOKEN` | Cloud agent or GitHub Actions | Optional |
| Apple team id and `ascAppId` | Private `eas.json` only | Only if they ask for TestFlight |

## What was checked here

Checked: `bun exact.mjs test web` (7 tests) and `bun test suggest.test.ts` (3 tests). Shell scripts pass `bash -n`. JSON parses. `scripts/scan-secrets.sh` finds no committed secrets.

Not run, on purpose: Expo Build, Expo Simulators, AppDrop, Expo Submit, TestFlight, Fly, and Snapback. This template does not publish to a real Expo account.
