/*
 * Service worker de Sanad (lot 8, utilisation hors connexion).
 *
 * Gabarit : vite.config.ts (plugin sanad-offline) remplit les constantes BUILD
 * (empreinte du build) et PRECACHE (liste des fichiers du build), puis l'écrit
 * dans dist/sw.js. JavaScript simple, ni compilé ni empaqueté.
 *
 * Ce qu'il garde, pour que Word ouvre le complément sans connexion :
 * - pages et fichiers du build (précachés à l'installation) : réseau d'abord
 *   pour les pages, cache d'abord pour /assets/ (noms avec empreinte) ;
 * - office.js et les fichiers qu'il charge (appsforoffice.microsoft.com),
 *   polices Google Fonts et jsDelivr : réseau d'abord, copie en cache sinon.
 *
 * Il ne touche pas aux textes des riwayat (data/*.json) : ils sont téléchargés
 * à la demande dans Paramètres (src/offline/offlineTexts.ts, cache
 * « sanad-textes-v1 », jamais vidé ici), ni à manifest-version.json et
 * data/integrity.json, toujours lus sur le réseau.
 */
const BUILD = '68ddb1fa5c033e9c';
const PRECACHE = ["assets/Icon-COTn2ZMN.js","assets/blocks-Bz9V5KxM.js","assets/clipboard-ClQlx3_U.js","assets/commands-ClEQ2Nu4.js","assets/compare-C8dCAjYo.js","assets/compare-Dl9loXK9.css","assets/dialogSettings-DIkYYjk_.js","assets/displayChoices-DEpFY3El.js","assets/goto-CVzsYZ9u.css","assets/goto-lVFdxwve.js","assets/icon-16.png","assets/icon-32.png","assets/icon-64.png","assets/icon-80.png","assets/jsx-runtime-Db-_YT-E.js","assets/local-CImEuKvt.js","assets/main-B41Q4uFE.css","assets/main-D49JL-K2.js","assets/message-CZ0pYRhN.js","assets/message-DqHTwuGY.css","assets/registerWorker-CMNaIU-d.js","assets/ribbon/basmala-16.png","assets/ribbon/basmala-20.png","assets/ribbon/basmala-24.png","assets/ribbon/basmala-32.png","assets/ribbon/basmala-40.png","assets/ribbon/basmala-48.png","assets/ribbon/basmala-64.png","assets/ribbon/basmala-80.png","assets/ribbon/block-16.png","assets/ribbon/block-20.png","assets/ribbon/block-24.png","assets/ribbon/block-32.png","assets/ribbon/block-40.png","assets/ribbon/block-48.png","assets/ribbon/block-64.png","assets/ribbon/block-80.png","assets/ribbon/browse-16.png","assets/ribbon/browse-20.png","assets/ribbon/browse-24.png","assets/ribbon/browse-32.png","assets/ribbon/browse-40.png","assets/ribbon/browse-48.png","assets/ribbon/browse-64.png","assets/ribbon/browse-80.png","assets/ribbon/compare-16.png","assets/ribbon/compare-20.png","assets/ribbon/compare-24.png","assets/ribbon/compare-32.png","assets/ribbon/compare-40.png","assets/ribbon/compare-48.png","assets/ribbon/compare-64.png","assets/ribbon/compare-80.png","assets/ribbon/edit-block-16.png","assets/ribbon/edit-block-20.png","assets/ribbon/edit-block-24.png","assets/ribbon/edit-block-32.png","assets/ribbon/edit-block-40.png","assets/ribbon/edit-block-48.png","assets/ribbon/edit-block-64.png","assets/ribbon/edit-block-80.png","assets/ribbon/font-16.png","assets/ribbon/font-20.png","assets/ribbon/font-24.png","assets/ribbon/font-32.png","assets/ribbon/font-40.png","assets/ribbon/font-48.png","assets/ribbon/font-64.png","assets/ribbon/font-80.png","assets/ribbon/goto-16.png","assets/ribbon/goto-20.png","assets/ribbon/goto-24.png","assets/ribbon/goto-32.png","assets/ribbon/goto-40.png","assets/ribbon/goto-48.png","assets/ribbon/goto-64.png","assets/ribbon/goto-80.png","assets/ribbon/hizb-16.png","assets/ribbon/hizb-20.png","assets/ribbon/hizb-24.png","assets/ribbon/hizb-32.png","assets/ribbon/hizb-40.png","assets/ribbon/hizb-48.png","assets/ribbon/hizb-64.png","assets/ribbon/hizb-80.png","assets/ribbon/layout-16.png","assets/ribbon/layout-20.png","assets/ribbon/layout-24.png","assets/ribbon/layout-32.png","assets/ribbon/layout-40.png","assets/ribbon/layout-48.png","assets/ribbon/layout-64.png","assets/ribbon/layout-80.png","assets/ribbon/numbers-16.png","assets/ribbon/numbers-20.png","assets/ribbon/numbers-24.png","assets/ribbon/numbers-32.png","assets/ribbon/numbers-40.png","assets/ribbon/numbers-48.png","assets/ribbon/numbers-64.png","assets/ribbon/numbers-80.png","assets/ribbon/reference-16.png","assets/ribbon/reference-20.png","assets/ribbon/reference-24.png","assets/ribbon/reference-32.png","assets/ribbon/reference-40.png","assets/ribbon/reference-48.png","assets/ribbon/reference-64.png","assets/ribbon/reference-80.png","assets/ribbon/sajda-16.png","assets/ribbon/sajda-20.png","assets/ribbon/sajda-24.png","assets/ribbon/sajda-32.png","assets/ribbon/sajda-40.png","assets/ribbon/sajda-48.png","assets/ribbon/sajda-64.png","assets/ribbon/sajda-80.png","assets/ribbon/search-16.png","assets/ribbon/search-20.png","assets/ribbon/search-24.png","assets/ribbon/search-32.png","assets/ribbon/search-40.png","assets/ribbon/search-48.png","assets/ribbon/search-64.png","assets/ribbon/search-80.png","assets/ribbon/search-selection-16.png","assets/ribbon/search-selection-20.png","assets/ribbon/search-selection-24.png","assets/ribbon/search-selection-32.png","assets/ribbon/search-selection-40.png","assets/ribbon/search-selection-48.png","assets/ribbon/search-selection-64.png","assets/ribbon/search-selection-80.png","assets/ribbon/settings-16.png","assets/ribbon/settings-20.png","assets/ribbon/settings-24.png","assets/ribbon/settings-32.png","assets/ribbon/settings-40.png","assets/ribbon/settings-48.png","assets/ribbon/settings-64.png","assets/ribbon/settings-80.png","assets/ribbon/size-16.png","assets/ribbon/size-20.png","assets/ribbon/size-24.png","assets/ribbon/size-32.png","assets/ribbon/size-40.png","assets/ribbon/size-48.png","assets/ribbon/size-64.png","assets/ribbon/size-80.png","assets/ribbon/style-16.png","assets/ribbon/style-20.png","assets/ribbon/style-24.png","assets/ribbon/style-32.png","assets/ribbon/style-40.png","assets/ribbon/style-48.png","assets/ribbon/style-64.png","assets/ribbon/style-80.png","assets/ribbon/surah-name-16.png","assets/ribbon/surah-name-20.png","assets/ribbon/surah-name-24.png","assets/ribbon/surah-name-32.png","assets/ribbon/surah-name-40.png","assets/ribbon/surah-name-48.png","assets/ribbon/surah-name-64.png","assets/ribbon/surah-name-80.png","assets/ribbon/unblock-16.png","assets/ribbon/unblock-20.png","assets/ribbon/unblock-24.png","assets/ribbon/unblock-32.png","assets/ribbon/unblock-40.png","assets/ribbon/unblock-48.png","assets/ribbon/unblock-64.png","assets/ribbon/unblock-80.png","assets/search-BBxFa_XZ.js","assets/search-ByTinojN.js","assets/search-DWe1FvnP.css","assets/settings-DVtKwlRe.js","assets/settings-FHV3sZ3p.css","assets/settingsDialog-BAPjRKnE.js","assets/taskpane-BaSSEqW5.js","assets/taskpane-Dfs8zZRi.css","assets/tokens-Bq7OtSLK.css","assets/tokens-Cc8NKRZc.js","assets/wordActions-DvWfiZzj.js","commands.html","compare.html","favicon.svg","goto.html","index.html","legal.css","message.html","privacy.html","search.html","settings.html","support.html","taskpane.html","terms.html"];
const SHELL = `sanad-shell-${BUILD}`;
const RUNTIME = 'sanad-runtime-v1';
const KEEP = new Set([SHELL, RUNTIME, 'sanad-textes-v1']);
const CDN_HOSTS = ['appsforoffice.microsoft.com', 'fonts.googleapis.com', 'fonts.gstatic.com', 'cdn.jsdelivr.net'];

const scope = new URL(self.registration.scope);

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches
      .open(SHELL)
      .then((cache) => cache.addAll(PRECACHE.map((p) => new URL(p, scope).href)))
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => k.startsWith('sanad-') && !KEEP.has(k)).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

/** Clé de cache d'une page : adresse sans paramètres (?mv=…, ?s=…), « / » vaut index.html. */
function pageKey(href) {
  const u = new URL(href);
  u.search = '';
  u.hash = '';
  if (u.pathname.endsWith('/')) u.pathname += 'index.html';
  return u.href;
}

/** Réseau d'abord ; en cas d'échec (hors connexion), copie en cache. */
async function networkFirst(request, cacheName, key) {
  try {
    const response = await fetch(request);
    if (response.ok || response.type === 'opaque') await (await caches.open(cacheName)).put(key, response.clone());
    return response;
  } catch (error) {
    const cached = await caches.match(key, { ignoreVary: true });
    if (cached) return cached;
    throw error;
  }
}

/** Cache d'abord : fichiers du build dont le nom porte une empreinte. */
async function cacheFirst(request) {
  const cached = await caches.match(request, { ignoreVary: true });
  if (cached) return cached;
  const response = await fetch(request);
  if (response.ok) await (await caches.open(RUNTIME)).put(request, response.clone());
  return response;
}

function isPassThrough(url) {
  const path = url.pathname.slice(scope.pathname.length);
  return path.startsWith('data/') || path === 'manifest-version.json' || path === 'sw.js';
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);

  if (url.origin === scope.origin && url.pathname.startsWith(scope.pathname)) {
    if (isPassThrough(url)) return;
    // Pages : la version en ligne si possible, sinon celle du cache, quels que soient les paramètres (?mv=…, ?s=…).
    if (request.mode === 'navigate' || url.pathname.endsWith('.html') || url.pathname === scope.pathname) {
      event.respondWith(networkFirst(request, SHELL, pageKey(request.url)));
      return;
    }
    if (url.pathname.startsWith(`${scope.pathname}assets/`)) {
      event.respondWith(cacheFirst(request));
      return;
    }
    event.respondWith(networkFirst(request, RUNTIME, request));
    return;
  }

  if (CDN_HOSTS.includes(url.hostname)) event.respondWith(networkFirst(request, RUNTIME, request));
});

/**
 * Fichiers chargés avant que le service worker ne contrôle la page (première
 * ouverture) : la page envoie leur liste, ils sont mis en cache tout de suite
 * (office.js charge d'autres scripts selon l'hôte, inconnus au build).
 */
self.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || data.type !== 'sanad-cache' || !Array.isArray(data.urls)) return;
  event.waitUntil(
    caches.open(RUNTIME).then((cache) =>
      Promise.all(
        data.urls.map(async (href) => {
          try {
            const url = new URL(href);
            const own = url.origin === scope.origin && url.pathname.startsWith(scope.pathname);
            if (!own && !CDN_HOSTS.includes(url.hostname)) return;
            if (own && isPassThrough(url)) return;
            const page = own && (url.pathname.endsWith('.html') || url.pathname.endsWith('/'));
            const key = page ? pageKey(href) : href;
            if (await caches.match(key, { ignoreVary: true })) return;
            const response = await fetch(href, own ? {} : { mode: 'no-cors' });
            if (response.ok || response.type === 'opaque') await cache.put(key, response);
          } catch {
            /* hors connexion ou adresse refusée : rien à garder */
          }
        }),
      ),
    ),
  );
});
