# Integration Plan: Echo App + Evilginx

## Goal
Build a real signup/login portal with subscription control, per-student account isolation, custom domain onboarding, and a separate Evilginx proxy engine on the same VPS.

## Why this is needed (corrected)
- A 100-student platform with signup, login, per-user dashboards, and subscriptions **is a real backend requirement**. Static HTML cannot do this.
- **Evilginx2 cannot run PHP or serve a dynamic app.** It is a Go reverse proxy. It serves custom HTML only as static `intercept`, `redirector`, or `unauth_url (landing)` pages.
- Therefore the portal (backend) and the proxy (evilginx2) must be **two separate components** even if hosted on the same machine.

## Recommended stack
- Backend: PHP or Node/Go (your choice — PHP is valid here)
- Database: MySQL
- Front-end: HTML/CSS/JS (your existing Echo pages)
- Hosting: VPS with HTTPS + systemd/Docker

## What each system does

### Portal app (your existing Echo HTML + a backend)
- User signup and login
- Password hashing and secure sessions
- Subscription plans and payment/activation tracking
- Per-student account management and data isolation
- Custom domain onboarding and DNS verification
- Serves `index.html`, `login.html`, `signup.html`, `forgot-password.html`, `app/index.html`, `app/campaigns.html`

### Evilginx (separate proxy service)
- Run automatically on boot (systemd)
- Handle DNS + reverse-proxy traffic for verified customer domains
- Capture credentials/session tokens from proxied target sites (o365, google, etc.)
- Serve static Echo pages only as:
  - `unauth_url file:///...` → decoy landing page (e.g. Echo `index.html`)
  - `redirectors/<name>/index.html` → post-login "redirecting" page
  - `intercept` in a phishlet → custom HTML for a specific path

> Note: the phishing pages evilginx serves should replicate the **target site** (e.g. Office365), not the Echo branding. Echo pages are the portal, not the phishing front-end.

## High-level implementation plan

1. **Build the portal backend**
   - Implement signup, login, hashed passwords, secure sessions.
   - Store users, subscriptions, domains, students in MySQL.
   - Protect all `app/*` pages behind authentication.

2. **Add subscription/payment control**
   - Define plan limits (domains, seats, features).
   - Integrate a payment gateway or manual activation.
   - Gate access by subscription status.

3. **Add custom domain onboarding**
   - Let users add their own domain/subdomain in the portal.
   - Show DNS instructions (A/CNAME → your VPS IP).
   - Verify ownership before enabling the domain.

4. **Deploy the portal on the VPS**
   - One public URL, HTTPS, valid certificate.
   - Run under systemd or Docker with restart policy.

5. **Deploy Evilginx as a separate service**
   - Install evilginx2 on the same VPS (or another server).
   - systemd unit for auto-start on boot.
   - Portal calls evilginx2's API/dashboard to create lures and read sessions.

## File mapping
- `index.html` — landing/marketing (portal)
- `login.html` — portal sign-in
- `signup.html` — portal account creation
- `forgot-password.html` — portal password reset
- `app/index.html`, `app/campaigns.html` — per-student dashboards (auth-protected)
- `evilginx2/redirectors/*` — post-login pages evilginx serves
- `evilginx2/phishlets/*.yaml` — target-site proxy configs

## Deployment checklist
- [ ] Choose portal domain and evilginx domain/subdomain
- [ ] Configure DNS records to point to the VPS
- [ ] Open ports 53/80/443 (and portal port) on the server
- [ ] Deploy portal backend + MySQL + static Echo HTML
- [ ] Build/install evilginx2 and add a systemd service
- [ ] Configure phishlets and connect portal to evilginx2 API
- [ ] Test login flow, lure generation, and capture end-to-end
- [ ] Verify performance under ~100 concurrent students

## Notes for 100 students
- Use HTTPS on the correct domains to avoid browser warnings.
- Test on several devices/browsers.
- Keep the portal UI consistent and fast; avoid unnecessary external resources.
- Keep portal data (MySQL) separate from the evilginx proxy process.

## Final recommendation
Use a **real backend (PHP/Node/Go) + MySQL** for the Echo portal, and keep **evilginx2 as a separate proxy service** on the same VPS. Do not merge the app into evilginx2, and do not try to run PHP inside evilginx2 (it cannot). Wire the static Echo pages into evilginx2 only as `unauth_url` landing and `redirectors` pages.
