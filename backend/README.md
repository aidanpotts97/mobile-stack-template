# Optional backend: Fly + Snapback

The default app has **no backend**. Small notes can go to Slack instead (`suggest.ts`). Turn this folder on only when the app must store shared data, keep a secret the phone should not see, or talk to a database.

Snapback (package `snapback4` at version **0.4.33**) is the server. [Fly](https://fly.io) is the host. The phone never builds or deploys it. The cloud agent does.

This folder is a template. It has not been deployed from here. The shape matches a working Fly service: one always-on machine, a 1 GB volume, `snapback4 deploy` then `snapback4 serve`, and a check on `GET /auth/config`.

## What you change before the first deploy

1. In `fly.toml`, replace `REPLACE_WITH_FLY_APP_NAME` with a unique Fly app name. Ask the person for the name and the region. `iad` is only a default.
2. Create the Fly app and the volume from the cloud computer (`fly apps create`, `fly volumes create app_data`). Do not ask the person to run those commands.
3. Put `FLY_API_TOKEN` in the cloud agent's secrets, or in GitHub Actions secrets if `.github/workflows/fly.yml` will deploy. Make the token on [Fly's tokens page](https://fly.io/user/personal_access_tokens), or with `fly tokens create deploy` after the person signs in at [fly.io](https://fly.io/dashboard). The token line begins with FlyV1. Never commit it.
4. Replace `backend/snapback/schema.q` with the real tables. The file here is the public guestbook example (dev personas `alice` and `bob`). Production `serve` refuses persona headers. Use `use identity password` before any real account. Read [Snapback's guide](https://github.com/aidanpotts97/exact2/blob/main/snapback4/README.md).

## Deploy from the cloud agent

```sh
curl -L https://fly.io/install.sh | sh
export FLY_API_TOKEN=...   # already in the agent secret store; do not print it
bash backend/deploy.sh
```

Or start the GitHub workflow **Fly backend** by hand after the secret exists. It does not run on every push. Open the repo's Actions tab: `https://github.com/OWNER/REPO/actions`.

Secrets that belong to the server (database URLs, third-party API keys) are Fly secrets (`fly secrets set`), not code and not `EXPO_PUBLIC_` variables.

## How the app talks to it

The public address looks like `https://YOUR-APP-NAME.fly.dev`. That address is not a secret. The phone app may store it. Private keys stay on Fly.

**Expo app:** the npm package has everything. In `starters/expo-app`, run `npm install --save-exact snapback4@0.4.33` and read its README ("Choose the client"): `createApp` with the server's address, and the hooks in `snapback4/react`. Try it on a local server first: `npx snapback4 dev --port 4488 --memory --unsafe-dev-doors`. It holds made-up data in memory, and it is empty again when it stops.

**Exact app:** public `expo/exact` does not include the Snapback client. It is three files, `snapback4/online/*.ts`, in `aidanpotts97/exact2`. Copy them into the app and commit them, so a build does not depend on another repository. After the server is up:

1. Decide this **before the first device build**. A new network grant is native. An over-the-air update cannot add it later.
2. In `app.ts`, grant fetch to that origin only (`net.fetch https://YOUR-APP-NAME.fly.dev`).
3. Mount the generated operations. `bun exact.mjs snapback` expects `snapback/schema.q` in the directory **above** the app. This repo keeps the schema in `backend/snapback/` so the Fly image can see it. Either move a copy to the parent layout the Exact verb expects, or point `app.json` `typescript.sources.backend` at the generated folder after `npx snapback4 check` in `backend/`.
4. Give the app the origin as `EXPO_PUBLIC_BACKEND_URL` (plain text on the [project environment variables page](https://docs.expo.dev/eas/environment-variables/manage/)).

`GET /auth/config` is the readiness check copied from the working Fly service. Production `GET /` answers 401. That is Snapback refusing an anonymous data read, not a crashed machine.

## When to skip this folder

Skip it when the app only shows its own screens, or when a form can post to Slack. Say so in the hand-off. Do not create a Fly app "just in case." A Fly machine can cost money. Tell the person before the first deploy, and link [Fly's pricing](https://fly.io/pricing).

## Where it runs later

Keep the server behind one address (`EXPO_PUBLIC_BACKEND_URL`) and keep all tables and rules in `backend/snapback/schema.q`. Then a move to another host changes one address, not the app's code. For an Exact app the address is also a grant in `app.ts`, so that move needs a new build.
