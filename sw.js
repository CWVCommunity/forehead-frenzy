/* Keeps the whole game on the phone so it plays without internet.
   Cached files are served first, then refreshed in the background when online. */
const CACHE = "forehead-frenzy-v1";
const SHELL = [
  "./",
  "index.html",
  "manifest.webmanifest",
  "icons/icon-192.png",
  "icons/icon-512.png",
  "icons/apple-touch-icon.png",
  "fonts/barlow-condensed-700.woff2",
  "fonts/barlow-condensed-800.woff2",
  "fonts/figtree-500.woff2"
];

self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});
self.addEventListener("fetch", e => {
  const req = e.request;
  if(req.method !== "GET" || new URL(req.url).origin !== location.origin) return;
  const fresh = caches.open(CACHE).then(cache => fetch(req).then(res => {
    if(res && res.ok) return cache.put(req, res.clone()).then(() => res);
    return res;
  }));
  e.respondWith(caches.match(req, {ignoreSearch:true}).then(hit => hit || fresh));
  e.waitUntil(fresh.catch(() => {}));
});
