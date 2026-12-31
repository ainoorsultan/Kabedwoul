#!/usr/bin/env python3
import sys, os, json, base64, re, urllib.request, urllib.error, uuid
sys.path.insert(0, os.path.expanduser("~/workspace/kabedwoul-supabase/pylibs"))
sys.path.insert(0, os.path.expanduser("~/workspace/custom-connectors/custom.cloudflare/bin"))
from blake3 import blake3
from cloudflare_api import call, account_id

html = open(os.path.expanduser("~/workspace/your_files/kabedwoul-website/kabedwoul-website.html"), "rb").read().decode()
html = re.sub(r'<link rel="manifest"[^>]*>', '<link rel="manifest" href="/manifest.json">', html, count=1)
if 'rel="manifest"' not in html:
    html = html.replace('</head>', '<link rel="manifest" href="/manifest.json"></head>', 1)
import time
VER=str(int(time.time()))
html = html.replace('</body>', f'<script>if("serviceWorker" in navigator){{navigator.serviceWorker.register("/sw.js?v={VER}").then(r=>r.update())}}</script></body>', 1)

manifest = json.dumps({
    "name": "KABEDWOUL - Doorstep Scrap Pickup, Srinagar", "short_name": "KABEDWOUL",
    "description": "Your Scrap. Our Pickup. A Cleaner Kashmir. Book doorstep scrap pickup in Srinagar.",
    "start_url": "/", "scope": "/", "display": "standalone", "orientation": "portrait",
    "background_color": "#F8FAFC", "theme_color": "#14532D",
    "icons": [{"src": "/logo.jpg", "sizes": "1179x1153", "type": "image/jpeg", "purpose": "any"},
              {"src": "/logo.jpg", "sizes": "512x512", "type": "image/jpeg", "purpose": "maskable"}]})
sw = (f"/* kabedwoul sw v{VER} */"
      "self.addEventListener('install',e=>self.skipWaiting());"
      "self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(ks=>Promise.all(ks.map(k=>caches.delete(k)))).then(()=>clients.claim())));"
      "self.addEventListener('fetch',e=>{e.respondWith(fetch(e.request).catch(()=>caches.match('/')))});"
      "self.addEventListener('push',e=>{let d={title:'KABEDWOUL',body:'',url:'/'};try{d={...d,...e.data.json()}}catch(_){}"
      "e.waitUntil(self.registration.showNotification(d.title,{body:d.body,icon:'/logo.jpg',badge:'/logo.jpg',"
      "tag:'kabedwoul-'+(d.url||'/'),renotify:true,requireInteraction:true,vibrate:[500,200,500,200,800],data:{url:d.url}}))});"
      "self.addEventListener('notificationclick',e=>{e.notification.close();"
      "const url=(e.notification.data&&e.notification.data.url)||'/';"
      "e.waitUntil(clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>{"
      "for(const c of cs){if('focus' in c){if(c.navigate)c.navigate(url);return c.focus();}}"
      "return clients.openWindow(url);}));});")
logo = open(os.path.expanduser("~/workspace/kabedwoul-supabase/kabedwoul-logo.jpg"), "rb").read()
ai_model_path = os.path.expanduser("~/workspace/kabedwoul-supabase/ai-model.json")
ai_model = open(ai_model_path, "rb").read() if os.path.exists(ai_model_path) else b"{}"

assets = {  # path: (bytes, contentType)
    "/index.html": (html.encode(), "text/html; charset=utf-8"),
    "/manifest.json": (manifest.encode(), "application/manifest+json"),
    "/sw.js": (sw.encode(), "application/javascript"),
    "/logo.jpg": (logo, "image/jpeg"),
    "/ai-model.json": (ai_model, "application/json"),
}

def cf_hash(data, path):
    ext = path.rsplit(".", 1)[-1] if "." in path else ""
    return blake3(base64.b64encode(data) + ext.encode()).hexdigest()[:32]

hashes = {p: cf_hash(d, p) for p, (d, _) in assets.items()}
acct = account_id()
import os
proj = os.environ.get("PAGES_PROJECT", "kabedwoul")

# create project if needed
try:
    r = call("POST", f"/accounts/{acct}/pages/projects",
             {"name": proj, "production_branch": "main"})
    print("project created:", r.get("success"), (r.get("result") or {}).get("subdomain"))
except SystemExit:
    print("project create failed (may already exist), continuing")

r = call("GET", f"/accounts/{acct}/pages/projects/{proj}/upload-token")
jwt = (r.get("result") or {}).get("jwt")
print("upload token:", bool(jwt))

def jwt_call(path, body):
    req = urllib.request.Request(f"https://api.cloudflare.com/client/v4{path}",
        data=json.dumps(body).encode(), method="POST")
    req.add_header("Authorization", f"Bearer {jwt}")
    req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            return json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        print(f"JWT call {path} HTTP {e.code}: {e.read().decode(errors='replace')[:1000]}")
        sys.exit(1)

all_hashes = list(hashes.values())
r = jwt_call("/pages/assets/check-missing", {"hashes": all_hashes})
missing = set(r.get("result") or [])
print("missing assets:", len(missing))
if missing:
    payload = [{"key": hashes[p], "value": base64.b64encode(d).decode(),
                "metadata": {"contentType": ct}, "base64": True}
               for p, (d, ct) in assets.items() if hashes[p] in missing]
    r = jwt_call("/pages/assets/upload", payload)
    print("upload:", json.dumps(r.get("result"))[:300])
r = jwt_call("/pages/assets/upsert-hashes", {"hashes": all_hashes})
print("upsert:", r.get("success"))

worker_js = open(os.path.expanduser("~/workspace/kabedwoul-supabase/_worker.js")).read()
boundary = "----kw" + uuid.uuid4().hex
parts = [f'--{boundary}\r\nContent-Disposition: form-data; name="manifest"\r\n\r\n{json.dumps(hashes)}\r\n',
         f'--{boundary}\r\nContent-Disposition: form-data; name="branch"\r\n\r\nmain\r\n',
         f'--{boundary}\r\nContent-Disposition: form-data; name="_worker.js"; filename="_worker.js"\r\nContent-Type: application/javascript+module\r\n\r\n{worker_js}\r\n',
         f'--{boundary}--\r\n']
r = call("POST", f"/accounts/{acct}/pages/projects/{proj}/deployments",
         raw="".join(parts).encode(), content_type=f"multipart/form-data; boundary={boundary}")
res = r.get("result") or {}
print("deployment success:", r.get("success"))
print("URL:", res.get("url"))
print("aliases:", res.get("aliases"))
