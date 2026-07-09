# Rad Stag — radstagmusic.com

Static website for **Rad Stag** — psychedelic-grunge from the Pacific Northwest.
Plain HTML / CSS / JS. No build step. Served directly by Nginx.

Live embeds:
- **SoundCloud** — the full *Live at Ray's* set (widget player)
- **YouTube** — two live videos (privacy-enhanced `youtube-nocookie` iframes, lazy-loaded)

Outbound links: SoundCloud, YouTube, Tidal, Qobuz, Instagram.

---

## File structure

```
radstagmusic-site/
├── index.html                      # the whole site (single page)
├── css/style.css                   # all styles
├── js/main.js                      # scroll-reveal + year (site works without it)
├── assets/
│   ├── logo-mark.png               # original black-on-white logo
│   ├── logo-square.png             # white logo on transparent (hero)
│   ├── favicon-32/192/512.png      # white-on-transparent tab icons
│   └── og-image.png                # 1200×630 social preview
├── deploy/
│   ├── nginx-radstagmusic.conf     # the Nginx server block (versioned)
│   └── deploy.sh                   # one-command update on the VPS
├── .gitignore
└── README.md
```

## Editing content

Everything visible lives in `index.html`:

- **Swap a YouTube video** — find the `youtube-nocookie.com/embed/VIDEO_ID` iframe and
  replace `VIDEO_ID` with the new video's ID (the part after `watch?v=`).
- **Swap the SoundCloud set** — in the `#listen` section, the `src` contains a
  URL-encoded `soundcloud.com/...` link. Replace it with the encoded URL of the new
  track/playlist. (Encode by replacing `/` with `%2F` and `:` with `%3A`, or use any
  online URL encoder.)
- **Change a link** — the `#find` section has one `<a>` per platform.

## Local preview

```bash
cd radstagmusic-site
python3 -m http.server 8080
# open http://localhost:8080
```

---

## Deploying to the VPS (first time)

> This site is fully isolated from any other site on the VPS. It gets its own
> Nginx server block, its own folder, and its own SSL cert. Nothing about the
> existing site changes.

**1. Point DNS at the VPS** (in your DNS provider):
- `A` record `radstagmusic.com` → your VPS IP
- `A` (or `CNAME`) record `www` → same IP / apex

Wait for propagation, then confirm:
```bash
dig +short radstagmusic.com
```

**2. Create the web root and clone the repo:**
```bash
sudo mkdir -p /var/www/radstagmusic.com
sudo git clone https://github.com/<YOUR_GH_USERNAME>/radstagmusic-site.git \
     /var/www/radstagmusic.com/html
sudo chown -R www-data:www-data /var/www/radstagmusic.com
```

**3. Install the Nginx server block:**
```bash
sudo cp /var/www/radstagmusic.com/html/deploy/nginx-radstagmusic.conf \
        /etc/nginx/sites-available/radstagmusic.com
sudo ln -s /etc/nginx/sites-available/radstagmusic.com \
           /etc/nginx/sites-enabled/radstagmusic.com
sudo nginx -t          # <-- must pass before reloading
sudo systemctl reload nginx
```

Check `http://radstagmusic.com` loads. **Also confirm your existing site still loads.**

**4. Add HTTPS with Let's Encrypt:**
```bash
sudo certbot --nginx -d radstagmusic.com -d www.radstagmusic.com
```
Certbot edits the server block to add SSL + an HTTP→HTTPS redirect, and sets up
auto-renewal. Verify renewal works:
```bash
sudo certbot renew --dry-run
```

Done — the site is live at **https://radstagmusic.com**.

---

## Updating the live site later

Push changes to `main` on GitHub, then on the VPS:
```bash
cd /var/www/radstagmusic.com/html
sudo bash deploy/deploy.sh
```
(No service restart needed — it's a static site. Only reload Nginx if you changed
the `.conf` file.)

### Optional: auto-deploy on push
Add a GitHub Actions workflow that SSHes into the VPS and runs `deploy.sh` on every
push to `main`. Ask Sonnet to generate `.github/workflows/deploy.yml` using an
`appleboy/ssh-action` step and repo secrets for the host, user, and SSH key.
