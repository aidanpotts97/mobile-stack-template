<!-- exact:begin (exact new writes this block; bun exact.mjs update rewrites it) -->
# example-app: an Exact app

Run `bun exact.mjs --help` first to create `.exact/checkout`; set `EXACT=<checkout>` if needed.

`app.contract` is the view, `app.ts` the data module, `app.test.contract` the tests, `app.json`
the manifest: set `app.name` and `app.id` before building. The app uses Exact at
`.exact/checkout` by path (`EXACT` overrides it).

Start from the nearest pattern: `bun exact.mjs
pattern` lists them and `pattern <name>` writes one, tested. .exact/checkout/docs/start-here-site.md (a site) or
.exact/checkout/docs/start-here.md is the only required reading. `bun exact.mjs contract vocab <name>` answers a
name (none: the card); `bun exact.mjs docs <heading words>` a guide's
section. Run `bun exact.mjs verify` when the features work, and `verify ios|android` at the end for a
phone app. When an iPhone app is ready to try, run `bun exact.mjs share` and send its link;
repeat for each change the person should see. `bun exact.mjs help` lists the verbs, including
app.json's `"commands"`.
To look at your changes in the native app, keep `bun exact.mjs dev --ios` (or `--android`, `--mac`)
running: a saved Contract or TypeScript change reloads the running app in place, in seconds, keeping
its state where it can. Its first run takes a few minutes. Rebuild with that platform's `--run` only
when native code changed.
`bun exact.mjs update` refreshes files. Native verbs (`ios`, `mac`, `linux`, `android`, `windows`)
name their platform in app.json on first use and build in a generated workspace;
`update --without <platform>` stops shipping it.
`bun .exact/checkout/scripts/exact.mjs setup --check` names what a native build lacks (`--platform ios --device` for a phone's: `share`, `ios --device`).

Generated, so don't edit: `exact.mjs` and this block.

## Feedback (required)

When a doc was wrong or missing, a workaround was needed, something took several tries or a
command confused you, record it: `bun exact.mjs feedback note "<what happened>"`. It attaches
exact2's commit and the last exit code, never output or code. `bun exact.mjs feedback status` says
whether notes are sent and whether to keep a diary; under `never`, skip all of this.
<!-- exact:end -->

## Who this is for

The person you are building for is not a developer. They work from a phone. You work on a cloud computer. They tap links and approve sign-ins. They do not install Xcode, Node, Bun, Rust, or flyctl.

At the start of a new app, ask the ten questions in [docs/setup-checklist.md](docs/setup-checklist.md), **in that order, one at a time**. Wait for the answer. Branch on it. Send the link from that question, say what it allows in one sentence, and say how you will check it. Do not ask them to run a command on their own computer.

1. Expo or Exact. Recommend Expo for a new app. Exact when they want Exact's screens and Exact's own updates. Then `bash scripts/init.sh --framework expo` or `--framework exact`.
2. Backend, yes or no. No is the default. Skip question 3 when they say no.
3. Only if yes: Fly account, Snapback in `backend/`, `FLY_API_TOKEN` in the agent secret store and later as a GitHub Actions secret, server keys as Fly secrets, `EXPO_PUBLIC_BACKEND_URL` as a plain EAS variable.
4. GitHub. No: [github.com/signup](https://github.com/signup). Yes: connect it to this agent and create a **private** repo from [the template](https://github.com/aidanpotts97/mobile-stack-template/generate).
5. Expo. No: [expo.dev/signup](https://expo.dev/signup). Yes: [connections](https://expo.dev/settings/connections), [access token](https://expo.dev/settings/access-tokens) saved as `EXPO_TOKEN`, then `eas init` and the project environment variables.
6. Expo Simulators. Recommend yes. If they agree, use a cloud simulator before every update or install handoff. If the plan does not include them, send [expo.dev/pricing](https://expo.dev/pricing) and do not start a session.
7. Distribution. Offer only the choices that fit the framework. **Internal build** is the recommended default. Expo Go is Expo-only and cannot run Observe. AppDrop is the Exact fallback when the signed internal build does not install. TestFlight only after they ask; standard for Expo, unproven for Exact.
8. Updates. Expo: EAS Update (`eas update:configure`, then `eas update`). Exact: do not offer EAS Update. Offer Exact's signed update (`scripts/ota-keygen.sh`, then `.eas/workflows/ota.yml`) and say that plainly.
9. Observe. Recommend yes after a real build. Expo starter is already wired. Exact: set `moduleConfig.observe.projectId` in the private app to the real project id.
10. Ask them to install [Expo Services](https://apps.apple.com/us/app/expo-services/id6822373026) and sign in. That is where they watch builds and Observe.

Never ask them to run a command on their own computer. Never ask them to paste a password into the chat. Tokens go into a secret store (EAS, GitHub Actions, Fly, or the cloud agent's secrets), not into git.

Before you start a paid thing (an EAS build, a simulator, a Fly machine), say so in plain words.

The full build order is [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md).

## Get the app on the iPhone

Internal distribution is the default for both frameworks. Do this before AppDrop or TestFlight.

1. They have a paid Apple Developer account.
2. `bash scripts/register-device.sh` and send the URL. They open it in Safari on the iPhone, install the profile (**Settings → General → VPN & Device Management**), and turn on **Developer Mode** (**Settings → Privacy & Security → Developer Mode**). [Apple's page](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).
3. After they confirm, `bash scripts/internal-build.sh --framework expo --profile preview` or `--framework exact`. The script passes `--refresh-ad-hoc-provisioning-profile`. A device registered after the last build is not in that build. Build again.
4. Send the build page link. They tap Install. No TestFlight.
5. Expo `development` is the dev-client profile (`distribution: internal`, `developmentClient: true`). Use it while native code is still changing. The everyday install is `preview`.
6. Exact `exact-ios-internal` is the signed ad hoc custom build (`.eas/build/ios-internal.yml`, no `withoutCredentials`). It is **unproven**. If the install fails, say so and use AppDrop. Do not pretend the signed Exact ipa worked.

A new or renewed Apple Developer membership can take [24–72 hours](https://developer.apple.com/help/account/reference/device-registration-updates/) before a new device can be added. If the build fails immediately after registration, wait and build again.

The non-interactive refresh needs a **team** App Store Connect API key (`EXPO_ASC_API_KEY_PATH`, `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID`), or a key already stored by `eas credentials`. An individual key cannot update profiles. [CI token docs](https://docs.expo.dev/build/building-on-ci/#optional-provide-an-asc-api-token-for-your-apple-team).

## Cloud simulator, every handoff

Before every over-the-air update and before you hand them a build, run the app on Expo Simulators and send screenshots. This spends paid minutes. Check `npx eas-cli@latest simulator:availability` first. If it is not available, send the billing link the command names and [expo.dev/pricing](https://expo.dev/pricing). Do not start a session.

Build the simulator profile first (`exact-ios-simulator` at the repo root, or `simulator` in `starters/expo-app`). Then:

```sh
npx eas-cli@latest simulator:start --help
npx eas-cli@latest simulator:start --platform ios --type agent-device --build-id <id> --name "<what you are checking>" --non-interactive
```

Screenshot a narrow phone, a normal phone, landscape, and a wide layout when `simulator:devices --platform ios` lists one. Say which width the catalog did not have. Stop the session with `simulator:stop` when the screenshots are sent. Do not commit `.env.eas-simulator`.

## Cloud only

- Builds, signing, updates, and deploys run on Expo/EAS and, if they opted in, Fly. Not on a Mac they own.
- Exact builds use the custom profiles in the root `eas.json` and `.eas/build/`. Do not run `expo prebuild` or a default React Native `eas build` for an Exact app.
- Expo builds use `starters/expo-app/eas.json`. `development` and `preview` are `distribution: internal`. `production` is `distribution: store`.
- Exact CLI pin: `npx eas-cli@27.1.0`. Expo commands (device, simulator, update, observe, submit): `npx eas-cli@latest`. Exact pin: `pins.env`.
- `bun exact.mjs test web` must pass before an Exact device build. `npm test` and `npx expo lint` in `starters/expo-app` must pass before an Expo device build.
- Do not print `EXPO_TOKEN`, private keys, webhook URLs, or `FLY_API_TOKEN`.

## Native modules before the first device build

`app.contract` already uses tabs, images (a symbol and `assets/mark.png`), SVG with a blur and a drop shadow, a sticky bar, and a native list. `app.ts` already grants fetch to `https://hooks.slack.com`.

An over-the-air update can change Contract and TypeScript. It cannot add a native module, a new grant, or a new host. Anything else the app will need (camera, location, a backend origin, another tab stack) must be linked with `bun exact.mjs add` or a grant **before** the first `exact-ios-device` build. Say that out loud before you build. A new binary starts a new update stream.

## Secrets from day one

Run `bash scripts/scan-secrets.sh` before every push. Do not commit `.env`, keys, `~/.appdrop`, build outputs, or real ids.

| Name | Where | Who makes it |
|---|---|---|
| `EXPO_TOKEN` | Cloud agent secret. GitHub Actions secret only if GitHub runs EAS CLI. | The person, on [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens) |
| `EXACT_UPDATE_PRIVATE_KEY` | EAS production secret, file | You, with `bash scripts/ota-keygen.sh` |
| `EXACT_UPDATE_PUBLIC_KEY` | EAS production, sensitive | You, the public half of that key |
| `APPDROP_UPDATE_LINK` | EAS production secret | The first AppDrop publish, which you run on an EAS machine |
| `APP_OTA_DEVICE_BUILD` | EAS production, plain text | You, after the device build |
| `EXPO_PUBLIC_SLACK_WEBHOOK_URL` | EAS production, sensitive. Optional. Extractable. | The person, if they want Slack |
| `FLY_API_TOKEN` | Cloud agent or GitHub Actions. Optional. | The person or `fly tokens create deploy` |
| `APPLE_TEAM_ID`, `ascAppId` | `eas.json` in the **private** app repo only, and only when they agree to TestFlight | Apple / App Store Connect |

The public template keeps `REPLACE_WITH_APPLE_TEAM_ID`, `REPLACE_WITH_ASC_APP_ID`, and `REPLACE_WITH_EXACT_UPDATE_PUBLIC_KEY`. Do not put a real team id or project id into this template repository.

`bash scripts/rename.sh --name "..." --bundle-id ...` before the first build. Ask them for the name and the bundle id.

## AppDrop

Use AppDrop when Exact's signed internal build does not install, or when they ask for it. It is not the default. Publish the first install link from an EAS machine (`bash scripts/appdrop.sh`), never from a laptop. Login approval links expire within minutes. Later uploads use `--update` so the phone keeps the same link, and `--force` when the build number was used before. Pass any notes flag `npx appdrop@0.7.2 --help` lists. Then store the manage link as `APPDROP_UPDATE_LINK`. `appdrop login` does not transfer the manage key in `~/.appdrop/drops.json`.

## Updates

Expo: from `starters/expo-app`, after the project exists, run `eas update:configure` so the real `updates.url` is written. Do not invent that URL. The starter already sets `"runtimeVersion": { "policy": "appVersion" }` and channels on `development`, `preview`, and `production`. Publish with `npx eas-cli@latest update --channel <channel> --message "<message>" --environment <environment>`. A native change, including a newly registered device, needs a new build. Docs: [EAS Update](https://docs.expo.dev/eas-update/getting-started/).

Exact: `bash scripts/ota-keygen.sh`, then `.eas/workflows/ota.yml` or `scripts/ota-cloud.sh`. Not `eas update`.

## Observe

Expo SDK 58 starter already wraps the root layout with `ObserveRoot` and turns on the Expo Router integration. Exact already has `"launch": ["observe"]`. Put the real EAS project id into Exact's `moduleConfig.observe.projectId` in the private app only. Recipe: [exact.expo.dev/docs/recipes/observe](https://exact.expo.dev/docs/recipes/observe). Dashboard guide: [docs.expo.dev/eas/observe/get-started](https://docs.expo.dev/eas/observe/get-started/).

## Screenshots before every update

The cloud simulator session above is required. Also check:

- 320 points wide (folded phone, such as a folded Duo)
- a normal iPhone (about 390 by 844)
- landscape
- unfolded, about 1000 points wide

The starter's `layout-mode` text is `folded`, `phone`, `landscape`, or `unfolded`. Send the screenshots in chat. Phone feedback is a screen recording plus a sentence. Long videos can be compressed on the cloud computer with `ffmpeg -vf "scale=-2:960,fps=15" -c:v libx264 -crf 28`.

## Ask first

- Do not submit to TestFlight or run the `exact-ios-store` profile until they say yes. That path is **unproven**.
- Do not merge to the default branch until they say yes.
- Do not create a Fly app unless they opt in. See `backend/README.md`.
- Do not enable the push trigger on `.eas/workflows/simulator.yml` or `ota.yml` until they know it spends build minutes.
