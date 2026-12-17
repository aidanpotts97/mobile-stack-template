import test from 'node:test';
import assert from 'node:assert/strict';
import { checkPreview } from './check-expo-go.mjs';

const origin = 'https://preview.example.test';
const launch = '/_expo/loading?platform=ios';
const redirect = '/_expo/link?choice=expo-go&platform=ios';
const manifest = '/?platform=ios';
const bundle = '/entry.bundle?platform=ios';
function fixture(overrides = {}) {
  return async (url, options) => {
    assert.equal(url.origin, origin);
    assert.equal(options.redirect, 'manual');
    const key = url.pathname + url.search;
    if (overrides[key]) return overrides[key];
    if (key === launch) return new Response('<a>Expo Go</a>', { headers: { 'content-type': 'text/html' } });
    if (key === redirect) return new Response(null, { status: 307, headers: { location: 'exps://preview.example.test' } });
    if (key === manifest) {
      assert.equal(options.headers['expo-platform'], 'ios');
      return Response.json({ launchAsset: { url: bundle.slice(1) } });
    }
    if (key === bundle) return new Response('console.log("preview-blue-v2");', { headers: { 'content-type': 'application/javascript; charset=utf-8' } });
    assert.fail('Unexpected request: ' + key);
  };
}

test('returns only the iPhone launch page after checking the bundle', async () => {
  assert.equal(await checkPreview(origin, undefined, fixture()), origin + launch);
  assert.equal(await checkPreview(origin, 'preview-blue-v2', fixture()), origin + launch);
});
test('catches a stale revision', async () => {
  await assert.rejects(checkPreview(origin, 'preview-green-v3', fixture()), /expected revision marker/);
});
test('catches an HTML error masquerading as a bundle', async () => {
  await assert.rejects(checkPreview(origin, undefined, fixture({
    [bundle]: new Response('<html>Gateway error</html>', { headers: { 'content-type': 'text/html' } }),
  })), /bundle was not available/);
});
test('does not follow a cross-host launch redirect', async () => {
  await assert.rejects(checkPreview(origin, undefined, fixture({
    [redirect]: new Response(null, { status: 307, headers: { location: 'exps://elsewhere.example.test' } }),
  })), /did not redirect/);
});
test('rejects an off-origin bundle and an empty valid-looking bundle', async () => {
  await assert.rejects(checkPreview(origin, undefined, fixture({
    [manifest]: Response.json({ launchAsset: { url: 'https://elsewhere.example.test/entry.bundle?platform=ios' } }),
  })), /does not point to iOS on this tunnel/);
  await assert.rejects(checkPreview(origin, undefined, fixture({
    [bundle]: new Response('', { headers: { 'content-type': 'application/javascript' } }),
  })), /bundle was empty/);
});
