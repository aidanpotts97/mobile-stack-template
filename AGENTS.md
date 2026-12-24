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

**Read [app-plan.yml](app-plan.yml) first.** It is the app's choices file: app type, backend, how the app gets on the iPhone, and each Expo service. Every line lists all its allowed values, so it is also the list of what you can build here. Run `bash scripts/plan.sh` to check it and print the plan. Build only what it turns on. When the person says they changed the file, run `scripts/plan.sh` again, say in plain words what changed, and do the setup for the new choices. If `plan.sh` reports a problem, tell them which line and the allowed values. After the questions, write their answers into `app-plan.yml` and commit it, so the file always matches the app.

Your first message on a new app is this block, unchanged. Do not split it into separate questions.

```text
This template builds two kinds of app. Both use Expo Simulators (cloud iPhone), Expo Workflows (cloud jobs), AppDrop, and an optional Snapback server on Fly.
- Expo app (standard React Native with Expo Router). iPhone, and web if you want it. Built with Expo Build. Also has: Expo Go, Expo Update, Observe, internal builds, TestFlight and Expo Launch. The usual choice.
- Exact app. iPhone, web and Mac from one codebase. Built with Exact Build in about a minute, with no Mac. Each fix is a new build from the same AppDrop link. Observe is off with Exact Build for now, because it is a little over a size limit. TestFlight goes through Expo Build and has not run from this template yet. No Expo Go, Expo Update or Expo Launch.

Here are 11 choices for the new app. Just brain-dump your answers, voice-to-text is fine, skip anything you're unsure of and I'll use the recommended default.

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
11. Other places to run: web (both kinds), or a Mac app (Exact only)? Recommended: no, until you need it.

I'll play back the plan on one screen and save it in app-plan.yml, which you can change any time. Then I'll only ask for the sign-ups and tokens we actually need, each with a link. You will not run commands on your own computer.
```

Read the reply. Fill the value from `app-plan.yml` for anything skipped or unclear (the template's values are the recommended defaults). Play back a one-screen summary of the plan and wait for a yes or a correction. Then do the setup. Ask a follow-up only when they must sign up or create a token. Each follow-up is one link from [docs/setup-checklist.md](docs/setup-checklist.md). Do not ask them to run a command on their own computer.

How the answers map:

1. Expo: `bash scripts/init.sh --framework expo` in `starters/expo-app`. Exact: `--framework exact` at the repository root, then sign in to Exact Build (see [Exact Build](#exact-build-exact-apps)).
2. No backend is the default. Skip Fly when they say no.
3. Only if yes: Fly + Snapback, `FLY_API_TOKEN` in the agent secret store and as a GitHub Actions secret, server keys as Fly secrets, `EXPO_PUBLIC_BACKEND_URL` as a plain EAS variable.
4. No GitHub account: [github.com/signup](https://github.com/signup). Yes: connect it here and create a private repo from [the template](https://github.com/aidanpotts97/mobile-stack-template/generate).
5. No Expo account: [expo.dev/signup](https://expo.dev/signup). Yes: [connections](https://expo.dev/settings/connections), [access token](https://expo.dev/settings/access-tokens) saved as `EXPO_TOKEN`, then `eas init` and project environment variables.
6. Simulators default to yes. Use a cloud simulator before every update or install handoff. If the plan does not include them, send [expo.dev/pricing](https://expo.dev/pricing) and do not start a session.
7. Internal build is the default. Expo Go is Expo-only; Observe is off there (`src/lib/observe.ts` skips it). AppDrop works for both: Expo uses the `appdrop` profile, Exact uses `bash scripts/exact-build.sh share` (or `exact-ios-device` when `exact_builder: expo-build`). For an Exact app on Exact Build, AppDrop is the install route, because Exact Build makes an unsigned app. TestFlight is standard for Expo. For Exact it has not run from here yet. Do not submit until they chose it. Expo Launch is a TestFlight route for an Expo app in a **public** repo only; see the README.
8. Yes is the default. Expo: `eas update:configure`, then `eas update`. Exact on Exact Build: each fix is a new Exact Build sent to the same AppDrop link (`scripts/exact-build.sh share`). Exact on Expo Build: `scripts/ota-keygen.sh` and `.eas/workflows/ota.yml`. Not EAS Update. Say that plainly.
9. Observe defaults to yes after a real build. The Expo starter is already wired. Exact: set `moduleConfig.observe.projectId` in the private app to the real project id.
10. Send [Expo Services](https://apps.apple.com/us/app/expo-services/id6822373026) and ask them to install it and sign in.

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
6. Exact `exact-ios-internal` is the signed ad hoc custom build (`.eas/build/ios-internal.yml`, no `withoutCredentials`). It has **not run yet**. If the install fails, say so and use AppDrop. Do not pretend the signed Exact ipa worked.

A new or renewed Apple Developer membership can take [24–72 hours](https://developer.apple.com/help/account/reference/device-registration-updates/) before a new device can be added. If the build fails immediately after registration, wait and build again.

The non-interactive refresh needs a **team** App Store Connect API key (`EXPO_ASC_API_KEY_PATH`, `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID`), or a key already stored by `eas credentials`. An individual key cannot update profiles. [CI token docs](https://docs.expo.dev/build/building-on-ci/#optional-provide-an-asc-api-token-for-your-apple-team).

## Cloud simulator, every handoff

Before every over-the-air update and before you hand them a build, run the app on Expo Simulators and send screenshots. This spends paid minutes. Check `npx eas-cli@latest simulator:availability` first. If it is not available, send the billing link the command names and [expo.dev/pricing](https://expo.dev/pricing). Do not start a session.

Build the simulator app first: for an Exact app, `bash scripts/exact-build.sh build --target simulator` (prints the `.app` path), or the `exact-ios-simulator` profile on Expo Build; for an Expo app, the `simulator` profile in `starters/expo-app`. With a build id:

```sh
npx eas-cli@latest simulator:start --help
npx eas-cli@latest simulator:start --platform ios --type agent-device --build-id <id> --name "<what you are checking>" --non-interactive
```

With the Exact Build `.app`, start the session without `--build-id`, then install and open it (not yet run with this template):

```sh
npx eas-cli@latest simulator:start --platform ios --type agent-device --name "<what you are checking>" --non-interactive
npx eas-cli@latest simulator:control app.install dist/simulator/Payload/<Name>.app
```

Screenshot a narrow phone, a normal phone, landscape, and a wide layout when `simulator:devices --platform ios` lists one. Say which width the catalog did not have. Stop the session with `simulator:stop` when the screenshots are sent. Do not commit `.env.eas-simulator`.

## Cloud only

- Builds, signing, updates, and deploys run on Expo/EAS and, if they opted in, Fly. Not on a Mac they own.
- Exact builds use Exact Build (`scripts/exact-build.sh`) unless `app-plan.yml` says `exact_builder: expo-build`. The custom Expo Build profiles in the root `eas.json` and `.eas/build/` are for a signed internal build, TestFlight, or that setting. Do not run `expo prebuild` or a default React Native `eas build` for an Exact app.
- Expo builds use `starters/expo-app/eas.json`. `development` and `preview` are `distribution: internal`. `production` is `distribution: store`.
- Exact CLI pin: `npx eas-cli@27.1.0`. Expo commands (device, simulator, update, observe, submit): `npx eas-cli@latest`. Exact pin: `pins.env`.
- `bun exact.mjs test web` must pass before an Exact device build. `npm test` and `npx expo lint` in `starters/expo-app` must pass before an Expo device build.
- Do not print `EXPO_TOKEN`, `EXACT_TOKEN` or `~/.exact-build-token`, private keys, webhook URLs, or `FLY_API_TOKEN`.

## Native modules before the first device build

`app.contract` already uses tabs, images (a symbol and `assets/mark.png`), SVG with a blur and a drop shadow, a sticky bar, and a native list. `app.ts` already grants fetch to `https://hooks.slack.com`.

An over-the-air update can change Contract and TypeScript. It cannot add a native module, a new grant, or a new host. Anything else the app will need (camera, location, a backend origin, another tab stack) must be linked with `bun exact.mjs add` or a grant **before** the first `exact-ios-device` build. Say that out loud before you build. A new binary starts a new update stream.

## Secrets from day one

Run `bash scripts/scan-secrets.sh` before every push. Do not commit `.env`, keys, `~/.appdrop`, build outputs, or real ids.

| Name | Where | Who makes it |
|---|---|---|
| `EXPO_TOKEN` | Cloud agent secret. GitHub Actions secret only if GitHub runs EAS CLI. | The person, on [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens) |
| `EXACT_TOKEN` | Cloud agent secret, or `~/.exact-build-token` (mode 600). Lasts 30 days. Exact apps on Exact Build | You, with `bash scripts/exact-build.sh login`; the person approves in Expo |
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

AppDrop gives one share link. It signs the app on each phone with that person's Apple ID, so the build is unsigned and needs no Apple credentials. A free Apple ID install lasts about 7 days; a paid account about a year.

- Expo app: workflow `starters/expo-app/.eas/workflows/appdrop.yml` (profile `appdrop`, custom steps in `starters/expo-app/.eas/build/appdrop-unsigned.yml`).
- Exact app on Exact Build: `bash scripts/exact-build.sh share` on the cloud computer. It builds the unsigned `.ipa` and runs `scripts/appdrop.sh`, which keeps one link in `$HOME/.mobile-stack-appdrop/url` or `APPDROP_UPDATE_LINK`.
- Exact app on Expo Build: workflow `.eas/workflows/appdrop.yml` (profile `exact-ios-device`). Also the fallback when Exact's signed internal build does not install.

Each workflow run makes a new share link unless `update_link` is set. To keep one link, make it once with `bash scripts/appdrop.sh` on an EAS machine (or `npx appdrop links` there after a publish), store the update link as the secret `APPDROP_UPDATE_LINK`, then uncomment `update_link` in the workflow. Login approval links expire within minutes. Re-uploading the same build number needs `--force`; the Expo `appdrop` profile auto-increments the build number. `appdrop login` does not transfer the manage key in `~/.appdrop/drops.json`.

## Expo Go (Expo app only)

A quick look with no build: from `starters/expo-app`, `npx expo start --go --tunnel ngrok` (install `@expo/ngrok` globally first, or log in and use the default tunnel). Send the `exp://` link, or open it on a cloud iPhone with Expo Go (`simulator:start` with Expo Go and the tunnel URL). Expo Go cannot load new native modules and does not run Observe; anything native needs a real build.

## Workflows

Every workflow is `workflow_dispatch` only. Start one with `npx eas-cli@latest workflow:run <file>.yml` from the app folder, or from the Expo dashboard or the Expo Services app.

| Expo app (`starters/expo-app/.eas/workflows`) | What it does |
|---|---|
| `internal.yml` | Signed internal build (`preview`) with a refreshed ad hoc profile |
| `simulator.yml` | Simulator build, then the Maestro check in `maestro/` |
| `appdrop.yml` | Unsigned device build, then an AppDrop share link |
| `update.yml` | Expo Update to the `preview` channel (input `channel` for `production`) |
| `testflight.yml` | Store build, then TestFlight. Ask first |
| `web.yml` | Expo Hosting preview deploy |

| Exact app (`.eas/workflows`) | What it does |
|---|---|
| `device.yml` | Unsigned device build |
| `simulator.yml` | Simulator build |
| `appdrop.yml` | Unsigned device build, then an AppDrop share link |
| `ota.yml` | Exact signed update |
| `testflight.yml` | Store build, then TestFlight. Not yet run. Ask first |
| `web.yml` | Web build, then a preview address on Expo Hosting. Anyone with the address can open it |
| `mac.yml` | Mac app, kept as a zip on the run's page |

For an Expo app built from GitHub, set the Expo project's base directory to `starters/expo-app` (Project settings → GitHub), or move the starter to the repository root in the private copy.

## Updates

Expo: from `starters/expo-app`, after the project exists, run `eas update:configure` so the real `updates.url` is written. Do not invent that URL. The starter already sets `"runtimeVersion": { "policy": "appVersion" }` and channels on `development`, `preview`, and `production`. Publish with `npx eas-cli@latest update --channel <channel> --message "<message>" --environment <environment>`. A native change, including a newly registered device, needs a new build. Docs: [EAS Update](https://docs.expo.dev/eas-update/getting-started/).

Exact on Exact Build: a fix is a new build in seconds, sent to the same AppDrop link with `bash scripts/exact-build.sh share`. Exact Build reuses the last binary when native code did not change.

Exact on Expo Build: `bash scripts/ota-keygen.sh`, then `.eas/workflows/ota.yml` or `scripts/ota-cloud.sh`. Not `eas update`.

## Web and Mac (Exact apps)

One codebase makes all three. `app.json` already names `web`, `ios` and `macos`. Turn them on in `app-plan.yml` (`web: yes`, `mac: yes`).

- **Web:** `bun exact.mjs web` on your computer. `bash scripts/eas-web.sh` builds it into `dist/`. `.eas/workflows/web.yml` builds it and makes a preview address on Expo Hosting. Ask before you put an app with private data online, and before you use `--prod`.
- **Mac:** Exact Build does not make Mac apps. `.eas/workflows/mac.yml` builds one on an Expo cloud Mac, and `bash scripts/eas-macos.sh` does the same on any Mac with Xcode. The zip has no Apple Developer ID signature, so macOS asks before it opens the app. Each change is a new build. For signing, notarizing and automatic updates, read `docs/recipes/mac-binary-updates.md` in the Exact checkout. That needs the person's paid Apple account.

Which Exact, and why not the newest: [docs/exact-versions.md](docs/exact-versions.md).

## Exact Build (Exact apps)

[Exact Build](https://exact.appdrop.app) ([docs](https://exact.appdrop.app/docs)) is the default builder for an Exact app (`exact_builder: exact-build` in `app-plan.yml`). You upload the app folder, and it sends back an iPhone `.ipa` in seconds. It runs on Linux, so there is no Mac and no Expo Build step. It is an early public alpha: say so if a build fails on its side.

1. Sign in once, with the person's Expo account: `bash scripts/exact-build.sh login`. Send them the printed link. They sign in to Expo, approve, and read you a number. Then `bash scripts/exact-build.sh login --match <number>`. The token lasts 30 days and is saved in `~/.exact-build-token`, or store it as the agent secret `EXACT_TOKEN`. Check with `bash scripts/exact-build.sh whoami`.
2. `bun exact.mjs test web` must pass first.
3. Device build: `bash scripts/exact-build.sh build`. The `.ipa` lands in `dist/`. It is **unsigned**, so it installs through AppDrop, not as an internal build or on TestFlight.
4. Build and share in one step: `bash scripts/exact-build.sh share`. The first run makes an AppDrop link; later runs update the same link.
5. Simulator app for Expo Simulators: `bash scripts/exact-build.sh build --target simulator` (see [Cloud simulator](#cloud-simulator-every-handoff)).
6. `bash scripts/exact-build.sh pack` lists exactly what is uploaded: the Exact app files at the root, without `starters/`, `backend/`, `docs/`, `scripts/` or build output.

The script uploads a copy of the app, never changing the repository's `app.json`. In that copy it writes the update public key (from `EXACT_UPDATE_PUBLIC_KEY`, or the private key in `~/.mobile-stack-keys/app-updates.pem`, which it makes once if neither exists; save the printed public half as `EXACT_UPDATE_PUBLIC_KEY`). It also leaves Observe out of `"launch"`, because Observe's launch code is over Exact's 32 KiB launch limit (33,459 bytes, tested again on December 24, 2026). Say plainly that Observe is off in Exact Build installs. `EXACT_BUILD_KEEP_OBSERVE=1` keeps it, for when the limit changes.

What the script does for you: it asks for the Exact commit from `pins.env` (prebuilt commits build fastest; Exact Build may use its own nearest snapshot instead), reuses the last build's binary when native code did not change (`--full` turns that off), and sets a build number from the clock so AppDrop accepts each update. Limits per Expo account: 15 build minutes an hour, 60 a day, 4 hours a week, 4 builds at once. Builds that fail on the service side do not count.

Use Expo Build instead (`exact_builder: expo-build`) when the person wants a signed internal build or TestFlight, or Exact's signed over-the-air updates (`ota.yml`). Those need the profiles in `.eas/build/`.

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

- Do not run either `testflight.yml`, submit to TestFlight, or run the `exact-ios-store` or Expo `production` profile until they say yes. The Exact path has **not run from this template yet**.
- Do not make the app repository public for Expo Launch unless they say yes.
- Do not merge to the default branch until they say yes.
- Do not create a Fly app unless they opt in. See `backend/README.md`.
- Do not enable the push trigger on `.eas/workflows/simulator.yml` or `ota.yml` until they know it spends build minutes.
