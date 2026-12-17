#!/usr/bin/env node
import { pathToFileURL } from 'node:url';

export async function checkPreview(origin, marker, get = fetch) {
  const site = new URL(origin);
  if (site.protocol !== 'https:' || site.username || site.password ||
      site.pathname !== '/' || site.search || site.hash) {
    throw new Error('use the HTTPS origin printed by Expo (no path or credentials)');
  }
  const request = async (url, options = {}) => {
    const response = await get(url, {
      redirect: 'manual',
      cache: 'no-store',
      signal: AbortSignal.timeout(90_000),
      ...options,
    });
    return response;
  };
  const landing = new URL('/_expo/loading?platform=ios', site);
  const page = await request(landing, {
    headers: { 'user-agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Version/18.0 Mobile/15E148 Safari/604.1' },
  });
  if (!page.ok || !page.headers.get('content-type')?.startsWith('text/html') ||
      !(await page.text()).includes('Expo Go')) {
    throw new Error('the iPhone launch page did not offer Expo Go (HTTP ' + page.status + ')');
  }

  const open = await request(new URL('/_expo/link?choice=expo-go&platform=ios', site));
  const location = open.headers.get('location');
  const deep = location && URL.canParse(location) ? new URL(location) : null;
  if (open.status < 300 || open.status >= 400 || !deep ||
      deep.protocol !== 'exps:' || deep.host !== site.host || deep.username || deep.password) {
    throw new Error('the launch endpoint did not redirect to Expo Go on this tunnel');
  }

  const manifestURL = new URL('https://' + site.host + deep.pathname + deep.search);
  manifestURL.searchParams.set('platform', 'ios');
  const manifestResponse = await request(manifestURL, {
    headers: { 'expo-platform': 'ios', accept: 'application/expo+json, application/json' },
  });
  if (!manifestResponse.ok) {
    throw new Error('the iOS manifest failed (HTTP ' + manifestResponse.status + ')');
  }
  const manifest = await manifestResponse.json();
  if (typeof manifest.launchAsset?.url !== 'string' || !manifest.launchAsset.url) {
    throw new Error('the iOS manifest did not name a launch bundle');
  }
  const bundleURL = new URL(manifest.launchAsset.url, manifestURL);
  if (bundleURL.origin !== site.origin || bundleURL.username || bundleURL.password ||
      bundleURL.searchParams.get('platform') !== 'ios') {
    throw new Error('the launch bundle does not point to iOS on this tunnel');
  }
  const bundle = await request(bundleURL);
  const contentType = bundle.headers.get('content-type') ?? '';
  if (!bundle.ok || !/^(?:application|text)\/(?:javascript|x-javascript|octet-stream)(?:;|$)/i.test(contentType)) {
    await bundle.body?.cancel();
    throw new Error('the iOS bundle was not available (HTTP ' + bundle.status + ')');
  }
  if (marker !== undefined) {
    if (!(await bundle.text()).includes(marker)) {
      throw new Error('the expected revision marker was not found in the iOS entry bundle');
    }
  } else {
    const stream = bundle.body?.getReader();
    if (!stream) throw new Error('the iOS bundle was empty');
    const chunk = await stream.read();
    await stream.cancel();
    if (!chunk.value?.length) throw new Error('the iOS bundle was empty');
  }
  return landing.href;
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  const [, , origin, marker, ...rest] = process.argv;
  if (!origin || marker === '' || rest.length || origin === '--help') {
    console.error('Usage: node scripts/check-expo-go.mjs <HTTPS tunnel origin> [expected bundle marker]');
    process.exitCode = origin === '--help' ? 0 : 2;
  } else {
    try {
      console.log(await checkPreview(origin, marker));
    } catch (error) {
      console.error('Expo Go preview not verified: ' + error.message);
      process.exitCode = 1;
    }
  }
}
