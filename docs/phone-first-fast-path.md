# Phone-first fast path: Expo Go → cloud iPhone → AppDrop

The person taps links. The agent runs the commands on its cloud machine. This path does **not** require a paid Apple Developer account, registration through EAS, a TestFlight upload, or a GitHub-to-Expo connection for manual CLI workflows.

## 1. Start coding while setup is underway

- Use the request as the plan. For this path, record `app_type: expo`, `install_on_iphone: expo-go, appdrop` and `simulators: yes` in the private app plan. Leave unrequested backend, telemetry, and update setup off for a quick prototype. Keep the Expo and Exact paths separate.
- Check GitHub and Expo identities before asking the person to log in. Create the private repo from the template yourself if your access allows it. If not, send the official, specific action they need to take. CLI sign-in and sign-in inside Expo Go/Expo Services are separate; mention that once upfront. Never ask for passwords or tokens in chat.
- Start the app and install from the Expo starter's lockfile while account approvals are pending. Cache downloaded packages across runs if the agent supports it; cache by lockfile and Node version, not by copying another app's `node_modules`.
- Group known paid actions in one bounded approval when supported (for example, one simulator with a time cap and one iOS build). Respect platform-required approvals and check availability. Don't make unpaid work wait for that approval.

## 2. Send a tappable Expo Go preview first

From `starters/expo-app`, run `npm run go:tunnel` in a persistent cloud job. Once Expo prints the HTTPS tunnel origin, run this in a second shell:

```sh
node ../../scripts/check-expo-go.mjs 'https://YOUR-PREVIEW.on.expo.app'
# Optional on a JS-only edit, when a unique marker is actually present in
# the iOS entry bundle (lazy routes may not be in that bundle):
node ../../scripts/check-expo-go.mjs 'https://YOUR-PREVIEW.on.expo.app' 'preview-revision-v2'
```

The check prints one HTTPS link only after the Expo Go launch redirect and iOS bundle respond. It does not prove what a physical iPhone displayed. Send that link in chat as **Preview in Expo Go**; a QR code alone is not useful on the same phone. Mention that the preview depends on the cloud session. If the tunnel doesn't work, report that and keep the other requested paths moving; don't send an untested link or repurpose a QR code/build page as Expo Go.

Keep the same development server alive for JavaScript edits and verify that it's serving the revision before reporting a change. If you need a new tunnel, explicitly say it replaces the previous link: close the previous preview and open the new one in Safari, not from Expo Go Recents. For live visual feedback use a **visible** revision marker in development, or give the person a concrete thing to check (e.g. “the Add button is blue”). A successful HTTP check or simulator screenshot isn't confirmation from their phone.

## 3. Reuse the preview in Expo Simulators

For an Expo Go-compatible app, start one approved cloud iPhone with Expo Go and open the same tunnel. Check the actual screen before sharing the simulator session link. The person can also find it in Expo Services under the named project. Reuse this session during the live review rather than paying for a new simulator build for each edit. A custom native module requires the native build path instead.

State the expiry or idle limit if known, and share a screenshot or recording if the session has stopped. Don't keep a live session running after the review unless the person needs it.

## 4. Build once for the agreed install version

If waiting for live feedback, don't queue the device build for an outdated revision. If no review gate was asked for, overlap the approved device build with simulator verification as soon as they're on the same verified revision. Skip TestFlight and internal device registration for this path.

From `starters/expo-app`, use `npx eas-cli@latest workflow:run .eas/workflows/appdrop.yml --non-interactive --json` in the authenticated checkout. It queues the unsigned device archive and then publishes to AppDrop. Track the workflow/job IDs; link to the workflow as progress if it will take a while. Send only the publish job's **share** URL, not a build archive, account dashboard, or management link. If AppDrop asks for first-time setup, let the person complete it on the official install flow.

Tell the person about the free preview as soon as it's ready. Then send **one** final handoff with the current revision and up to three clearly labeled links:

1. **Preview in Expo Go** (temporary).
2. **Open the cloud iPhone** (live session, or label the recording as a recording).
3. **Install on your iPhone with AppDrop** (standalone; no Expo Go needed).

Record wall-clock times at request, first usable preview, simulator first frame, device-build start/end, and share link ready. Track account/approval waits and rebuilds separately so the next run can show what actually improved.
