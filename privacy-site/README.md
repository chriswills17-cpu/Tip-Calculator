# Privacy policy site on ZimaOS

One nginx container serves the Tip Calculator privacy policy (and AdMob's `app-ads.txt`)
from your ZimaOS server. Your existing Cloudflare Tunnel container publishes it at a
public HTTPS address.

## 1. Fill in the placeholders

In `site/privacy/index.html` and `site/index.html`, replace:

- `[YOUR NAME OR COMPANY]`: the seller name shown on your App Store listing
- `[YOUR CONTACT EMAIL]`: an address where people can reach you about privacy

## 2. Copy the files to the server

Using the ZimaOS **Files** app (or `scp`), copy the `site` folder so it ends up like this:

```
/DATA/AppData/tip-privacy/site/
├── index.html
├── app-ads.txt
└── privacy/
    └── index.html
```

## 3. Install the container

In ZimaOS, open **App Store › Custom Install (+) › Import**, paste `docker-compose.yml`,
and install.

Check it on your home network: `http://<zima-ip>:8088/privacy/`

## 4. Publish it with your Cloudflare Tunnel

In Cloudflare **Zero Trust › Networks › Tunnels › your tunnel › Public Hostname**, add a
hostname (for example `apps.yourdomain.com`) with service type **HTTP** and this URL:

**`<zima-ip>:8088`**, for example `192.168.1.50:8088`

Use the server's IP address, not the container name. Your tunnel container runs on its
own Docker network, so it can't find `tip-privacy-web` by name. Also make sure the
server has a fixed IP (a DHCP reservation on your router).

Then check `https://apps.yourdomain.com/privacy/` and
`https://apps.yourdomain.com/app-ads.txt`.

## 5. Use it

- Set `privacyPolicyURL` in `Tip Calculator/AppConfig.swift` to
  `https://apps.yourdomain.com/privacy/` (with the trailing slash), then delete the
  `#warning` line.
- In App Store Connect, enter the same URL as the **Privacy Policy URL**, and use
  `https://apps.yourdomain.com` as the **Marketing URL** (and the **Support URL**, if you
  have no other). AdMob looks for `app-ads.txt` at the root of the developer website on
  your App Store listing. Once the app is live, AdMob checks it automatically; you can
  see the status under **Apps › app-ads.txt**.

To update the policy later, edit the files in `/DATA/AppData/tip-privacy/site/`.
Changes appear straight away, with no restart needed.

## Troubleshooting

Run these in the ZimaOS terminal (Settings › Developer mode › Web-based SSH) or over SSH:

```
docker ps -a --filter name=tip-privacy
docker logs --tail 30 tip-privacy-web
ls -la /DATA/AppData/tip-privacy /DATA/AppData/tip-privacy/site
curl -I http://localhost:8088/privacy/
```

| What you see | Cause and fix |
|---|---|
| Container stopped, log mentions `not a directory` or `default.conf` | An older version of this YAML mounted `nginx.conf`. Docker made an empty *folder* with that name. Reinstall with the current YAML and delete `/DATA/AppData/tip-privacy/nginx.conf`. |
| `403 Forbidden` | The `site` folder is empty or not where the YAML expects. Check the `ls` output above. |
| `404 Not Found` on /privacy/ | `privacy/index.html` is missing or in the wrong folder. |
| `port is already allocated` | Something else uses 8088. Change `"8088:80"` to another port (such as `"8089:80"`) here and in the tunnel URL. |
| Works on the LAN, `502`/`1033` error on the public URL | The tunnel can't reach the server. Use `http://<zima-ip>:8088` in the tunnel's public hostname. |
