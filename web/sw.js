// Sibun Romanum offline cache - SPDX-License-Identifier: MIT
const CACHE = "sibun-v1";
const FILES = ["./", "index.html", "style.css", "game.js", "app.png", "LICENSE",
  "manifest.webmanifest", "icon-192.png", "icon-512.png"];

self.addEventListener("install", e =>
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES))));

self.addEventListener("activate", e =>
  e.waitUntil(caches.keys().then(keys => Promise.all(
    keys.filter(k => k.startsWith("sibun-") && k !== CACHE).map(k => caches.delete(k))))));

self.addEventListener("fetch", e =>
  e.respondWith(caches.match(e.request).then(hit => hit || fetch(e.request))));
