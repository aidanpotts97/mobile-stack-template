# Phone-only mobile stack

A public template for a new iPhone app that is built entirely from a phone. A cloud coding agent writes the code. Expo's cloud builds, signs, and ships updates. Nobody needs a Mac on a desk.

## Start here

Agents: read [AGENTS.md](AGENTS.md) and follow the Expo fast path at the top. That is the only required reading for the default app. Do not ask the 10 setup questions. Do not ask whether an update, a simulator, or an AppDrop build is allowed to spend money.

The default app is Expo. It reaches the iPhone three ways:

1. **Expo Go**, from a preview-channel link, sent as soon as the first update exists.
2. **An Expo cloud simulator**, opened in the Expo Services app.
3. **AppDrop**, one install link from an EAS build.

One command does that setup: `bash scripts/bootstrap.sh <slug>`. The slug is kebab-case `<app>-<agent-name>` (for example `grocery-list-cursor`). It is the GitHub repo name and the Expo slug. Repo names cannot contain spaces.

[app-plan.yml](app-plan.yml) already matches this path. Change a line only for a different stack (Exact, TestFlight, an internal build, a server). The long reference for those is [docs/setup-checklist.md](docs/setup-checklist.md) and [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md).

This repository is public. It contains no real project ids, team ids, signing keys, or webhook URLs. Your app should be a **private** copy.

## How to start a new app

1. Open [Use this template](https://github.com/aidanpotts97/mobile-stack-template/generate) and make a **private** copy. Name the repo in kebab-case, `<app>-<agent-name>`, with no spaces.
2. Open a coding agent on that copy and say what the app should do. The agent runs `bash scripts/bootstrap.sh <slug>` and sends the Expo Go link before the features are finished.
3. Tap the Expo Go link. Be signed in to Expo Go. If a page offers two buttons, tap **Expo Go**, not Development build. The simulator shows up in [Expo Services](https://apps.apple.com/us/app/expo-services/id6822373026). The AppDrop link installs the app. After a change, close Expo Go and tap the same link again.
4. You never run commands. The only value you paste is an Expo access token, into the agent's secret box, from [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens), and only if the agent says the token is missing.

## What works with each app type

**Ready** means the template has it set up and it was run on Expo's cloud. **Set up** means the files are in place, but it needs your Apple account or your yes before its first real run. **Not possible** means the service does not support that app type.

| Expo service or install route | Expo app (`starters/expo-app`) | Exact app (root) |
|---|---|---|
| Expo Go (quick look, no install) | Ready. `bash scripts/bootstrap.sh <slug>` prints a preview-channel link. Not a dev-server URL, and not an update-group link | Not possible. Expo Go only runs Expo apps |
| Internal build (register phone, install from a link) | Set up. Profile `preview`, workflow `internal.yml`. Needs a paid Apple Developer account | Set up, unproven. Profile `exact-ios-internal` |
| AppDrop (one share link, free Apple ID works) | Ready. Profile `appdrop`, workflow `appdrop.yml` | Set up, not yet run. `bash scripts/exact-build.sh share`. The Expo Build route (`appdrop.yml`) is proven |
| TestFlight | Set up. Profile `production`, workflow `testflight.yml`. Asks first | Set up, unproven. Workflow `testflight.yml`. Asks first |
| Expo Launch (App Store from a browser) | Set up. Needs a **public** repo. See below | Not possible. Launch supports Expo, React Native and Flutter |
| Exact Build (seconds, no Mac) | Not possible. Exact apps only | Ran on a real account (an app made from this template). The default builder: `bash scripts/exact-build.sh build` |
| Expo Build | Ready | Only for a signed internal build or TestFlight, or when `exact_builder: expo-build` |
| Expo Simulators (cloud iPhone) | Ready. Profile `simulator` | Set up, not yet run: Exact Build makes the simulator app (`--target simulator`), then `simulator:control app.install`. Profile `exact-ios-simulator` is the proven Expo Build route |
| Expo Update (fixes without a new install) | Ready. Workflow `update.yml`. Run `eas update:configure` once per app | Not possible. Each fix is a new Exact Build sent to the same AppDrop link. Exact's own signed updates (`ota.yml`) need the Expo Build device build |
| Expo Observe (startup time, errors) | Set up. On in real builds, off in Expo Go | Off on Exact Build for now: Observe's launch code is over Exact Build's 32 KiB launch limit, so the upload leaves it out. Ready with Expo Build (`"launch": ["observe"]`) |
| Expo Workflows (CI) | `internal`, `simulator`, `appdrop`, `update`, `testflight`, `web` | `device`, `simulator`, `appdrop`, `ota`, `testflight` |
| Expo Submit | Set up inside `testflight.yml` | Set up inside `testflight.yml`, unproven |
| Expo Hosting (web version) | Set up. Workflow `web.yml` | Not set up |
| Maestro tests | Ready. `maestro/home.yaml`, run by `simulator.yml` | Not set up |
| Expo Metadata (store listing) | Add when you go to the App Store | Add when you go to the App Store |
| Expo Insights | Nothing to set up. Shows on expo.dev | Nothing to set up |
| Expo Services app (watch it all on your iPhone) | Ready | Ready |

Every workflow is manual. Nothing runs or spends build minutes until the agent starts it.

### Expo Launch

Expo Launch builds an Expo app and sends it to TestFlight from a browser. You sign in with Apple, and Launch sets up the bundle id and certificates. It only reads **public** GitHub repositories, and your app copy should be private. So use Launch only for an app you are happy to make public. The link for an Expo app in a public repo is:

`https://launch.expo.dev/?github=https://github.com/OWNER/REPO/tree/main/starters/expo-app`

[Expo Launch](https://launch.expo.dev) · [About Launch](https://expo.dev/services/launch)

## Stack

| Job | Tool | Where it runs |
|---|---|---|
| Write code | Cursor or Grok Build cloud agents, or Claude Code | Cloud computer, driven from the phone |
| Store code | GitHub | [github.com](https://github.com) |
| App | Expo (`starters/expo-app`) or Exact (repository root) | Cloud computer. Exact pin: `pins.env` |
| iPhone build, Expo app | Expo Build | Expo cloud Mac |
| iPhone build, Exact app | Exact Build (`scripts/exact-build.sh`). Expo Build with custom steps in `.eas/build/` only for signed builds | [exact.appdrop.app](https://exact.appdrop.app), no Mac. Docs: [exact.appdrop.app/docs](https://exact.appdrop.app/docs) |
| Install on the iPhone | AppDrop | Default. One share link at [appdrop.app](https://appdrop.app). Internal distribution is the paid-Apple route |
| Quick look, Expo app only | Expo Go | A preview-channel update (`exp://u.expo.dev/...?channel-name=preview`). No local web server |
| Look at a change | Expo Simulators | Workflow `simulator.yml`, opened in Expo Services. Do not block the Expo Go link on it |
| Small fix, Expo app | EAS Update | Channels `preview` and `production`, runtime policy `appVersion` |
| Small fix, Exact app | Exact update (`.eas/workflows/ota.yml`) | Expo cloud |
| Watch it on the phone | Expo Services | [App Store](https://apps.apple.com/us/app/expo-services/id6822373026) |
| Optional notes to Slack | Incoming Webhook | Extractable. See [examples/slack-webhook](examples/slack-webhook/README.md) |
| Optional server | Snapback on Fly | [backend](backend/README.md). Off by default |
| TestFlight | Expo Submit (`testflight.yml`) | Ask first. Unproven for Exact |

## Accounts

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

Follow the Expo fast path in [AGENTS.md](AGENTS.md). In short: `bash scripts/bootstrap.sh <slug>`, send the Expo Go link immediately, build the features, run `bash scripts/check-expo.sh` (typecheck, lint, and one `--export` if you changed code), run bootstrap again so the same preview channel updates, then send one message with the Expo Go link, the simulator note, and the AppDrop link. Do not start a web server or Playwright. Do not ask about cost. `bash scripts/scan-secrets.sh` before every push.

Exact, internal distribution, and TestFlight stay in [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md). Do not merge, and do not submit to TestFlight, until they say yes.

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
| `EXACT_TOKEN` | Cloud agent secret, or `~/.exact-build-token` from `scripts/exact-build.sh login`. Lasts 30 days | Exact apps on Exact Build |
| `EXACT_UPDATE_PRIVATE_KEY` | EAS production, file secret | Exact apps. The agent generates it |
| `EXACT_UPDATE_PUBLIC_KEY` | EAS production, sensitive | Exact apps. The agent generates it |
| `EXPO_ASC_API_KEY_PATH`, `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID` | EAS secrets. The path is a file | Internal builds and TestFlight, unless Expo already stored the key |
| `APPDROP_UPDATE_LINK` | EAS production secret | Only if AppDrop is used |
| `APP_OTA_DEVICE_BUILD` | EAS production, plain text | Exact updates, after the first device build |
| `EXPO_PUBLIC_SLACK_WEBHOOK_URL` | EAS production, sensitive | Optional. Extractable |
| `FLY_API_TOKEN` | Cloud agent or GitHub Actions | Optional |
| Apple team id and `ascAppId` | Private `eas.json` only | When they ask for TestFlight |

## What was checked here

Agents: this is a log of what was already verified. It is not a procedure. The procedure is the fast path in [AGENTS.md](AGENTS.md).

Expo app, on the branch that added the Expo path (December 14, 2026):

- On the cloud computer: TypeScript, `expo lint`, the layout tests, and an iOS and web export. `expo-doctor` passed 20 of 20 checks.
- Expo Go: the app opened in Expo Go SDK 58 on a cloud iPhone 17, from a tunnel. Home and Explore both loaded.
- Workflows run on Expo's cloud from a scratch copy of the starter: `simulator.yml` (build, then the Maestro check passed), `appdrop.yml` (unsigned device build, then an AppDrop share link that loads), and `update.yml` (published to the `preview` channel). The simulator build opened on a cloud iPhone.
- `internal.yml`, `testflight.yml` and `web.yml` passed Expo's workflow check but were not run. Internal builds and TestFlight need the app owner's Apple account.

Not checked: installing on a real iPhone, watching an update apply on a device, Observe data arriving, Expo Launch, Expo Submit, TestFlight, Fly, and Snapback.

Exact Build (December 15, 2026): `scripts/exact-build.sh` was tested against a stand-in for the Exact Build service: sign-in, upload, waiting, a failed build with its error lines, the usage limit, the device `.ipa` and the simulator app. Then a real app made from this template was built on the real service from an Expo Linux sandbox: the first build took 85 seconds, a rebuild with no native change 9 seconds, and the `.ipa` installed through an AppDrop link. That run found two gaps, now handled in the upload copy: app.json needs a real update public key, and Observe's launch code is over Exact Build's 32 KiB launch limit. Exact Build used its own Exact snapshot (December 9) instead of the commit in `pins.env`.

Exact app: this change only adds two workflows and doc notes. Exact's device build, simulator build, and an AppDrop link were proven on another app made from this template. The new one-step `appdrop.yml` and `testflight.yml` passed Expo's workflow check and were not run. Exact's signed internal build and TestFlight upload stay unproven.

This template does not publish to a real Expo account.
