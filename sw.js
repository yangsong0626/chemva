const CACHE = 'chemva-v1';
const CORE = [
  './',
  './index.html',
  './targets.html',
  './manifest.webmanifest',
  './icon-192.png',
  './icon-512.png',
  './vendor/RDKit_minimal.js',
  './vendor/RDKit_minimal.wasm',
  './vendor/pptxgen.bundle.js',
];

self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE).then((c) => c.addAll(CORE)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Only handle same-origin static assets; never intercept external ChEMBL API calls
  if (url.origin !== self.location.origin) return;

  // Heavy vendor WASM/JS: cache-first for instant offline startup
  if (url.pathname.includes('/vendor/')) {
    e.respondWith(
      caches.match(req).then((hit) => hit || fetch(req).then((res) => {
        if (res.ok) {
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(req, copy));
        }
        return res;
      }))
    );
    return;
  }

  // HTML / JSON / icons: network-first with offline cache fallback
  e.respondWith(
    fetch(req).then((res) => {
      if (res.ok) {
        const copy = res.clone();
        caches.open(CACHE).then((c) => c.put(req, copy));
      }
      return res;
    }).catch(() => caches.match(req))
  );
});
