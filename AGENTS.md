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

At the start of a new app, walk [docs/setup-checklist.md](docs/setup-checklist.md) from the top. Ask for **one item at a time**. With each item, send the direct link, say what it allows in one sentence, and say how you will check it. Do not continue to the next item until that one is done or they tell you to skip an optional item.

Never ask them to run a command on their own computer. Never ask them to paste a password into the chat. Tokens go into a secret store (EAS, GitHub Actions, Fly, or the cloud agent's secrets), not into git.

Before you start a paid thing (an EAS build, a simulator, a Fly machine), say so in plain words.

The full build order is [docs/phone-only-stack-guide.md](docs/phone-only-stack-guide.md).

## Cloud only

- Builds, signing, updates, and deploys run on Expo/EAS and, if they opted in, Fly. Not on a Mac they own.
- Do not run `expo prebuild` or a default `eas build`. This is Exact. Profiles and steps are in `eas.json` and `.eas/build/`.
- CLI pin: `npx eas-cli@27.1.0`. Exact pin: `pins.env` and the commit in `exact.mjs`. Framework: public `https://github.com/expo/exact.git`, cloned to `../vendor/exact`, never inside this repo.
- `bash scripts/init.sh` links that checkout. `bun exact.mjs test web` must pass before a device build.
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

Publish the first install link from an EAS machine (`bash scripts/appdrop.sh`), never from a laptop. Login approval links expire within minutes. Later uploads use `--update` so the phone keeps the same link, and `--force` when the build number was used before. Pass any notes flag `npx appdrop@0.7.2 --help` lists. Then store the manage link as `APPDROP_UPDATE_LINK`. `appdrop login` does not transfer the manage key in `~/.appdrop/drops.json`.

## Screenshots before every update

Before `bash scripts/ota-cloud.sh` or `.eas/workflows/ota.yml`, screenshot-check the change at:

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
