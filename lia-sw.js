'use strict';

// Offline support for Lia (basic).
//
// - Each deploy has its own cache, named after BUILD_ID, which the build script
//   writes in place of the placeholder below. A new deploy = a new cache, so
//   the app can never mix files from two versions.
// - The small app shell is stored when the service worker installs; the rest
//   (engine, fonts, illustrations) is stored the first time it is used.
// - Only files of this site are stored. Supabase, maps and payments always go
//   to the network.
// - Without a stamped BUILD_ID (local `./lia preview`), nothing is stored and
//   the service worker removes itself, so a developer never sees stale files.

const BUILD_ID = 'e8bf50e-1796119018';
const PREFIX = 'lia-';
const CACHE = PREFIX + BUILD_ID;
const SHELL = [
  'index.html',
  'flutter_bootstrap.js',
  'flutter.js',
  'main.dart.js',
  'manifest.json',
  'favicon.png',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
];

if (BUILD_ID.startsWith('__')) {
  self.addEventListener('install', () => self.skipWaiting());
  self.addEventListener('activate', (event) => {
    event.waitUntil(
      (async () => {
        for (const key of await caches.keys()) {
          if (key.startsWith(PREFIX)) await caches.delete(key);
        }
        await self.registration.unregister();
      })()
    );
  });
} else {
  self.addEventListener('install', (event) => {
    // No skipWaiting here: an open page keeps the files it started with.
    // index.html asks for it right at launch (see 'skip-waiting' below).
    event.waitUntil(
      caches
        .open(CACHE)
        .then((cache) =>
          cache.addAll(SHELL.map((url) => new Request(url, { cache: 'reload' })))
        )
    );
  });

  self.addEventListener('activate', (event) => {
    event.waitUntil(
      (async () => {
        for (const key of await caches.keys()) {
          if (key.startsWith(PREFIX) && key !== CACHE) await caches.delete(key);
        }
        await self.clients.claim();
      })()
    );
  });

  self.addEventListener('message', (event) => {
    if (event.data === 'skip-waiting') self.skipWaiting();
  });

  self.addEventListener('fetch', (event) => {
    const request = event.request;
    if (request.method !== 'GET' || request.headers.has('range')) return;
    const url = new URL(request.url);
    if (url.origin !== self.location.origin) return;
    event.respondWith(answer(request));
  });

  async function answer(request) {
    const cache = await caches.open(CACHE);
    // Every page address of this single-page app is served by index.html.
    const key = request.mode === 'navigate' ? 'index.html' : request;
    const cached = await cache.match(key, { ignoreSearch: key === 'index.html' });
    if (cached) return cached;
    const response = await fetch(request);
    if (response.ok && response.status === 200 && request.mode !== 'navigate') {
      cache.put(request, response.clone());
    }
    return response;
  }
}
