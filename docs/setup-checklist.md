# Setup checklist

Do this list from top to bottom when a new app starts. Each item says what it is, why it exists, the page to open, the name to save it under, and how to tell it worked.

**You** means the person on the phone. You tap links and approve sign-ins. You do not install developer tools and you do not run commands.

**The agent** means the cloud coding agent (Cursor or Grok Build cloud agents, or Claude Code). It runs every command on its own cloud computer.

A **secret** is a password-like value. It never goes in the chat if a secret box exists, and it never goes in the git repository. An **environment variable** is a named slot a service reads at run time.

The agent asks for **one item at a time** and waits. Optional items are marked. Items the agent creates itself are marked so you do not have to.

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

**What it is.** Expo's app for watching builds, updates, submissions, and workflows, and for opening a cloud simulator.

**Why.** You can see progress without a computer.

**Open this page.** [Expo Services on the App Store](https://apps.apple.com/us/app/expo-services/id6822373026)

Sign in with the Expo account from step 5. You can turn on notifications in the app's settings.

**Save it as.** Nothing.

**Check.** The app shows your Expo account. After the first build exists, that build is listed.

### 10. The app's name and bundle id

**What it is.** The name under the icon, and the reverse-DNS id Apple uses (example: `com.example.myapp`).

**Why.** The template ships as "Example App" / `com.example.app`. Those must change before the first phone build.

**Open this page.** No website. Reply to the agent with the name and the id you want.

**Save it as.** Not a secret. The agent writes them into the private repository with `scripts/rename.sh`.

**Check.** The agent shows you the new name and id from `app.json` and the web test still passes.

### 11. AppDrop sign-in, when the agent sends a link

**What it is.** A one-time approval that lets the cloud computer publish installs to your AppDrop account. It lasts about a year and can only add and manage apps.

**Why.** That is how the phone installs the app without TestFlight.

**Open this page.** The link the agent sends. It expires within a few minutes. If it expires, ask for a new one. The product home is [appdrop.app](https://appdrop.app).

**Save it as.** The agent stores the later manage link as the EAS secret `APPDROP_UPDATE_LINK`. You do not copy that link into git. The install link (no manage key) can live in the chat so you can tap it. Anyone with the install link can install the app.

**Check.** The agent says the cloud computer is logged in. You have not typed your Apple password into the chat.

### 12. First install on the iPhone

**What it is.** One-time setup so the phone can install the app from a link.

**Why.** After this, later builds update from the same link.

**Open this page.** The install link the agent sends (it starts with `https://appdrop.app/d/`).

On that page: set up AppDrop (it installs a VPN so the phone can install over the air), sign in with your Apple ID **on that page**, and turn on Developer Mode if the phone asks. Your Apple password stays in the browser. AppDrop does not store it.

iOS runs one VPN at a time. The AppDrop VPN cannot run beside another VPN such as Tailscale. If you use Tailscale, tell the agent. The agent sets up AppDrop's relay on the cloud computer (`npx appdrop relay`). You do not run that yourself.

**Save it as.** Nothing.

**Check.** The app opens on your phone. A free Apple ID install stops opening after about 7 days. A paid Developer account lasts about a year. Expiry dates show in your AppDrop library.

### 13. TestFlight only, and only when you say yes

**What it is.** Apple's tester install. It is **not proven** for this Exact setup yet. Skip it until you want it and you accept that it may fail.

**Why.** It is the path to the App Store. AppDrop is the path that is already used for day-to-day installs.

**Open these pages when the agent asks:**

- Sign in on the Apple page the agent opens. Do not give the agent your Apple password. Expo then keeps an App Store Connect API key. The key page, if you must open it yourself, is [appstoreconnect.apple.com/access/integrations/api](https://appstoreconnect.apple.com/access/integrations/api). Only an Account Holder or Admin can make a team key.
- If the agent cannot create the app record: [appstoreconnect.apple.com/apps](https://appstoreconnect.apple.com/apps). Create the app with the bundle id from step 10. The Apple ID **number** on App Information is `ascAppId`. That number is not a password. Send it to the agent.

**Save it as.** Expo stores the API key. The agent writes `ascAppId` and the team id into the private app's `eas.json` only. Never into this public template.

**Check.** You can see the app in App Store Connect. Do not expect TestFlight to be green until a real upload has succeeded once.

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

**What it is.** The agent follows this file one item at a time.

**Why.** So nothing is guessed and you are not asked to do ten things at once.

**Open this page.** This file.

**Save it as.** Nothing.

**Check.** The agent tells you which single item is next, with its link.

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

### A5. Update signing key — the agent generates this

**What it is.** A key that proves an over-the-air update really came from this app. Over-the-air means a small code fix that reaches the phone without a new install.

**Why.** The phone rejects unsigned updates. You do not create this key. The agent runs `bash scripts/ota-keygen.sh` on the cloud computer.

**Open this page.** You do not open a page. The agent uploads it on the project environment variables page. Docs: [environment variables](https://docs.expo.dev/eas/environment-variables/manage/). Dashboard path: Project settings → Environment variables.

**Save it as.**

- `EXACT_UPDATE_PRIVATE_KEY` — EAS production, visibility **secret**, type **file**
- `EXACT_UPDATE_PUBLIC_KEY` — EAS production, visibility **sensitive**

**Check.** The agent lists those two names with `eas env:list` and does not print the private key. The public key is in the next device build.

### A6. First phone build and the AppDrop link — from the cloud, not a laptop

**What it is.** An iPhone app file, then a link that installs it.

**Why.** AppDrop only lets the computer that created a link replace that link. The first publish has to happen on the EAS machine that will publish later updates.

**Open this page.** You approve item 11 and item 12 when the agent sends them. The agent runs the device profile `exact-ios-device`, then `bash scripts/appdrop.sh`.

**Save it as.**

- `APPDROP_UPDATE_LINK` — EAS production secret (the manage link)
- `APP_OTA_DEVICE_BUILD` — EAS production, plain text (the build id, not a secret)
- `APP_OTA_SIM_BUILD` — same, only if a simulator should get its own updates

**Check.** You install from the link. The agent can publish a second build to the **same** link with `--update`.

### A7. Screenshots at four sizes, before every small update

**What it is.** Pictures of the app at a folded phone width, a normal iPhone, sideways, and a wide unfolded screen.

**Why.** A layout that looks fine on one phone can break on a fold or a wide screen.

**Open this page.** None. The agent sends the pictures in chat.

**Save it as.** Nothing.

**Check.** You can see four pictures, and the agent waits if you ask for a change.

### A8. Ask before merging and before TestFlight

**What it is.** The agent does not merge the code to the main branch, and does not upload to TestFlight, until you say yes.

**Why.** Merging can ship. TestFlight is unproven here.

**Open this page.** None until you want TestFlight (item 13).

**Save it as.** Nothing.

**Check.** Nothing lands on the main branch and nothing appears in TestFlight unless you asked for it.
