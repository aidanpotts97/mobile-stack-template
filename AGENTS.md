# Expo fast path

This is the default job: an Expo app on an iPhone, through Expo Go, an Expo cloud simulator in the Expo Services app, and an AppDrop install. Read this section and stop. Do not read the Exact block below. Do not open `docs/phone-only-stack-guide.md` or `docs/setup-checklist.md`. Do not ask the 10 setup questions. `app-plan.yml` already selects this path.

## Budget

EAS Update, the simulator workflow, and the AppDrop workflow are pre-approved. Start them. Do not ask about cost, minutes, or a budget, and do not wait for someone to say the budget is unlimited.

Still ask before TestFlight, a store submit, making the repo public, a Fly server, or merging to the default branch.

## Name

One kebab-case slug for the GitHub repo and the Expo slug: `<app>-<agent-name>`. Lowercase letters, digits, and hyphens only. No spaces. A repo name cannot contain spaces.

Examples: `grocery-list-cursor`, `notes-claude`. Use your own agent name so parallel agents do not share a project. If you create the repo, use that slug. If it already has another name, rename it when you can (`gh repo rename <slug>`).

## Order

Send the Expo Go link the moment it exists, in its own message, before feature work and before the builds finish.

1. `bash scripts/bootstrap.sh <slug>` from the repo root. It installs dependencies, renames the app, links the Expo project, publishes the first update on the `preview` channel, starts the simulator and AppDrop workflows together, and prints the links. Running it again keeps the same project and the same workflows, and publishes again only when the Expo app files changed.
2. If it stops because `EXPO_TOKEN` is missing, ask once, with only this link: https://expo.dev/settings/access-tokens . They put it in the secret box as `EXPO_TOKEN`. Do not ask them to run a command. Do not print the token.
3. Send the block between `send this Expo Go link now` and `end` as a normal chat message. The link is plain text, not inside a code block.
4. Build the features they asked for. Do not add a native module after this bootstrap unless you pass `--rerun-workflows` (an update cannot add native code).
5. Self-test with `bash scripts/check-expo.sh`, or `--export` once if you changed code. That is typecheck, lint, and one iOS export. Do not start Metro, a web server, Playwright, or a browser loop. The simulator workflow runs Maestro.
6. `bash scripts/bootstrap.sh <slug>` again. It republishes to the same `preview` channel.
7. Send one final message: the `handoff` block the script prints, as normal text, not in a code block.

`bash scripts/bootstrap.sh <slug> --links` prints the same handoff again and fills in the AppDrop install link once the workflow has it.

## Expo Go

The link looks like `exp://u.expo.dev/<project-id>?runtime-version=1.0.0&channel-name=preview`. It has no update-group id. Closing Expo Go and tapping it again loads the latest publish on `preview`. Do not send a link that contains `/group/` or an update id. That link stays on the old publish, which is why a reload can show the old app while the simulator shows the new one.

Also send the expo.dev channel page from the script. If that page offers two buttons, they tap **Expo Go**, not **Development build**. They must be signed in to Expo Go with the same Expo account.

`runtimeVersion` is `{ "policy": "appVersion" }` (the `version` in `app.json`, `1.0.0`). Simulator and AppDrop use the `preview` channel, and `updates.requestHeaders` asks for that same channel. Do not change `version` or `runtimeVersion` for a JavaScript change. Do not publish with `--auto` or a one-off branch. Always channel `preview`. The installed simulator or AppDrop app may need one extra cold open after a republish. Expo Go uses the channel link above.

## Final message

The script prints this shape. Send it once, with all three, when the workflows have been started. The earlier Expo Go message is separate and short.

```text
Expo Go: <channel link, no /group/>
Be signed in to Expo Go. If a page offers two buttons, tap Expo Go, not Development build. This link is the preview channel, so close Expo Go and tap it again after each change.
Page: <expo.dev channel page>

Simulator: running. Open it in the Expo Services app.
<simulator workflow url>

AppDrop: <install link, or the workflow url while it is still building>
```

## Secrets

Never print `EXPO_TOKEN` or any other token. Run `bash scripts/scan-secrets.sh` before every push. Do not commit `.mobile-stack/` or `.env`.

## Anything else

Exact, internal distribution, TestFlight, Fly, and the old 10 choices are below and in the docs. Only go there if they asked.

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

## Other routes

The fast path above is the default. Use this section only when they want Exact, TestFlight, internal distribution, Expo Launch, or a server, or when they say they changed `app-plan.yml`.

- `bash scripts/plan.sh` checks the file. Build only what it turns on.
- Do not ask them to run commands or paste a password. Tokens go in a secret store, not in git.
- The Expo fast path is pre-approved. For Fly, TestFlight, or a new paid Apple step, say so in one sentence and wait.
- Exact: the generated block above, then `docs/phone-only-stack-guide.md`. Do not follow that block for an Expo app.
- Internal install: `scripts/register-device.sh`, then `scripts/internal-build.sh`.
- Do not merge, do not make the repo public, and do not run `testflight.yml` until they say yes.
- `bash scripts/scan-secrets.sh` before every push. Never print `EXPO_TOKEN`, `EXACT_TOKEN`, or `FLY_API_TOKEN`.
