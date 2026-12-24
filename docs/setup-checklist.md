# Setup checklist

The choices live in [app-plan.yml](../app-plan.yml), one line each. You can edit that file instead of answering, and change it later. The agent's first message is the copy-paste block in the README and in AGENTS.md: all the choices, each with a recommended default. The person answers in one message. Voice-to-text is fine. Anything they skip uses the recommended default. The agent plays back a one-screen plan, then asks a follow-up only for a sign-up or a token, with one direct link. No backend skips the Fly setup. Exact does not use Expo Go or EAS Update.

**You** means the person on the phone. You tap links and approve sign-ins. You do not install developer tools and you do not run commands.

**The agent** means the cloud coding agent (Cursor or Grok Build cloud agents, or Claude Code). It runs every command on its own cloud computer.

A **secret** is a password-like value. It never goes in the chat if a secret box exists, and it never goes in git. An **environment variable** is a named slot a service reads at run time.

## 1. What kind of app?

**Opening choice.** Expo or Exact. Recommended: Expo.

**Expo** is the usual choice for a new app. It is the React Native path, with Expo Router. Internal install, small over-the-air fixes, TestFlight, and the Expo docs all line up. The starter is `starters/expo-app`. The agent runs `bash scripts/init.sh --framework expo`.

**Exact** is the other starter, at the repository root. Pick it when you want Exact's screens, or iPhone, web and Mac from one codebase. The agent runs `bash scripts/init.sh --framework exact`. It builds the iPhone app with **Exact Build** ([exact.appdrop.app](https://exact.appdrop.app)): seconds, no Mac, and no Expo Build. You approve one Expo sign-in for it (item 5b below). The app installs through AppDrop. It also makes a web app and a Mac app from the same code. A signed internal build or TestFlight for Exact uses Expo Build and has **not run from this template yet**.

**Save it as.** Nothing. The choice is the framework, not a secret.

**Check.** The agent tells you which folder it is working in, and the tests for that starter pass.

## 2. Do you need a backend?

**Opening choice.** Yes or no. Recommended: no.

A server is for shared data, or for a key the phone must not hold. A form that only posts a note can use Slack instead, and that webhook can be read by anyone who has the app. The default is **no server**.

**If no:** the agent skips question 3. Fly stays off.

**Save it as.** Nothing yet.

**Check.** The agent says "no backend" or moves to question 3.

## 3. Backend: Fly and Snapback (only if you said yes)

**What it is.** Snapback is the server. Fly is the host that keeps it running.

**Why.** Shared data stays off the phone.

**You open:**

- Sign up: [fly.io/app/sign-up](https://fly.io/app/sign-up)
- Pricing, before you agree to a machine: [fly.io/pricing](https://fly.io/pricing)
- A deploy token: [fly.io/user/personal_access_tokens](https://fly.io/user/personal_access_tokens)

The token line begins with FlyV1. Copy the whole line into the agent's secret box, not into git.

**Save it as.**

| Name | Where |
|---|---|
| `FLY_API_TOKEN` | Cloud agent secret. Also a GitHub Actions secret once the private repo exists (`https://github.com/YOUR-NAME/YOUR-REPO/settings/secrets/actions`) |
| Database URLs and other server keys | Fly secrets, set by the agent (`fly secrets set`). Not in the app |
| `EXPO_PUBLIC_BACKEND_URL` | EAS environment variable, plain text, after the server has a public address. Not a secret |

The agent also connects this to Expo (the app reads the public URL) and to GitHub (the optional **Fly backend** workflow deploys when you start it by hand). Details: [backend/README.md](../backend/README.md).

**Check.** `https://YOUR-APP-NAME.fly.dev/auth/config` answers. The agent does not read the token back to you.

## 4. GitHub

**Opening choice.** Yes or no. Recommended: yes.

**If no:** sign up at [github.com/signup](https://github.com/signup), then turn on two-factor at [github.com/settings/security](https://github.com/settings/security).

**If yes:** connect GitHub to the coding agent, then make a **private** copy of this template.

- Cursor / Grok Build: [cursor.com/dashboard](https://cursor.com/dashboard) to connect GitHub, then [cursor.com/agents](https://cursor.com/agents) to open the private repo.
- Claude Code: [claude.ai/code](https://claude.ai/code), and connect GitHub in that product's settings.
- New private repo: [Use this template](https://github.com/aidanpotts97/mobile-stack-template/generate). Choose Private.

A fine-grained token is only if the agent says it still cannot see the repo: [github.com/settings/personal-access-tokens/new](https://github.com/settings/personal-access-tokens/new). Store it as a cloud agent secret. Do not commit it.

**Save it as.** Nothing, unless that extra token was required.

**Check.** The agent can open the private repository.

## 5. Expo

**Opening choice.** Yes or no. Recommended: yes.

**If no:** sign up at [expo.dev/signup](https://expo.dev/signup).

**If yes, or after you sign up:**

1. Connect GitHub to Expo: [expo.dev/settings/connections](https://expo.dev/settings/connections).
2. Create an access token: [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens). You see it once.
3. The agent creates the project (`eas init`) and links the private repo. Project home: `https://expo.dev/accounts/YOUR-ACCOUNT/projects/YOUR-SLUG`. Docs: [Build from GitHub](https://docs.expo.dev/build/building-from-github).
4. Environment variables (names only, values in Expo): [manage environment variables](https://docs.expo.dev/eas/environment-variables/manage/). Dashboard: Project settings → Environment variables.

**Save it as.** `EXPO_TOKEN` in the cloud agent secret store. The project id can live in the private app config. It is not a password. Do not copy it into this public template.

**Check.** The agent tells you the Expo account name from `eas whoami` and does not read the token back.

## 6. Expo Simulators

**Opening choice.** Yes or no. Recommended: yes.

**Recommendation: yes.** The agent uses Expo Simulators to open the app, take screenshots, and show you a narrow phone, a normal phone, landscape, and a wide layout when the device list has one. This spends Expo minutes and needs a paid Expo plan. Pricing: [expo.dev/pricing](https://expo.dev/pricing). The agent checks `simulator:availability` before it starts a session.

**If no:** the agent still will not ask you to run a simulator on your own computer. It will say it is skipping the pictures.

**Save it as.** Nothing. `.env.eas-simulator` is a session token and stays out of git.

**Check.** When you said yes, pictures arrive in the chat before an install or an update.

## 7. How should the app get onto the iPhone?

**Opening choice.** Pick one. Recommended: Internal build. One or two lines each:

- **Expo Go** (Expo apps only). A quick look in the Expo Go app. It cannot run Observe or a development client. Not available for Exact.
- **Internal build** (recommended). The agent sends a link, you tap it on the iPhone to register the phone, then you install from the build's link. No TestFlight. Needs the paid [Apple Developer Program](https://developer.apple.com/programs/enroll/).
- **AppDrop.** One share link, for Expo and Exact apps. No paid Apple account needed: a free Apple ID install lasts about 7 days; a paid account about a year. Also the fallback when a signed Exact build does not install. [appdrop.app](https://appdrop.app).
- **TestFlight.** Apple's tester app. Standard for an Expo app after you say yes. For Exact it is set up and has not run yet. You install from the TestFlight app, not from the build page.
- **Expo Launch** (Expo apps only). Gets an Expo app to TestFlight from a browser, with Sign in with Apple. It only works with a **public** GitHub repository, so it is only for an app you are happy to make public. [launch.expo.dev](https://launch.expo.dev).

Internal build steps (register, install the profile, Developer Mode, then the build link) are under [Register and install](#register-and-install) below. A phone you register later needs a **new build**.

**Save it as.** For internal builds and TestFlight, a team App Store Connect API key if Expo does not already hold one. Page: [appstoreconnect.apple.com/access/integrations/api](https://appstoreconnect.apple.com/access/integrations/api). Secrets: `EXPO_ASC_API_KEY_PATH` (the `.p8` file), `EXPO_ASC_KEY_ID`, `EXPO_ASC_ISSUER_ID`. For AppDrop, the agent stores `APPDROP_UPDATE_LINK` after the first cloud publish. Never commit these.

**Check.** The app opens on the iPhone by the route you picked.

## 8. Updates

**Opening choice.** Yes or no. Recommended: yes.

**Expo only: EAS Update.** Yes is the usual answer. After the project exists, the agent runs `eas update:configure`, which writes the real update URL. The starter already sets the runtime policy to `appVersion` and channels `development`, `preview`, and `production`. Docs: [Get started with Expo Update](https://docs.expo.dev/eas-update/getting-started/). A native change, or a newly registered phone, still needs a new build.

**Exact:** EAS Update does not apply. The agent offers Exact's own signed update instead (`scripts/ota-keygen.sh`, then `.eas/workflows/ota.yml`). You do not make that key.

**Save it as.** Exact only: `EXACT_UPDATE_PRIVATE_KEY` (EAS file secret) and `EXACT_UPDATE_PUBLIC_KEY` (EAS, sensitive), plus plain text `APP_OTA_DEVICE_BUILD` after the first device build.

**Check.** You close and reopen the app and see the new copy. The agent does not print the private key.

## 9. Observe

**Opening choice.** Yes or no. Recommended: yes. Expo Observe measures how the app starts and records errors.

**Recommendation: yes** once a real build exists. It works for Expo and for Exact. It does not run in Expo Go.

**Expo:** already wired in `starters/expo-app`. Dashboard: `https://expo.dev/accounts/YOUR-ACCOUNT/projects/YOUR-SLUG/observe`. Guide: [Set up Expo Observe](https://docs.expo.dev/eas/observe/get-started/).

**Exact:** built in. After `eas init`, the agent replaces `REPLACE_WITH_EAS_PROJECT_ID` in the private `app.json`. Recipe: [Measure an app with Expo Observe](https://exact.expo.dev/docs/recipes/observe).

**Save it as.** The Exact project id in the private app only. No separate Observe password.

**Check.** After a release build has been opened, `observe:metrics-summary` shows a row, or the Observe tab in the dashboard shows data.

## 10. Expo Services on your iPhone

**Opening choice.** Install it? Recommended: yes. This is the phone app for watching builds, updates, and how the app is performing.

**Open this page.** [Expo Services on the App Store](https://apps.apple.com/us/app/expo-services/id6822373026)

Sign in with the Expo account from question 5. What it shows, from [Expo's announcement](https://expo.dev/changelog/expo-services-app): Workflows, Builds, Updates, and Submissions; install or cancel a build; start a cloud simulator from a build on iPhone; an Overview of Observe when Observe is on.

**Save it as.** Nothing.

**Check.** The app shows your Expo account. After the first build, that build is in the Builds list.

## 11. Web and Mac

**Opening choice.** Web, Mac, both, or neither. Recommended: neither, until you need it.

**Web** works for both kinds of app. The agent puts it on Expo Hosting, at an address that anyone with the link can open. **Mac** is for Exact apps only. The agent builds it on an Expo cloud Mac and sends you a zip. macOS asks you to confirm before it opens, because the app has no Apple Developer ID signature.

**Save it as.** `web:` and `mac:` in `app-plan.yml`.

**Check.** The web address opens on your phone. The Mac app opens on your Mac.

---

The rest of this file is the detail for those answers: Apple setup, the internal-install taps, AppDrop, and the agent's commands. The agent uses it when a question above needs those steps. It does not ask these as a second list up front.

## Register and install

This is the default when question 7 is an internal build. It does not use TestFlight. It needs the paid [Apple Developer Program](https://developer.apple.com/programs/enroll/). A free Apple ID is not enough for this route.

The agent sends a link. You tap it on the iPhone. The agent then starts the build. You install from the build's link.

### P1. Register the iPhone

**What it is.** Apple's list of phones allowed to install a test app directly.

**Why.** An internal build only installs on phones that were on that list when the build was made. A phone you register later needs a new build.

**What you do.**

1. Wait for the agent to send a link. Open it in **Safari on the iPhone**. Do not open it on a computer.
2. On that page, download the configuration profile.
3. Open Settings. If you see **Profile Downloaded**, tap it. Otherwise open **Settings → General → VPN & Device Management**, tap the profile, and tap **Install**. Enter the phone passcode if asked.
4. Turn on Developer Mode: **Settings → Privacy & Security → Developer Mode**. The phone restarts. After it comes back, confirm that you want Developer Mode. Apple's page: [Enabling Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).
5. Tell the agent the registration page finished.

The agent creates that link with `bash scripts/register-device.sh` (`eas device:create`). Docs: [Internal distribution](https://docs.expo.dev/build/internal-distribution/) and [the tutorial](https://docs.expo.dev/tutorial/eas/internal-distribution-builds/).

**Save it as.** Nothing. Expo stores the device. You do not copy a UDID into the chat unless the page fails and the agent asks.

**Check.** The agent says your iPhone is in `eas device:list`.

On a **new or just-renewed** Apple Developer membership, Apple can take [up to 24–72 hours](https://developer.apple.com/help/account/reference/device-registration-updates/) before a brand-new device can go into a build. If the first build fails right after you register, wait and let the agent build again.

### P2. Install from the build link

**What it is.** A cloud build signed for your phone. You install it from the build's page. No TestFlight app.

**Why.** This is the everyday way to get the app on the phone.

**What the agent runs**, after P1, and again after any later registration:

- Expo, the build you open and use: `bash scripts/internal-build.sh --framework expo --profile preview`
- Expo, while the agent is still changing native code: `--profile development` (this one includes the dev client and is not the everyday install)
- Exact: `bash scripts/internal-build.sh --framework exact` (profile `exact-ios-internal`)

A non-interactive build passes `--refresh-ad-hoc-provisioning-profile` so the new phone is included. That needs a **team** App Store Connect API key, not an individual key. See question 7. Docs: [refresh the device list](https://docs.expo.dev/build/internal-distribution/#automation-on-ci-optional).

**What you do.** When the agent sends the build page link, open it on the iPhone and tap **Install**.

**Check.** The app icon is on the home screen and it opens. You do not need a computer, and you do not need the agent to be serving a dev server for a **preview** build.

**Exact, if that install fails.** The signed internal build is set up and has not run yet. The agent tells you, then uses AppDrop (items 11 and 12). Do not keep retrying a failing Exact internal build without saying so.

### How the three install routes compare

| Route | What you need | How long | Best for |
|---|---|---|---|
| Internal distribution (default) | Paid Apple Developer account, the registration link, then the build link | A few taps, then a cloud build. A brand-new membership can add 24–72 hours the first time a device is registered | Getting the app on your iPhone without TestFlight |
| TestFlight | The same paid account, plus you say yes. Install the TestFlight app | Apple's processing after the upload, often 10–15 minutes once the upload is accepted. Exact's upload has not run from here yet | Testers and the App Store path. Standard for an Expo app |
| AppDrop | An Apple ID. A paid account makes the install last about a year; a free one about 7 days | The cloud build, then one link | Expo or Exact, without a paid Apple account. Exact, when the signed internal build does not install. A share link that stays the same |

---

## You do this

### 1. Apple ID

**What it is.** The account you already use for the App Store, or a new one.

**Why.** Every later Apple step uses it. AppDrop signs each install with it.

**Open this page.** [appleid.apple.com](https://appleid.apple.com)

Turn on two-factor sign-in: [Apple's two-factor page](https://support.apple.com/en-us/102660).

**Save it as.** Nowhere the agent can see. Do not paste the password into the chat.

**Check.** You can sign in at appleid.apple.com and two-factor is on.

### 2. Apple Developer Program

**What it is.** Apple's paid membership for shipping apps.

**Why.** TestFlight and the App Store need it. With a free Apple ID, an AppDrop install stops opening after about 7 days. With this membership, it lasts about a year. Widgets and app extensions also need the paid account.

**Open this page.** [developer.apple.com/programs/enroll](https://developer.apple.com/programs/enroll/)

Cost: Apple's yearly fee. Only you can pay.

**Save it as.** Nothing yet. The team id comes later, and only into the private app, never into this public template.

**Check.** [developer.apple.com/account](https://developer.apple.com/account) shows an active membership.

You can start with AppDrop before this is finished. You cannot finish TestFlight without it.

### 3. GitHub account

**What it is.** The website that stores the app's code.

**Why.** The agent saves code there. Expo and Fly read it from there.

**Open this page.** [github.com/signup](https://github.com/signup)

Then turn on two-factor: [github.com/settings/security](https://github.com/settings/security).

**Save it as.** Nothing. Do not paste the GitHub password into the chat.

**Check.** You can open github.com while signed in.

### 4. A new private repository from this template

**What it is.** A fresh copy of this stack, with your app's name, that other people cannot see.

**Why.** This template repository is public on purpose. Your app's real ids must live in a private repository.

**Open this page.** [Use this template](https://github.com/aidanpotts97/mobile-stack-template/generate)

Choose **Private**. Pick a short name (example: `my-app`). If the agent creates the repository instead, you only approve GitHub access in the next section.

**Save it as.** Nothing.

**Check.** The new repository is listed on [github.com](https://github.com) and its visibility says Private.

### 5. Expo account

**What it is.** The account for Expo's cloud: builds, simulators, updates, and the phone app that watches them.

**Why.** The agent cannot build the iPhone app without it. A free Expo plan exists. Simulators and some agent tools may need a paid plan. Look at [expo.dev/pricing](https://expo.dev/pricing) before you agree to a paid plan.

**Open this page.** [expo.dev/signup](https://expo.dev/signup)

**Save it as.** Nothing yet.

**Check.** [expo.dev](https://expo.dev) shows your account name when you are signed in.

### 5b. Exact Build sign-in, Exact apps only

**What it is.** A one-time approval that lets the cloud computer build your Exact app with Exact Build, using your Expo account.

**Why.** Exact Build makes the iPhone app file in seconds with no Mac. Its build limits count against your Expo account (15 minutes an hour, 60 a day, 4 hours a week).

**Open this page.** The link the agent sends. Sign in to Expo on that page, approve, and tell the agent the number it shows.

**Save it as.** The agent keeps the token as the agent secret `EXACT_TOKEN`, or in `~/.exact-build-token` on the cloud computer. It lasts 30 days. Never in git.

**Check.** The agent runs `bash scripts/exact-build.sh whoami` and names your Expo account.

### 6. Connect GitHub to Expo

**What it is.** Permission for Expo to read the private repository.

**Why.** Expo can then build from GitHub instead of from a laptop.

**Open this page.** [expo.dev/settings/connections](https://expo.dev/settings/connections)

Tap GitHub → Connect → Install and Authorize → Link installation.

**Save it as.** Nothing. Expo stores the connection.

**Check.** That same page shows GitHub as connected.

### 7. Expo access token

**What it is.** A key that lets the agent use your Expo account without asking you to sign in every time.

**Why.** Cloud builds and updates run with nobody watching the screen.

**Open this page.** [expo.dev/settings/access-tokens](https://expo.dev/settings/access-tokens)

Create a token. You can limit it to this Expo account. Copy it once. Expo will not show it again.

**Save it as.** `EXPO_TOKEN`

- In the cloud agent's secret store (step 8), not in the chat if that store has a secret box.
- Also as a GitHub Actions secret **only if** a GitHub workflow (not Expo) will run the Expo command line. The page for that is `https://github.com/YOUR-NAME/YOUR-REPO/settings/secrets/actions` (replace YOUR-NAME and YOUR-REPO).

Do not put it in a file in the repository.

**Check.** The agent runs a sign-in check and tells you the Expo account name. It does not read the token back to you.

### 8. The coding agent, GitHub, and where secrets go

**What it is.** The phone app where you type what you want built. The work happens on that product's cloud computer.

**Why.** Your phone does not compile the app.

**Open one of these:**

- Cursor / Grok Build cloud agents: [cursor.com/agents](https://cursor.com/agents). Connect GitHub from [cursor.com/dashboard](https://cursor.com/dashboard). Point the agent at the **private** repository from step 4, not at this public template, once the copy exists.
- Claude Code: [claude.ai/code](https://claude.ai/code). Connect GitHub in that product's settings, then open the private repository.

**Save it as.** Put `EXPO_TOKEN` in that product's secrets for the environment, under the name `EXPO_TOKEN`. If the product has no secret box, tell the agent to store it with Expo's environment variables (step 12 in the agent list) and do not leave it in the chat transcript.

A GitHub fine-grained token is only needed when the agent says it cannot see the repository. Create one at [github.com/settings/personal-access-tokens/new](https://github.com/settings/personal-access-tokens/new) and store it as a cloud agent secret. Do not commit it. Skip it when Cursor or Claude already has GitHub access.

**Check.** The agent can open the private repository and can name your Expo account.

### 9. Expo Services on your iPhone

**What it is.** The iPhone app named **Expo Services**, made by 650 Industries (Expo). It is not a different product with a similar name.

**Why.** You watch builds, updates, submissions, and workflows, install a finished internal build, and open a cloud simulator, without a computer.

**Open this page.** [Expo Services on the App Store](https://apps.apple.com/us/app/expo-services/id6822373026)

Sign in with the Expo account from step 5. What it can do, from [Expo's announcement](https://expo.dev/changelog/expo-services-app): lists for Workflows, Builds, Updates, and Submissions; open a run to see jobs and logs; install or cancel a build; start an Expo Simulator session from a build (on the iPhone app); an Overview of Expo Observe (startup time, active users) when Observe is on. Turn on notifications in the app's Settings if you want a ping when a run finishes.

**Save it as.** Nothing.

**Check.** The app shows your Expo account. After the first build exists, that build is in the Builds list.

### 10. The app's name and bundle id

**What it is.** The name under the icon, and the reverse-DNS id Apple uses (example: `com.example.myapp`).

**Why.** The template ships as "Example App" / `com.example.app`. Those must change before the first phone build.

**Open this page.** No website. Reply to the agent with the name and the id you want.

**Save it as.** Not a secret. The agent writes them into the private repository with `scripts/rename.sh`.

**Check.** The agent shows you the new name and id from `app.json` and the web test still passes.

### 11. AppDrop sign-in, only if internal install is not the route

Use this when the app is Exact and the signed internal build did not install, or when you asked for an AppDrop link. Skip it when P2 already installed the app.

**What it is.** A one-time approval that lets the cloud computer publish installs to your AppDrop account. It lasts about a year and can only add and manage apps.

**Why.** AppDrop re-signs an unsigned build for each phone. It does not need the device-registration profile from P1.

**Open this page.** The link the agent sends. It expires within a few minutes. If it expires, ask for a new one. The product home is [appdrop.app](https://appdrop.app).

**Save it as.** The agent stores the later manage link as the EAS secret `APPDROP_UPDATE_LINK`. You do not copy that link into git. The install link (no manage key) can live in the chat so you can tap it. Anyone with the install link can install the app.

**Check.** The agent says the cloud computer is logged in. You have not typed your Apple password into the chat.

### 12. AppDrop install, only if you are on that route

**What it is.** One-time setup so the phone can install from an AppDrop link, then later builds update that same link.

**Open this page.** The install link the agent sends (it starts with `https://appdrop.app/d/`).

On that page: set up AppDrop (it installs a VPN so the phone can install over the air), sign in with your Apple ID **on that page**, and turn on Developer Mode if the phone asks. Your Apple password stays in the browser. AppDrop does not store it.

iOS runs one VPN at a time. The AppDrop VPN cannot run beside another VPN such as Tailscale. If you use Tailscale, tell the agent. The agent sets up AppDrop's relay on the cloud computer (`npx appdrop relay`). You do not run that yourself.

**Save it as.** Nothing.

**Check.** The app opens on your phone. A free Apple ID install stops opening after about 7 days. A paid Developer account lasts about a year.

### 13. App Store Connect API key

**What it is.** A key Apple gives your team so Expo can register phones and upload builds without your Apple password each time.

**Why.** The internal build (P2) needs a **team** key to refresh the device list. TestFlight uses the same kind of key. An individual key cannot update provisioning profiles.

**Open this page.** [appstoreconnect.apple.com/access/integrations/api](https://appstoreconnect.apple.com/access/integrations/api)

Only an Account Holder or Admin can make a team key. Download the `.p8` file once. Apple will not show it again.

The agent can also run `eas credentials` and have you sign in on Apple's page once. Expo then keeps the key. Prefer that when it works. Do not paste the Apple password into the chat.

**Save it as.** If you download the file yourself, the agent stores it as EAS secrets, not in git:

- `EXPO_ASC_API_KEY_PATH` — the `.p8` file, EAS file secret
- `EXPO_ASC_KEY_ID` — the key id on that page
- `EXPO_ASC_ISSUER_ID` — the issuer id on that page

Those names are the ones Expo's CI docs use: [provide an App Store Connect API token](https://docs.expo.dev/build/building-on-ci/#optional-provide-an-asc-api-token-for-your-apple-team). If Expo already stored the key during `eas credentials`, you do not also commit the file.

**Check.** The agent says a team key is stored and does not show the `.p8` text.

### 14. TestFlight, only when you say yes

**What it is.** Apple's tester app. You install the build from the TestFlight app, not from the build page.

**Why.** This is the path toward the App Store. For an **Expo** app it is the standard submit path (`eas build --profile production` then `eas submit`). For an **Exact** app the upload has **not run from here yet**.

**Open these pages when the agent asks:**

- Install TestFlight from the App Store if it is not already there.
- If the agent cannot create the app record: [appstoreconnect.apple.com/apps](https://appstoreconnect.apple.com/apps). Create the app with the bundle id from step 10. The Apple ID **number** on App Information is `ascAppId`. That number is not a password. Send it to the agent.

**Save it as.** The agent writes `ascAppId` and the team id into the private app's `eas.json` only. Never into this public template.

**Check.** For an Expo app, the build shows in TestFlight after Apple finishes processing (often 10 to 15 minutes after a successful upload). For Exact, do not treat a finished EAS build as success until App Store Connect has accepted it.

---

## Optional: Slack

Skip this if you do not want a form that posts into a Slack channel.

### S1. Incoming Webhook

**What it is.** A URL Slack gives you. The app sends a message to a channel by posting to that URL.

**Why.** It is the simple path when there is no server. A suggestion box, a "tell us" form.

**Open this page.** [api.slack.com/messaging/webhooks](https://api.slack.com/messaging/webhooks)

**Save it as.** `EXPO_PUBLIC_SLACK_WEBHOOK_URL` on the Expo project's production environment (visibility: sensitive). The agent can paste it into Expo's environment variables with the command line. The dashboard page is your project → Environment variables. The guide is [Create and manage environment variables](https://docs.expo.dev/eas/environment-variables/manage/).

**Warning.** This value is built into the app. Anyone who has the app can extract it and post to that channel. Do not use it for anything private. See [examples/slack-webhook/README.md](../examples/slack-webhook/README.md).

**Check.** You send one note from the app and it appears in the Slack channel. With no URL, the Feedback tab says "Submissions aren't set up yet".

---

## Optional: Fly and Snapback

Skip this if the app does not need a server. The default is no server.

### F1. Fly account

**What it is.** The host for the optional server.

**Why.** Shared data and real secrets stay on a server, not in the app.

**Open this page.** [fly.io/app/sign-up](https://fly.io/app/sign-up)

A card may be required. Pricing: [fly.io/pricing](https://fly.io/pricing). The agent must tell you before it creates a machine.

**Save it as.** Nothing yet.

**Check.** [fly.io/dashboard](https://fly.io/dashboard) opens on your account.

### F2. Fly deploy token

**What it is.** A key that lets the cloud computer deploy the server.

**Why.** Deploys run with nobody watching.

**Open this page.** [fly.io/user/personal_access_tokens](https://fly.io/user/personal_access_tokens)

Or, when the agent asks, sign in on the Fly page it opens and let the agent create a deploy token. The token line begins with FlyV1. Copy the whole line.

**Save it as.** `FLY_API_TOKEN`

- Cloud agent secret, and
- GitHub Actions secret if the Fly workflow will deploy: `https://github.com/YOUR-NAME/YOUR-REPO/settings/secrets/actions`

Not in the app. Not in git. Server secrets (database URLs, other API keys) are Fly secrets, set by the agent with Fly's secret command. See [backend/README.md](../backend/README.md).

**Check.** The agent deploys and `https://YOUR-APP-NAME.fly.dev/auth/config` answers. The agent does not read the token back to you.

---

## The agent does this

You will tap a few approvals. You will not run the commands.

### A1. Read this checklist first

**What it is.** The agent sends the opening block, reads the reply, fills defaults, and plays back the plan.

**Why.** You answer once. Later messages are only the sign-ups and tokens that plan needs.

**Open this page.** This file, for the link behind each follow-up.

**Save it as.** Nothing.

**Check.** You see one summary of all the choices before any setup starts.

### A2. Tools on the cloud computer

**What it is.** Bun, and a checkout of the Exact framework, on the agent's machine.

**Why.** The app is an Exact app. Exact is the framework that draws it. The command line tools are EAS CLI (Expo's cloud) and, only if you opted into Fly, flyctl.

**Open this page.** None for you. The agent runs `bash scripts/init.sh`.

**Save it as.** Nothing.

**Check.** The agent says `bun exact.mjs test web` passed.

### A3. Rename the starter

**What it is.** Replacing "Example App" and `com.example.app` with your name and bundle id.

**Why.** Apple and Expo need the real id before the first phone build.

**Open this page.** None. You already sent the name in item 10.

**Save it as.** In the private repository only.

**Check.** `app.json` shows your name and id, and the web test still passes.

### A4. Create the Expo project

**What it is.** A project on expo.dev tied to the private repository.

**Why.** Builds and updates need a project.

**Open this page.** After it exists, the project home is `https://expo.dev/accounts/YOUR-EXPO-ACCOUNT/projects/YOUR-SLUG`. Connect GitHub on that project's settings if the agent asks you to tap Link. Docs: [Trigger builds from GitHub](https://docs.expo.dev/build/building-from-github).

**Save it as.** The project id can live in the private app's config. It is not a password. Do not copy it into the public template.

**Check.** The project page opens and names the GitHub repository.

### A5. Small updates

**What it is.** A code fix that reaches an install you already have, without a new App Store review.

**Why.** Native changes still need a new build. JavaScript and design changes can go out as an update. A new phone registered for internal distribution still needs a **new build**, not only an update.

**Expo.** After `eas init`, the agent runs `eas update:configure` from `starters/expo-app`. That writes the real update URL. The starter already sets `runtimeVersion` to the `appVersion` policy and channels `development`, `preview`, and `production`. Publish with `npx eas-cli@latest update --channel preview --message "<what changed>" --environment preview`. Docs: [Get started with Expo Update](https://docs.expo.dev/eas-update/getting-started/).

**Exact.** The agent generates the key. You do not. `bash scripts/ota-keygen.sh`, then:

- `EXACT_UPDATE_PRIVATE_KEY` — EAS production, visibility **secret**, type **file**
- `EXACT_UPDATE_PUBLIC_KEY` — EAS production, visibility **sensitive**

After the first Exact device or internal build, save its id as plain text `APP_OTA_DEVICE_BUILD`. Replace `REPLACE_WITH_EAS_PROJECT_ID` in the private app's `app.json` `moduleConfig.observe.projectId` with the real project id. Do not put that id in this public template.

**Check.** Expo: the preview install shows the new copy after you close and reopen it up to two times. Exact: the agent lists the two key names and does not print the private key.

### A6. First phone install is internal distribution

**What it is.** Register the phone (P1), then the internal build (P2).

**Why.** This is the default. AppDrop is the fallback for Exact when the signed internal build does not install.

**Open this page.** The registration link, then the build link. Both come from the agent.

**Save it as.** Nothing for the registration. If the agent falls back to AppDrop, then `APPDROP_UPDATE_LINK` as an EAS secret.

**Check.** The app opens from the build page Install button. A phone added later is missing until the agent builds again.

### A7. Cloud simulator before every handoff

**What it is.** The agent runs the app on Expo Simulators and sends you pictures.

**Why.** You should see the change on a phone-shaped screen before it is installed or updated. This spends Expo minutes. Simulators need a paid EAS plan. The agent checks `npx eas-cli@latest simulator:availability` first and sends you [expo.dev/pricing](https://expo.dev/pricing) if the plan does not include them.

**Open this page.** None, unless the agent sends a preview link. That link is private to your Expo account unless you asked for a public one.

**Save it as.** Nothing. `.env.eas-simulator` is a session token. It stays gitignored.

**Check.** You get screenshots of a narrow phone, a normal phone, landscape, and a wide layout when the device catalog has one. The agent says if a width was not in the catalog.

### A8. Ask before merging and before TestFlight

**What it is.** The agent does not merge to the main branch, and does not upload to TestFlight, until you say yes.

**Why.** Merging can ship. TestFlight is item 14. It is the standard path for Expo. For Exact it has not run from here yet.

**Open this page.** None until you want TestFlight.

**Save it as.** Nothing.

**Check.** Nothing lands on the main branch and nothing appears in TestFlight unless you asked for it.

### A9. Expo Observe

**What it is.** Expo's measurement of how long the app takes to open, plus errors. It works for Expo apps and for Exact. It does not run inside Expo Go. It needs a development, internal, or production build.

**Why.** You can see startup time in the Expo dashboard and in Expo Services.

**Expo app.** Already wired in `starters/expo-app`: `expo-observe` ~58, `ObserveRoot`, `Observe.configure({ integrations: { 'expo-router': true } })`, and `markInteractive()` on both tabs. The production profile sets `uploadSourceMaps: true` so error stacks can be read. Docs: [Set up Expo Observe](https://docs.expo.dev/eas/observe/get-started/). Dashboard: `https://expo.dev/accounts/YOUR-ACCOUNT/projects/YOUR-SLUG/observe`.

**Exact app.** Observe is built in. It is not an npm package. `app.json` has `"launch": ["observe"]`. After `eas init`, replace `REPLACE_WITH_EAS_PROJECT_ID` with the real project id. A debug build sends nothing unless `dispatchInDebug` is true. Recipe: [Measure an app with Expo Observe](https://exact.expo.dev/docs/recipes/observe).

**Not confirmed.** Native iOS symbol upload wants `uploadDebugSymbols: true` and EAS CLI 28.1 or newer ([get started, step 8](https://docs.expo.dev/eas/observe/get-started/)). This template does not set that flag, because the Exact build pin is EAS CLI 27.1.0. The agent turns it on when `eas-cli@latest` is new enough. Exact Observe has no Windows part and no web or Linux rows in `observe:metrics-summary`.

**Check.** After a release build has been opened and backgrounded, `npx eas-cli@latest observe:metrics-summary --days 1` shows a row. The person can also open the Observe tab, or the Overview in Expo Services.
