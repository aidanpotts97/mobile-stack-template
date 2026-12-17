# Phone-only Expo stack

December 2026. This is the long reference, not the first thing an agent reads.

The default job is an Expo app on Expo Go, an Expo cloud simulator, and AppDrop. That procedure is the fast path at the top of [AGENTS.md](../AGENTS.md). Do not ask the 10 questions. EAS Update, the simulator workflow, and the AppDrop workflow are already approved. Do not ask about their cost. Read this guide when the person wants Exact, internal distribution, TestFlight, or a server.

The person on the phone is not a developer. They type requests and tap links. The agent runs every tool on a cloud computer. Nothing in this stack needs a Mac on a desk. Builds, signing, and updates run on Expo's cloud. An optional server runs on Fly.

The agent's first read is the Expo fast path in [AGENTS.md](../AGENTS.md). This guide's Part B is for a stack that file does not already select.

When a step says **Confirm**, the agent stops and asks. That does not apply to the Expo fast path: those updates and builds are already approved.

## The stack

| Job | Tool | Where it runs |
|---|---|---|
| Write and change code | Cloud coding agent (Cursor or Grok Build cloud agents, or Claude Code) | The agent's cloud computer, used from the phone |
| Store code | GitHub | [github.com](https://github.com) |
| App framework | Exact (web, iOS, and macOS) | The agent's cloud computer. Public source: [github.com/expo/exact](https://github.com/expo/exact) |
| Build the iPhone app with no Mac, Exact app | Exact Build (`scripts/exact-build.sh`) | [exact.appdrop.app](https://exact.appdrop.app), on Linux |
| Build the iPhone app with no Mac, Expo app (and signed Exact builds) | Expo Build, custom steps in `.eas/build/` for Exact | Expo's cloud Mac image `macos-tahoe-26.6-xcode-27.2` |
| Install on a phone, default | EAS internal distribution | Expo cloud, then a link on the iPhone. No TestFlight |
| Install on a phone, Exact fallback | AppDrop | [appdrop.app](https://appdrop.app). Use when the signed Exact internal build does not install |
| Look at a change on a simulator | Expo Simulators | Expo's cloud |
| Send a build to TestFlight | Expo Submit | Expo's cloud. **Unproven for this Exact path.** |
| Ship a small fix without a new install | EAS Update for an Expo app. Exact's signed update for an Exact app | Expo's cloud |
| Run a simulator build when asked | `.eas/workflows/simulator.yml` | Expo's cloud. Off until someone starts it. |
| Optional server | Snapback on Fly | [fly.io](https://fly.io). Off unless you opt in. |
| Watch builds from the phone | Expo Services | [App Store](https://apps.apple.com/us/app/expo-services/id6822373026) |

Two command-line tools show up below. **EAS CLI** (`eas`) talks to Expo: builds, submits, workflows, simulators. **Exact's CLI** (`bun exact.mjs`) builds and tests the app. The agent runs both. You run neither.

Exact Build (`exact.appdrop.app`) is a second way to get an unsigned iPhone package if you are not using the EAS custom build. The path that has actually shipped an Exact app is the EAS custom build in this repository. Prefer that.

## Get the app on the iPhone

This is the default for an Expo app and for an Exact app. It is not TestFlight.

1. The person has the paid Apple Developer Program.
2. The agent runs `bash scripts/register-device.sh` and sends the URL. The person opens it in Safari on the iPhone, installs the configuration profile, and turns on Developer Mode. Steps and links are in [setup-checklist.md](setup-checklist.md) under "Register and install".
3. The agent starts the internal build. Expo preview: `bash scripts/internal-build.sh --framework expo --profile preview`. Exact: `bash scripts/internal-build.sh --framework exact`. Both pass `--refresh-ad-hoc-provisioning-profile`, so a phone registered after the previous build is included. A newly registered phone is not in an old build.
4. The agent sends the build page link. The person taps Install.

Expo profiles in `starters/expo-app/eas.json`:

| Profile | Settings | Use |
|---|---|---|
| `development` | `developmentClient: true`, `distribution: internal`, channel `development` | Native work still changing. The dev client can load a bundle the agent is serving |
| `preview` | `distribution: internal`, channel `preview` | The everyday install. Opens without a dev server |
| `simulator` | `ios.simulator: true` | Expo Simulators. Not an install on the phone |
| `production` | `distribution: store`, channel `production` | TestFlight and the store. Ask first |

Exact profiles in the root `eas.json`:

| Profile | Settings | Use |
|---|---|---|
| `exact-ios-internal` | `distribution: internal`, signed custom build, no `withoutCredentials` | The headline try. **Unproven.** Same signing idea as the store profile, with an ad hoc profile of registered devices |
| `exact-ios-device` | `withoutCredentials: true` | Unsigned `.ipa` for AppDrop. The fallback when the signed internal build does not install |
| `exact-ios-simulator` | simulator custom build | Expo Simulators |
| `exact-ios-store` | signed store custom build | TestFlight. **Unproven.** Ask first |

A team App Store Connect API key is required for the non-interactive device-list refresh. Names: `EXPO_ASC_API_KEY_PATH`, `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID`. Page: [App Store Connect API](https://appstoreconnect.apple.com/access/integrations/api). An individual key cannot update provisioning profiles.

| Route | Needs | How long | Best for |
|---|---|---|---|
| Internal distribution | Paid Apple Developer account, registration link, then the build link | Taps, then a cloud build. A new membership can add 24–72 hours the first time | Default install, both frameworks |
| TestFlight | That account, a yes, the TestFlight app | Often 10–15 minutes of Apple processing after an accepted upload. Exact's upload is unproven | Store path. Standard for Expo |
| AppDrop | Apple ID. Paid account lasts about a year | Cloud build, then one stable link | Exact fallback |

## What a real app taught us

These answers replace the open questions the first draft could not settle. TestFlight stays open.

1. **Exact does work with Expo.** EAS Build runs Exact through `.eas/build/*.yml`. `exact-ios-device` makes an unsigned `.ipa` (the iPhone app file) that AppDrop re-signs. `exact-ios-simulator` runs on Expo Simulators. `.eas/workflows/ota.yml` publishes an update signed with an Ed25519 key (a small signing key AppDrop accepts). Do not use `eas update`. That command is for React Native's update service. This app uses Exact's own push.

2. **Link native pieces before the first device build.** The starter already uses tabs, images, SVG effects (blur and drop shadow), a sticky bar, and a list. Over-the-air updates can change words, layout, and TypeScript. A new native module, a new permission grant, or a new server address in the grant list needs a new binary. Each new binary starts a new update stream. Pick the set before the first `exact-ios-device` build.

3. **Every key lives in the cloud from day one.** The update signing key and the AppDrop manage key are EAS secrets. AppDrop only lets the machine that first published a link replace it. The manage key sits in that machine's `~/.appdrop/drops.json`. `appdrop login` does not move the key. Publish the first link from an EAS machine, then save the manage link as `APPDROP_UPDATE_LINK`.

4. **AppDrop details.** Login approval links expire within minutes. Ask for a fresh one if the first expires. Re-uploading the same build number needs `--force`. `--update` keeps the install link the phone already has.

5. **Phone feedback works.** A screen recording plus one sentence is enough. The agent compresses a long video on the cloud computer: `ffmpeg -vf "scale=-2:960,fps=15" -c:v libx264 -crf 28`. Before every update, the agent checks screenshots at 320 points wide (a folded phone), a normal iPhone, landscape, and about 1000 points wide (unfolded).

6. **Decide the server up front.** With none, Fly is unused. A small form can post to Slack (`EXPO_PUBLIC_SLACK_WEBHOOK_URL`). That URL is inside the app, so it is extractable. Rate-limit on the client. With a real server, use Fly and Snapback (`backend/`). A new network grant still has to be in the first device build.

7. **TestFlight for Exact is unproven.** The store profile and the signing script are written. They have not completed an App Store Connect upload. Leave that section marked open until a real run succeeds. Do not start it until the person asks.

## Part A — you, on the phone

Follow [setup-checklist.md](setup-checklist.md) in order. It has the page, the secret name, and the check for every account.

Rules:

- Never paste a password into the chat. Sign in only on the official page that opens.
- Do not give the agent your Apple ID password. Use the sign-in page and, for TestFlight, the API key Expo stores.
- Only you approve payments and new paid plans.
- You cannot push to `expo/exact` or `expo/snapback`. The agent reads them, or uses the public checkout this template pins.

### Approvals you tap when the agent asks

1. **GitHub for the agent.** Lets the agent create the private repository and push code. Cursor: [cursor.com/dashboard](https://cursor.com/dashboard). Claude Code: [claude.ai/code](https://claude.ai/code).
2. **GitHub for Expo.** [expo.dev/settings/connections](https://expo.dev/settings/connections). Expo can then build from the repository.
3. **Expo access token.** [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens). Saved as `EXPO_TOKEN` in the agent's secret store.
4. **AppDrop login.** The link the agent sends. It expires in minutes. It lets the cloud computer manage apps on your AppDrop account for about a year.
5. **First AppDrop install.** The install link. Set up the AppDrop VPN, sign in with your Apple ID on that page, turn on Developer Mode if asked. One VPN at a time. Tailscale users need the agent's relay setup, which the agent runs.
6. **TestFlight only, if you ask for it.** Sign in to Apple once when the agent runs credentials. Expo stores the API key. If the agent cannot create the App Store record, you create it at [appstoreconnect.apple.com/apps](https://appstoreconnect.apple.com/apps) and send the Apple ID number (`ascAppId`).
7. **Fly only, if you want a server.** Sign in at [fly.io/dashboard](https://fly.io/dashboard) when asked, or make a token at [fly.io/user/personal_access_tokens](https://fly.io/user/personal_access_tokens).

## Part B — the agent

Do the phases in order. At the end of each phase, say in plain words what you did and what the person taps next. Explain any jargon in one line. Read [AGENTS.md](../AGENTS.md) as well.

The Expo fast path is pre-approved: publish the preview update, start the simulator workflow, and start the AppDrop workflow without asking about cost. For Fly, TestFlight, or a new paid Apple step, say so in one sentence and wait.

Product names to use: Expo Build, Expo Submit, Expo Simulators, Expo Hosting. For the small update, say "Exact update" so nobody confuses it with `eas update`.

### Phase 1 — tools

1. On the cloud computer, run `bash scripts/init.sh`. That installs Bun 1.4.2 if needed and checks out public Exact at the commit in `pins.env`, outside the repo, at `../vendor/exact` when that directory is writable.
2. Run `bun exact.mjs test web`. It must pass.
3. Run `bun test suggest.test.ts`.
4. Run `bash scripts/scan-secrets.sh` before every push.
5. Install EAS CLI when a build is next: `npx eas-cli@27.1.0`. Use `EXPO_TOKEN`. Run `npx eas-cli@27.1.0 whoami` and tell the person the account name. Do not print the token.
6. Install flyctl only after they opt into `backend/`.

### Phase 2 — repository

1. The app repository is a **private** repository made from this template: [generate](https://github.com/aidanpotts97/mobile-stack-template/generate). Do not put real ids into the public template.
2. Ask for the app name and the bundle id. Run `bash scripts/rename.sh --name "Name" --bundle-id com.example.name`.
3. Run the web test again.
4. There is no separate backend repository unless they opt in. The optional server is `backend/` in this same repository.

`aidanpotts97/exact2` is a public checkout of the framework plus the Snapback client. Read it. Do not push to it. The app does not live in that repository. Public `expo/exact` is the pin this template builds with (`pins.env`). It does not include the Snapback client.

### Phase 3 — the app

The starter is already an Exact app: `app.contract` (the view), `app.ts` (the data), `app.test.contract` (the tests), `app.json` (Exact's manifest), `app.config.js` (what Expo reads).

`bun exact.mjs web` prints a local URL. Share it with the person if the cloud computer can expose it. That preview is not the phone install.

Before the first device build, list every native capability the app will need. The starter already links tabs, images, SVG effects, sticky layout, a list, and fetch to `https://hooks.slack.com`. Add anything else now (`bun exact.mjs add <module>`, or a grant in `app.ts`). Say which ones you added and why a later update cannot add them.

`app.json` sets `deploy.store.ios` to `"A"` and channel `prod` to `appdrop`, so the binary can take Exact updates. The public key placeholder is replaced at build time by `scripts/ota-install-key.sh`. Do not commit the real public key over the placeholder in the public template. In the private app, the EAS variable supplies it.

Orientation is `any`, so portrait and landscape both work.

### Phase 4 — Expo project

1. `npx eas-cli@27.1.0 init` (or `build:configure`) in the private app. Put `EAS_PROJECT_ID`, `EXPO_OWNER`, and `EXPO_SLUG` in the environment the cloud build sees. `app.config.js` reads them. Do not invent a project id.
2. Ask the person to finish [expo.dev/settings/connections](https://expo.dev/settings/connections) if GitHub is not connected. Then link this repository on the project's GitHub settings. Docs: [building from GitHub](https://docs.expo.dev/build/building-from-github).
3. Tell them a build spends Expo resources, then continue.

### Phase 5 — the update key (agent generates it)

On the cloud computer, after `scripts/init.sh`:

```sh
bash scripts/ota-keygen.sh
```

That prints the public key only. Upload, without printing the private key:

```sh
npx eas-cli@27.1.0 env:create --name EXACT_UPDATE_PRIVATE_KEY --type file \
  --value "$HOME/.mobile-stack-keys/app-updates.pem" \
  --environment production --visibility secret --scope project --non-interactive
npx eas-cli@27.1.0 env:create --name EXACT_UPDATE_PUBLIC_KEY --value '<public key>' \
  --environment production --visibility sensitive --scope project --non-interactive
```

Delete the pem from the machine after EAS has accepted the file. The person does not generate this key. Dashboard, if they want to look: project → Environment variables. Docs: [manage environment variables](https://docs.expo.dev/eas/environment-variables/manage/).

`EXACT_UPDATE_GENESIS=1` is already on the build profiles. That starts a new update stream. Do not change the signing algorithm later. AppDrop needs Ed25519 (32 bytes). A different algorithm is a new binary and a new stream.

### Phase 6 — build profiles

Already in `eas.json`. Do not add a default React Native profile.

| Profile | Result | Use |
|---|---|---|
| `exact-ios-device` | Unsigned `.ipa` | AppDrop re-signs it |
| `exact-ios-simulator` | Simulator `.app` in a tar.gz | Expo Simulators |
| `exact-ios-store` | Signed `.ipa` | TestFlight. **Unproven. Ask first.** |

`submit.production.ios.appleTeamId` and `ascAppId` stay `REPLACE_WITH_...` until the person agrees to TestFlight. Then replace them in the private repository only.

`EXACT_NON_EXEMPT_ENCRYPTION=false` on the store profile means the app only uses standard HTTPS. If that stops being true, change it before a store build. **Confirm** with the person.

Image and CLI: `macos-tahoe-26.6-xcode-27.2`, `eas-cli@27.1.0`, resource class `large`. The Exact checkout is cloned beside the repo because the bake refuses symlinks inside the app.

### Phase 7 — simulator

This spends Expo minutes. Say so.

```sh
npx eas-cli@27.1.0 build --profile exact-ios-simulator --platform ios --non-interactive --no-wait
```

When it finishes, start a session with that build id (`eas simulator:start`). Send screenshots at the four widths in AGENTS.md. Stop the session when you are done.

`.eas/workflows/simulator.yml` is manual (`workflow_dispatch`) so a push does not spend minutes by surprise. Ask before adding a push trigger. The project must be linked to GitHub first.

A release build holds old code. After a native change, make a new build. After a Contract or TypeScript change, an Exact update can ride the existing binary if the native set did not change.

### Phase 8 — TestFlight (unproven, ask first)

Do not run this phase until the person says yes.

1. They sign in to Apple once: `npx eas-cli@27.1.0 credentials --platform ios`. Choose the production profile. Expo makes the App Store Connect API key. Only an Account Holder or Admin can make a team key. Key page, if they open it themselves: [appstoreconnect.apple.com/access/integrations/api](https://appstoreconnect.apple.com/access/integrations/api).
2. Replace `REPLACE_WITH_APPLE_TEAM_ID` and `REPLACE_WITH_ASC_APP_ID` in the private `eas.json`. The number is on the app's App Information page. Create the record at [appstoreconnect.apple.com/apps](https://appstoreconnect.apple.com/apps) if you cannot.
3. Build `exact-ios-store`. That profile does **not** set `withoutCredentials`. `.eas/build/ios-store.yml` sources `scripts/eas-sign.sh`, which imports EAS-managed credentials and exports `EXACT_IDENTITY` and `EXACT_PROFILE`. The script does not print the certificate.
4. `npx eas-cli@27.1.0 submit --platform ios --profile production --id <build id> --non-interactive`.

Tell them Apple's processing often takes 10 to 15 minutes, and that this Exact upload has not been proven yet. A green EAS build is not the same as Apple accepting it.

There is no `submit-ios.yml` in this template on purpose. Add one only after a manual upload has succeeded, and only with their yes.

### Phase 9 — AppDrop, only as the Exact fallback

The default phone install is internal distribution, earlier in this guide. Use this phase when `exact-ios-internal` does not install, or when they asked for AppDrop.

1. Say that the device build spends Expo minutes.
2. Build: `npx eas-cli@27.1.0 build --profile exact-ios-device --platform ios --non-interactive --no-wait`. Or run the **Device** workflow (`.eas/workflows/device.yml`) by hand.
3. On **that same cloud machine**, `npx appdrop@0.7.2 login` and send the approval link immediately (it expires in minutes).
4. `bash scripts/appdrop.sh --build-id <id>`. The first run creates the install link.
5. Send the install link. They do the one-time phone setup (Part A).
6. Copy the manage link (`npx appdrop links`) into the EAS secret `APPDROP_UPDATE_LINK`. Do not commit it. Do not paste the manage key into a public place.
7. Save the build id as the plain EAS variable `APP_OTA_DEVICE_BUILD`. A simulator build id, if you publish simulator updates, is `APP_OTA_SIM_BUILD`. They are different streams. Do not mix the receipts.
8. Later: `bash scripts/appdrop.sh --build-id <id> --force` when the build number was used before. The script adds `--update` from `APPDROP_UPDATE_LINK`.

A free Apple ID install stops opening after about 7 days. Auto-update does not clearly reset that date. The AppDrop docs do not promise it. **Confirm** if someone is blocked. Expiry shows in their AppDrop library. Widgets, extensions, and a Watch app need the paid Developer account.

Fallback if AppDrop is down: Expo internal distribution (`distribution: internal`, `eas device:create`). Say so before you switch. The device profile is already internal and unsigned for AppDrop. Internal distribution with Expo signing is a different path.

### Phase 10 — small updates

Not `eas update`.

1. Screenshot-check at 320, a normal iPhone, landscape, and about 1000 points.
2. Run `.eas/workflows/ota.yml` by hand, or `APP_EAS_CACHE=1 bash scripts/ota-cloud.sh` on a machine that has the EAS file secret.
3. The script writes the private key to a temp file, mode 600, fetches the device receipt, and pushes. It does not print the key.
4. If `EXPO_PUBLIC_SLACK_WEBHOOK_URL` is set, that publish bakes it into `suggest-env.ts` for that run only. The committed file stays empty. Remind them the URL is extractable.
5. Tell them to close and reopen the app. `deploy.activate` is `immediate`, and the check interval is 60 seconds.

Native changes still need Phase 9, then a new `APP_OTA_DEVICE_BUILD`.

### Phase 11 — server, only if they opt in

Default: skip. Say "no backend" in the hand-off.

If they want Fly + Snapback, read [backend/README.md](../backend/README.md) and do it **before** the first device build if the app will call the server (the fetch grant is native).

1. They make a Fly account: [fly.io/app/sign-up](https://fly.io/app/sign-up). Tell them a machine can cost money: [fly.io/pricing](https://fly.io/pricing).
2. Ask for the app name and region. Replace `REPLACE_WITH_FLY_APP_NAME` in `backend/fly.toml`.
3. Token: they open [fly.io/user/personal_access_tokens](https://fly.io/user/personal_access_tokens), or you run `fly tokens create deploy` after they sign in. Save the whole line as `FLY_API_TOKEN` in the agent secret store or as a GitHub Actions secret (`https://github.com/OWNER/REPO/settings/secrets/actions`). Never commit it.
4. On the cloud computer: install flyctl, then `bash backend/deploy.sh`. Or start the **Fly backend** GitHub workflow by hand. It does not run on push.
5. Put database URLs and third-party API keys in Fly secrets, not in the app.
6. The phone calls `https://<fly-app-name>.fly.dev`. That URL may be `EXPO_PUBLIC_BACKEND_URL`. It is public. Check `GET /auth/config`. Production `GET /` returns 401. That is the server refusing an anonymous data read.

The Snapback client is not inside public `expo/exact`. It is in [exact2's snapback4 guide](https://github.com/aidanpotts97/exact2/blob/main/snapback4/README.md), pinned to snapback4 **0.4.33**, which is the version `backend/package.json` installs. The schema in this template is the guestbook example with dev personas. Production serving refuses personas. Switch to password accounts before real users.

This Fly module is **untested** in this template. Do not tell them it is live until `/auth/config` answers on their app's URL.

### Phase 12 — web, and macOS if they ask

Web: `bash scripts/eas-web.sh`, then `npx eas-cli@27.1.0 deploy` (Expo Hosting). The first deploy asks for a preview name. Confirm they want a public web URL. Fly is for the server, not the default place for the web build.

macOS: Exact Build's HTTP API lists iPhone and iPad, not Mac. An EAS Mac image can build macOS without their computer, the same way the iOS profiles use `macos-tahoe-26.6-xcode-27.2`. This template does not include a macOS profile. Add one only if they ask. AppDrop can share a Mac app and does not sign it, so the Mac shows a warning on open. **Confirm** before you spend a Mac build on it.

### Phase 13 — hand-off

Run the verification checklist. Give them one short note with links: the private repository, the Expo project, the AppDrop install link, the web URL if any, the Fly URL if any. List anything still marked Confirm. Do not include TestFlight as done.

## Secrets map

A secret never goes in git, in the app bundle, or in the chat. The checklist is the page-by-page version. This is the map.

| Name | Allows | Who makes it | Where |
|---|---|---|---|
| `EXPO_TOKEN` | EAS CLI with no sign-in prompt | The person, [access tokens](https://expo.dev/settings/access-tokens) | Agent secret. GitHub Actions secret only if GitHub runs EAS CLI |
| `EXPO_ASC_API_KEY_PATH`, `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID` | Refresh the internal device list and submit | The person, [API keys](https://appstoreconnect.apple.com/access/integrations/api), or Expo during `eas credentials` | EAS secrets. The path is a `.p8` file. Not in git |
| `EXACT_UPDATE_PRIVATE_KEY` | Signs Exact updates | The agent, `scripts/ota-keygen.sh` | EAS production file secret |
| `EXACT_UPDATE_PUBLIC_KEY` | The phone checks the signature | The agent, same key pair | EAS production, sensitive. Baked into the binary |
| `APPDROP_UPDATE_LINK` | Replace the install the phone already has | First publish on an EAS machine | EAS production secret |
| AppDrop install link | Install the newest build | AppDrop | Chat. Not a secret. Anyone with it can install |
| `APP_OTA_DEVICE_BUILD` | Which binary the update matches | The agent, after the device build | EAS production, plain text |
| App Store Connect API key | Expo submits without another Apple sign-in | Expo, during credentials | Expo. Not in git |
| `ascAppId`, team id | Which App Store app to upload | Apple, when the record exists | Private `eas.json` only, and only for TestFlight |
| `FLY_API_TOKEN` | Deploy the optional server | The person or `fly tokens create deploy` | Agent secret or GitHub Actions secret |
| Fly app secrets | The server reaches its database | The agent | Fly, not the app |
| `EXPO_PUBLIC_SLACK_WEBHOOK_URL` | Optional Slack post | The person | EAS, sensitive. **Extractable.** Optional |
| `EXPO_PUBLIC_BACKEND_URL` | The app finds the server | Fly, after deploy | EAS, plain text. Not a secret |
| GitHub connection | Expo builds from the repo | The person approves | Expo |
| Exact checkout | Compile the app | Public git pin | Not a secret |

Anything inside the app bundle can be read by anyone who has the app. The app holds public values only. Private keys stay on Expo, on Fly, or in the agent secret store.

## Daily loop

1. They ask for a change in the agent's phone app.
2. You change code on a new branch and push it.
3. You check the four widths and send screenshots.
4. They say "ship it" or ask for more changes.
5. You do not merge until they say so.
6. A small Contract or TypeScript fix is an Exact update (Phase 10), not a new binary.
7. A native change is a new device build and `scripts/appdrop.sh --update`.
8. They watch the build in Expo Services and tap the same AppDrop link.

## Verification checklist

Run this at hand-off. Mark each line done or still open.

- [ ] They walked [setup-checklist.md](setup-checklist.md). Optional Slack and Fly are either done or explicitly skipped.
- [ ] The app repository is private. This template is still public and still has no real ids.
- [ ] `bash scripts/scan-secrets.sh` passes.
- [ ] `bun exact.mjs test web` passes.
- [ ] `bun test suggest.test.ts` passes.
- [ ] The Expo account name from `eas whoami` matches theirs.
- [ ] Native modules they will need are already in the contract or grants, and you told them a later update cannot add more.
- [ ] A simulator session opened the app and screenshots at 320, a normal iPhone, landscape, and about 1000 points were sent.
- [ ] The AppDrop link installs on their iPhone, and a second build reaches the same link with `--update`.
- [ ] An Exact update reaches that install, or the first update is still waiting on `APP_OTA_DEVICE_BUILD` and the signing key.
- [ ] Web, if they wanted it, opens on the phone.
- [ ] Fly, if they wanted it, answers `GET /auth/config`. If they did not, the hand-off says "no backend".
- [ ] TestFlight is listed as **unproven**, unless a real upload has been accepted. Do not check this box on a guess.
- [ ] macOS is either skipped or listed as a follow-up. This template does not build it by default.

## Open questions

Settled:

- Exact and Expo Build, Simulators, and Exact updates: yes, through the files in this repository.
- Where the backend lives: Snapback4 0.4.33 on Fly, optional, `backend/`. The client guide is exact2's `snapback4/README.md`. Public expo/exact does not ship that client.
- Whether to reuse the exact2 repository as the app: no. Start a new private app from this template. Read exact2. Do not develop the app inside it.
- Web hosting: Expo Hosting (`eas deploy`) for the web build. Fly only for the optional server.
- Which agent: a cloud agent that can use GitHub and hold secrets. Cursor / Grok Build cloud agents and Claude Code are the ones named here. Muse and Dots are not documented in this template. **Confirm** before you depend on them having an Expo plugin.
- Expo Services: it lists workflows, builds, updates, and submissions, can install or cancel a build, and can open Expo Simulators on iOS. [App Store page](https://apps.apple.com/us/app/expo-services/id6822373026). [Expo's note](https://expo.dev/changelog/expo-services-app).

Still open:

- **TestFlight for an Exact app.** The signing steps are written. No upload from this stack has been shown to finish in App Store Connect. Keep asking before any store build.
- **AppDrop cost, and whether a new build resets the 7-day free Apple ID expiry.** Not stated in the docs this guide used. Confirm with AppDrop if a free account is about to expire.
- **Which Expo plan includes simulators.** Send them [expo.dev/pricing](https://expo.dev/pricing) and wait. Do not start a paid plan yourself.
- **Fly's price for this small machine.** Send [fly.io/pricing](https://fly.io/pricing) before the first deploy. The template machine is one shared CPU and 256 MB, always on, with a 1 GB volume. That combination was not priced or deployed from this repository.
- **macOS as a product they ship.** Possible on an EAS Mac image. Not set up here. AppDrop will not sign the Mac app.

## Sources

- [Expo: AI agents](https://docs.expo.dev/ai)
- [Expo access tokens](https://docs.expo.dev/accounts/programmatic-access)
- [Environment variables](https://docs.expo.dev/eas/environment-variables/manage/)
- [Build from GitHub](https://docs.expo.dev/build/building-from-github)
- [Submit to the App Store](https://docs.expo.dev/submit/ios/)
- [Exact](https://github.com/expo/exact)
- [Exact Build for agents](https://exact.appdrop.app/agents.md)
- [Snapback4 guide](https://github.com/aidanpotts97/exact2/blob/main/snapback4/README.md)
- [Fly tokens](https://fly.io/docs/security/tokens)
- [AppDrop](https://appdrop.app)
- [Expo Services changelog](https://expo.dev/changelog/expo-services-app)
