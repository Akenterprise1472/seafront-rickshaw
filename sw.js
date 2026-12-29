const CACHE='rickshaw-driver-v230';
const SHELL=['./index.html','./three.module.js','./manifest.webmanifest','./icon-192.png','./icon-512.png','./bombay-facades.jpg','./rickshaw-photo.jpg','./rickshaw-reference.jpg','./city-surfaces.jpg','./passenger-faces.jpg','./pedestrian-clothes.jpg','./airport-photos.jpg','./traffic-photos.jpg','./dry-road-photos.jpg','./suburb-facades.jpg','./voices-driver-v23.mp3','./voices-man.mp3','./voices-man-v20.mp3','./voices-woman.mp3'];
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('rickshaw-driver-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
 const r=e.request,u=new URL(r.url);
 if(r.method!=='GET'||u.origin!==self.location.origin)return;
 const root=new URL('./',self.location.href);
 if(r.mode==='navigate'&&u.pathname.startsWith(root.pathname)){
  e.respondWith(fetch(r).then(async res=>{if(res.ok){const copy=res.clone();await (await caches.open(CACHE)).put(new URL('./index.html',root).href,copy)}return res}).catch(()=>caches.match(new URL('./index.html',root).href)));return;
 }
 if(SHELL.some(p=>new URL(p,root).pathname===u.pathname))e.respondWith(caches.match(r,{ignoreSearch:true}).then(c=>c||fetch(r)));
});
