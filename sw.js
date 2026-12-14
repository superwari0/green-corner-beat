'use strict';
const base=self.registration.scope;
const cachePrefix='greencorner-beat:'+base+':';
const cacheName=cachePrefix+'2257e30d7f78312f';
const files=["index.html","manifest.webmanifest","icon-180.png","icon-192.png","icon-512.png","maskable.png"].map(path=>new URL(path,base).href);
const indexUrl=new URL('index.html',base).href;
const requests=files.map(url=>new Request(url,{cache:'reload',credentials:'omit'}));
async function populate(){
  const cache=await caches.open(cacheName);
  await cache.addAll(requests);
  return cache;
}
self.addEventListener('install',event=>{
  event.waitUntil(populate().then(()=>self.skipWaiting()));
});
self.addEventListener('activate',event=>{
  event.waitUntil((async()=>{
    const keys=await caches.keys();
    await Promise.all(keys.filter(k=>k.startsWith(cachePrefix)&&k!==cacheName).map(k=>caches.delete(k)));
    await self.clients.claim();
  })());
});
self.addEventListener('message',event=>{
  if(event.data!=='check-cache'||!event.source)return;
  event.waitUntil((async()=>{
    let ok=false;
    try{
      const cache=await caches.open(cacheName);
      const saved=new Set((await cache.keys()).map(r=>r.url));
      if(!files.every(url=>saved.has(url)))await populate();
      ok=true;
    }catch{}
    event.source.postMessage({type:'gc-offline',ok});
  })());
});
self.addEventListener('fetch',event=>{
  const request=event.request;
  if(request.method!=='GET'||request.headers.has('range'))return;
  const requestUrl=new URL(request.url);
  requestUrl.search='';
  requestUrl.hash='';
  const target=requestUrl.href===base?indexUrl:requestUrl.href;
  if(!files.includes(target))return;
  event.respondWith((async()=>{
    const hit=await caches.match(target,{cacheName}).catch(()=>null);
    return hit||fetch(request);
  })());
});
