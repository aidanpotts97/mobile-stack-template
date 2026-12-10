# Phone-only mobile stack

A public template for a new iPhone app that is built entirely from a phone. A cloud coding agent writes the code. Expo's cloud builds, signs, and ships updates. Nobody needs a Mac on a desk.

## Start here

The agent asks these questions **one at a time**, in this order, and branches on the answer. The full links and secret names are in [docs/setup-checklist.md](docs/setup-checklist.md).

1. **Expo or Exact?** Expo (React Native, in `starters/expo-app`) is the usual choice. Exact (the repository root) is for Exact's screens and Exact's own updates.
2. **Do you need a backend?** No is the default.
3. **If yes:** create a [Fly](https://fly.io/app/sign-up) account to host Snapback, then connect the agent, Expo, GitHub, and Fly. Token page: [fly.io/user/personal_access_tokens](https://fly.io/user/personal_access_tokens). Save `FLY_API_TOKEN`.
4. **GitHub?** No: [sign up](https://github.com/signup). Yes: connect it to the agent and make a [private copy of this template](https://github.com/aidanpotts97/mobile-stack-template/generate).
5. **Expo?** No: [sign up](https://expo.dev/signup). Yes: [connect GitHub](https://expo.dev/settings/connections), create an [access token](https://expo.dev/settings/access-tokens) (`EXPO_TOKEN`), then the agent creates the project and environment variables.
6. **Expo Simulators?** Recommended yes. The agent uses them to check changes before you install. Paid plans: [expo.dev/pricing](https://expo.dev/pricing).
7. **How should the app reach your iPhone?** Expo Go (Expo only, a quick look). **Internal build** (recommended: register from a link, install from a link). AppDrop. TestFlight (standard for Expo, unproven for Exact).
8. **Updates?** EAS Update is Expo only. Exact uses Exact's own signed updates. The agent says which one applies.
9. **Observe?** Recommended after a real build, for both frameworks.
10. **Install Expo Services** and sign in: [App Store](https://apps.apple.com/us/app/expo-services/id6822373026). That is where you watch builds and how the app is performing.

Tell the agent: "Ask me the ten questions in docs/setup-checklist.md, one at a time. Do not ask me to run anything on my own computer."

The long version is [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md). Agent rules are in [AGENTS.md](AGENTS.md).

This repository is public. It contains no real project ids, team ids, signing keys, or webhook URLs. Your app should be a **private** copy.

## Stack

| Job | Tool | Where it runs |
|---|---|---|
| Write code | Cursor or Grok Build cloud agents, or Claude Code | Cloud computer, driven from the phone |
| Store code | GitHub | [github.com](https://github.com) |
| App | Expo (`starters/expo-app`) or Exact (repository root) | Cloud computer. Exact pin: `pins.env` |
| iPhone build | Expo Build, custom steps in `.eas/build/` | Expo cloud Mac |
| Install on the iPhone | EAS internal distribution | Registration link, then the build link. Default for both starters |
| Install, Exact fallback | AppDrop | [appdrop.app](https://appdrop.app), if the signed Exact build does not install |
| Look at a change | Expo Simulators | Required before every update or install handoff |
| Small fix, Expo app | EAS Update | Channels `preview` and `production`, runtime policy `appVersion` |
| Small fix, Exact app | Exact update (`.eas/workflows/ota.yml`) | Expo cloud |
| Watch it on the phone | Expo Services | [App Store](https://apps.apple.com/us/app/expo-services/id6822373026) |
| Optional notes to Slack | Incoming Webhook | Extractable. See [examples/slack-webhook](examples/slack-webhook/README.md) |
| Optional server | Snapback on Fly | [backend](backend/README.md). Off by default |
| TestFlight | Expo Submit | Written, **not proven**. Ask first |

## After the ten questions

### You, on a phone

Open the agent on the private repository. Cursor / Grok Build: [cursor.com/agents](https://cursor.com/agents) (GitHub at [cursor.com/dashboard](https://cursor.com/dashboard)). Claude Code: [claude.ai/code](https://claude.ai/code). When the agent sends a link, open it on the iPhone. Passwords stay on Apple's, Expo's, GitHub's, Slack's, or Fly's own page.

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

1. Read [AGENTS.md](AGENTS.md) and [docs/setup-checklist.md](docs/setup-checklist.md). Ask Expo or Exact, then one checklist item at a time, with its link.
2. `bash scripts/init.sh --framework expo` or `--framework exact`. Expo tests: `npm test` and `npx expo lint` in `starters/expo-app`. Exact tests: `bun exact.mjs test web` at the root.
3. Ask for the app name and bundle id. `bash scripts/rename.sh --name "Name" --bundle-id com.example.name`.
4. Create the Expo project (`npx eas-cli@27.1.0 init`). Keep `EXPO_TOKEN` in the agent secret store. Token page: [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens).
5. For an Exact app, generate the update key yourself: `bash scripts/ota-keygen.sh`. Upload `EXACT_UPDATE_PRIVATE_KEY` (file, secret) and `EXACT_UPDATE_PUBLIC_KEY` (sensitive). For an Expo app, run `eas update:configure` after `eas init` so the real update URL is written. The starter already sets the `appVersion` runtime policy and the channels.
6. Link every extra native module **before** the first device build. Over-the-air updates cannot add native code. A newly registered iPhone also needs a new build.
7. Register the phone (`bash scripts/register-device.sh`), then the internal build (`bash scripts/internal-build.sh`). Send the build link. Exact's signed internal profile is unproven: if it does not install, publish with AppDrop from an EAS machine.
8. Before every update or install handoff, run a cloud simulator and send screenshots at a narrow phone, a normal phone, landscape, and a wide layout when the catalog has one.
9. Do not merge, and do not submit to TestFlight, until they say yes. TestFlight is the standard Expo path and is unproven for Exact. Fly is off unless they opt in.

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
| `EXACT_UPDATE_PRIVATE_KEY` | EAS production, file secret | Exact apps. The agent generates it |
| `EXACT_UPDATE_PUBLIC_KEY` | EAS production, sensitive | Exact apps. The agent generates it |
| `EXPO_ASC_API_KEY_PATH`, `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID` | EAS secrets. The path is a file | Internal builds and TestFlight, unless Expo already stored the key |
| `APPDROP_UPDATE_LINK` | EAS production secret | Only if AppDrop is used |
| `APP_OTA_DEVICE_BUILD` | EAS production, plain text | Exact updates, after the first device build |
| `EXPO_PUBLIC_SLACK_WEBHOOK_URL` | EAS production, sensitive | Optional. Extractable |
| `FLY_API_TOKEN` | Cloud agent or GitHub Actions | Optional |
| Apple team id and `ascAppId` | Private `eas.json` only | When they ask for TestFlight |

## What was checked here

Checked in this change: the Exact web tests, the Expo layout tests, `expo lint` in `starters/expo-app`, shell syntax, JSON, and `scripts/scan-secrets.sh`.

Not run, on purpose: Expo Build, Expo Simulators, device registration, internal install, AppDrop, Expo Submit, TestFlight, Fly, and Snapback. Exact's signed internal build and TestFlight upload stay unproven. This template does not publish to a real Expo account.

Not run, on purpose: Expo Build, Expo Simulators, AppDrop, Expo Submit, TestFlight, Fly, and Snapback. This template does not publish to a real Expo account.
