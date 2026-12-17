# Phone-only mobile stack

A public template for a new iPhone app that is built entirely from a phone. A cloud coding agent writes the code. Expo's cloud builds, signs, and ships updates. Nobody needs a Mac on a desk.

## Start here

**Already know what you want?** Say “Build an Expo app from this template. Send an Expo Go preview, a live simulator in Expo Services, then an AppDrop install link.” The agent follows the [phone-first fast path](docs/phone-first-fast-path.md), without making you answer a setup questionnaire or run commands.

Otherwise, answer these choices in one go. Links and secret names are in the [setup checklist](docs/setup-checklist.md).

```text
This template builds two kinds of iPhone app. Both use Expo Simulators (cloud iPhone), Expo Observe, and AppDrop.
- Expo app (standard React Native with Expo Router). Built with Expo Build. Also works with: Expo Go, Expo Update, internal builds, TestFlight, Expo Launch, Expo Workflows (cloud jobs), and a web version. The usual choice.
- Exact app. Built with Exact Build: in seconds, with no Mac and no Expo Build. Installs with AppDrop. Does not work with: Expo Go, Expo Update, Expo Launch, or the web deploy. A signed internal build or TestFlight would go back to Expo Build, and that path is not yet proven.

Here are 10 choices for the new app. Just brain-dump your answers, voice-to-text is fine, skip anything you're unsure of and I'll use the recommended default.

1. App type: Expo or Exact? Recommended: Expo.
2. Backend (a server for shared data): yes or no? Recommended: no.
3. If you want a backend: Fly + Snapback. I'll send the Fly sign-up and token links when we set that up. Recommended: only if you said yes.
4. GitHub account: yes or no? Recommended: yes. If no, I'll send the sign-up link.
5. Expo account: yes or no? Recommended: yes. If no, I'll send the sign-up link.
6. Expo Simulators (I check changes on a cloud phone before you install): yes or no? Recommended: yes.
7. How the app gets on your iPhone: Expo Go (Expo only, a quick look), Internal build (register from a link, then install from a link), AppDrop (one share link, free Apple ID works), TestFlight, or Expo Launch (Expo only, needs a public repo)? Pick one or more. Recommended: Internal build.
8. Small updates without a new install: yes or no? Recommended: yes. Expo uses EAS Update. Exact sends each fix as a fast new Exact Build to the same AppDrop link.
9. Observe (startup time and errors): yes or no? Recommended: yes.
10. Expo Services on your iPhone (watch builds and how the app is doing): install it? Recommended: yes. I'll send the App Store link.

I'll play back the plan on one screen and save it in app-plan.yml, which you can change any time. Then I'll only ask for the sign-ups and tokens we actually need, each with a link. You will not run commands on your own computer.
```

### Your choices live in one file

[app-plan.yml](app-plan.yml) holds every choice above, one per line, with all the allowed values written next to it. The agent reads it first, so it knows what it can build. After you copy the template, change a word in that file (for example `app_type: expo` to `app_type: exact`, or add `appdrop` to `install_on_iphone`), save it on GitHub, and tell the agent "I changed app-plan.yml". The agent checks the file with `bash scripts/plan.sh` and tells you if a choice does not fit, such as Expo Go with an Exact app.

The long version is [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md). Agent rules are in [AGENTS.md](AGENTS.md).

This repository is public. It contains no real project ids, team ids, signing keys, or webhook URLs. Your app should be a **private** copy.

## How to start a new app

1. Open [Use this template](https://github.com/aidanpotts97/mobile-stack-template/generate) and make a **private** copy with your app's name.
2. Open any coding agent (Claude Code, Cursor, or another agent on a fresh cloud computer) on that private copy and say: "Start a new app from this template." The agent reads [AGENTS.md](AGENTS.md) and [app-plan.yml](app-plan.yml), and `scripts/init.sh` installs what the computer is missing.
3. Optional: edit [app-plan.yml](app-plan.yml) first. The agent uses your request and plan defaults, and only asks about unresolved choices. The first answer picks the app type:
   - **Expo**: a standard React Native app with Expo Router, in `starters/expo-app`. The usual choice.
   - **Exact**: an Exact app, at the repository root.
4. The agent sends you only the sign-up and token links you need, one at a time.
5. When the first version is ready, the agent sends screenshots from a cloud iPhone, then the link that puts the app on your phone.

You never run commands. The agent does that on its own cloud computer, and Expo builds the app in the cloud.

## What works with each app type

**Ready** means the template has it set up and it was run on Expo's cloud. **Set up** means the files are in place, but it needs your Apple account or your yes before its first real run. **Not possible** means the service does not support that app type.

| Expo service or install route | Expo app (`starters/expo-app`) | Exact app (root) |
|---|---|---|
| Expo Go (quick look, no install) | Ready. `npm run go:tunnel`; send the verified iPhone launch link | Not possible. Expo Go only runs Expo apps |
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
| Install on the iPhone | EAS internal distribution | Registration link, then the build link. Default for both starters |
| Install with one share link | AppDrop | [appdrop.app](https://appdrop.app). Both starters. Also the fallback if the signed Exact build does not install |
| Quick look, Expo app only | Expo Go | A tunnel from the cloud computer. No build |
| Look at a change | Expo Simulators | Required before every update or install handoff |
| Small fix, Expo app | EAS Update | Channels `preview` and `production`, runtime policy `appVersion` |
| Small fix, Exact app | Exact update (`.eas/workflows/ota.yml`) | Expo cloud |
| Watch it on the phone | Expo Services | [App Store](https://apps.apple.com/us/app/expo-services/id6822373026) |
| Optional notes to Slack | Incoming Webhook | Extractable. See [examples/slack-webhook](examples/slack-webhook/README.md) |
| Optional server | Snapback on Fly | [backend](backend/README.md). Off by default |
| TestFlight | Expo Submit (`testflight.yml`) | Ask first. Unproven for Exact |

## Setup links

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
2. `bash scripts/init.sh --framework expo` or `--framework exact`. Expo tests: `npm test` and `npx expo lint` in `starters/expo-app`. Exact tests: `bun exact.mjs test web` at the root. For an Exact app, sign in to Exact Build once: `bash scripts/exact-build.sh login`, send the person the link, then `login --match <number>` with the number they read back.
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

Expo app, on the branch that added the Expo path (December 14, 2026):

- On the cloud computer: TypeScript, `expo lint`, the layout tests, and an iOS and web export. `expo-doctor` passed 20 of 20 checks.
- Expo Go: the app opened in Expo Go SDK 58 on a cloud iPhone 17, from a tunnel. Home and Explore both loaded.
- Workflows run on Expo's cloud from a scratch copy of the starter: `simulator.yml` (build, then the Maestro check passed), `appdrop.yml` (unsigned device build, then an AppDrop share link that loads), and `update.yml` (published to the `preview` channel). The simulator build opened on a cloud iPhone.
- `internal.yml`, `testflight.yml` and `web.yml` passed Expo's workflow check but were not run. Internal builds and TestFlight need the app owner's Apple account.

Not checked: installing on a real iPhone, watching an update apply on a device, Observe data arriving, Expo Launch, Expo Submit, TestFlight, Fly, and Snapback.

Exact Build (December 15, 2026): `scripts/exact-build.sh` was tested against a stand-in for the Exact Build service: sign-in, upload, waiting, a failed build with its error lines, the usage limit, the device `.ipa` and the simulator app. Then a real app made from this template was built on the real service from an Expo Linux sandbox: the first build took 85 seconds, a rebuild with no native change 9 seconds, and the `.ipa` installed through an AppDrop link. That run found two gaps, now handled in the upload copy: app.json needs a real update public key, and Observe's launch code is over Exact Build's 32 KiB launch limit. Exact Build used its own Exact snapshot (December 9) instead of the commit in `pins.env`.

Exact app: this change only adds two workflows and doc notes. Exact's device build, simulator build, and an AppDrop link were proven on another app made from this template. The new one-step `appdrop.yml` and `testflight.yml` passed Expo's workflow check and were not run. Exact's signed internal build and TestFlight upload stay unproven.

This template does not publish to a real Expo account.
