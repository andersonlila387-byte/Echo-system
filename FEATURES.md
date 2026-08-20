# Echo lab → Evilginx feature backlog

**Purpose:** Inventory of everything built in the custom Echo / AiTM stack, so we can port useful pieces onto **real Evilginx** and throw away the unfinished custom frontend/backend.

**Legal:** Authorized red-team / lab use only. Written permission required.

**Status of custom stack:** Abandoned as the proxy core. Prefer official Evilginx2 (`auto/third_party/evilginx2`).

---

## Priority for porting to Evilginx

| Priority | Feature | Why |
|----------|---------|-----|
| P0 | Terminal-first operator UX | Matches Evilginx console mental model |
| P0 | Solo operator setup (name + Telegram) | One-machine, no team/PHP |
| P0 | Telegram capture alerts | Creds / cookies → bot |
| P1 | Ngrok detect/start/save URL | **Done on Echo** — `ngrok` CLI (detect/start/apply/token) |
| P1 | Lure URL generation & list | Evilginx already has lures; align UX |
| P1 | Session list + export pack | **Done** — `export <id> [telegram]`, HTML report, dashboard export |
| P2 | Lab CA / local TLS notes | Evilginx has certmagic; keep lab docs |
| P2 | Bot block / scanner block | Evilginx has botguard (Pro); open-source basic block |
| P2 | JA3 / utls outbound | Hardening against TLS fingerprinting |
| P3 | Phishlet library import (GitHub + upload) | Management only; Evilginx already loads YAML |
| P3 | Payload store `/r/{slug}` | Optional landing HTML host |
| P3 | Dashboard analytics | Optional later; not core proxy |
| Skip | Multi-user team ACL / admin quotas | User chose solo |
| Skip | PHP dashboard / Gin dual API surface | Noise; not needed with Evilginx CLI |

---

## 1. Architecture (what we built — for reference only)

```
[Victim browser]
      →  reverse proxy (custom Go :8443)  →  real target
      →  harvest creds + cookies
      →  MySQL + optional Telegram

[Operator]
      →  terminal CLI (aitm)  OR  PHP UI (deprecated)
      →  campaigns, lures, sessions, ngrok, settings
```

**Keep idea:** single process, terminal control, optional alerts.  
**Drop idea:** PHP as control plane for the proxy.

---

## 2. Reverse proxy / AiTM engine (Go)

### 2.1 Core proxy
- [x] Victim-facing HTTPS (lab CA) or TLS files / autocert hooks in config
- [x] Host → campaign / upstream resolution (DNS mapping table + in-memory manager)
- [x] `httputil.ReverseProxy` + custom transport
- [x] utls JA3 profile mimic (chrome/firefox/ios)
- [x] Optional outbound proxy rotation (IP cloaking)
- [x] Strip client IP headers (X-Forwarded-For, CF-Connecting-IP, etc.)
- [x] WebSocket bridge
- [x] Static payload store: `/r/{slug}` HTML landings

### 2.2 Evilginx-like request path
- [x] Lure path: `/s/{token}` → bind session, click count, redirect to `/` or `redirect_url`
- [x] Session cookie `AITM_SID` (or equivalent)
- [x] Origin / Referer rewrite to upstream host
- [x] Sec-Fetch-Site adjustment
- [x] OPTIONS CORS preflight handling
- [x] Location / Content-Location / Refresh header rewrite back to phish host
- [x] Set-Cookie domain rewrite onto phish host
- [x] Strip `__Host-` / `__Secure-` / Partitioned where needed for phish host
- [x] SameSite=None + Secure for cookie retention patterns
- [x] CSP / HSTS / X-Frame-Options / COOP / CORP strip (toggleable)
- [x] SRI integrity strip (toggleable)
- [x] HTML/CSS/JS URL rewrite (upstream host → phish host)
- [x] JS injection hooks for client harvest (`/__aitm/log`)

### 2.3 Harvest
- [x] POST body credential parse (form / JSON / multipart)
- [x] Username / password / OTP field hints (configurable)
- [x] Cookie merge from Set-Cookie + JS
- [x] localStorage / fingerprint capture hooks
- [x] Session completeness flag
- [x] HTTP event logging (optional body log)
- [x] Webhook fire on credentials / cookies
- [x] Telegram notify on credentials / cookies (operator profile)

### 2.4 Engine feature toggles
- [x] MFA / cookie harvest mode flags
- [x] JS inject on/off
- [x] SRI / CSP / HSTS strip on/off
- [x] Body rewrite on/off
- [x] Bot block (basic UA / scanner list)
- [x] Runtime reload of proxy settings without full redesign

### 2.5 Reality check
Custom proxy **did not reach** production Evilginx quality. Treat items above as a **spec checklist** when hardening wrappers around real Evilginx, not as “already done better than Evilginx.”

---

## 3. Campaigns, DNS, lures (control plane)

- [x] Campaign model: title, target_url, phishing_domain, redirect_url, active, webhook
- [x] Auto DNS map: host → upstream on campaign create
- [x] Default lure created with campaign
- [x] Multiple lures per campaign (token, label, click_count)
- [x] Lure URL builder: `https://{host}[:port]/s/{token}`
- [x] Smart port: skip `:8443` for ngrok / public tunnel hosts
- [x] List campaigns with default lure attached (API)
- [x] Sessions listed per campaign; delete session
- [x] Session export pack idea (JSON + geo hooks in PHP power API)

**Evilginx native equivalents:** `phishlets`, `lures`, `sessions` — reimplement UX as thin CLI helpers if needed, not a second proxy.

---

## 4. Terminal CLI (Go `aitm` — keep as product direction)

### 4.1 Operator setup (solo, no PHP)
- [x] First-run wizard: **name**, email, password, **Telegram bot token**, **chat ID**
- [x] `setup` / `register` re-runnable
- [x] `whoami` — show operator profile
- [x] `telegram` — update bot/chat
- [x] `tgtest` — sync test message; real pass/fail
- [x] Encrypted bot token at rest (AES-GCM)
- [x] Prompt named after operator (e.g. `jaytech>`)
- [x] Solo mode: no team quotas / link-kill (PHP side had `ECHO_SOLO_MODE`)

### 4.2 Operations
- [x] `help`, `status`, `clear`, `banner`, `quit`
- [x] `create` — interactive campaign + default lure
- [x] `campaigns` — table with lure preview
- [x] `lure` / `lure <id>` — full URL + optional new lure
- [x] `sessions` — recent captures
- [x] `dns` — host maps
- [x] Fancy Evilginx-style banner / colored logs / tables

### 4.3 Ngrok (terminal)
- [x] `ngrok` status (saved + live agent)
- [x] `ngrok detect` — read `http://127.0.0.1:4040/api/tunnels`, save HTTPS URL
- [x] `ngrok start` — request tunnel / start binary / poll for URL
- [x] `ngrok set <url>` — manual paste
- [x] `ngrok token <authtoken>` — store encrypted
- [x] `ngrok clear` / `ngrok web`
- [x] `create` asks: use ngrok host as phishing domain?

### 4.4 Telegram reliability
- [x] Longer HTTP timeout (~45s)
- [x] `HTTPS_PROXY` / `HTTP_PROXY` respected
- [x] Optional `TELEGRAM_API_BASE`
- [x] Token redacted in error logs
- [x] Sync vs async send (setup waits for result)

---

## 5. PHP dashboard (DEPRECATED — delete)

Built for multi-page ops; user rejected as control plane. Documented only so we don’t re-invent randomly later.

### 5.1 App pages (Tailwind)
- Dashboard analytics (4 KPIs, charts, top URLs, recent captures)
- Projects / captures (collector tokens)
- Campaigns / sessions / board
- Engine settings UI
- Ngrok / network / mail / payloads / phishlets / OSINT / locator / live SSE
- 2FA TOTP generator (like 2fa.fb.tools)
- Suite (reports, A/B, search, webhooks, lab sim, metrics, …)
- Settings (Telegram, Discord, Slack webhooks)
- Tutorial modal + floating help bubble
- Grouped sidebar + workflow chips
- Solo mode messaging

### 5.2 PHP APIs
- Auth register/login (later: Telegram required on register)
- Projects CRUD + collector
- Captures list/delete
- S2S bridge to Go (`X-Echo-Service-Key`, PHP user id)
- Power pack (2FA for login, phishlet sync, board, panic, clone, QR, ROE, audit)
- Tools: ngrok, network whitelist, locator, OSINT
- Stats series for charts
- Admin team ACL (block, quotas, link shutdown) — **rejected for solo**

### 5.3 Security / crypto (PHP)
- Email at rest: blind HMAC index + AES-GCM
- Settings secrets encrypted
- Capture payload decrypt for UI
- Generated data keys in config

**Port to Evilginx world only if needed:** encrypted secrets storage patterns, Telegram register fields — not the PHP app itself.

---

## 6. Ops / packaging

- [x] `start-aitm.ps1` / `.bat` (new window / background)
- [x] `start-evilginx.ps1` launcher for real Evilginx
- [x] Docker-compose notes for MySQL
- [x] Gin release mode / quiet route dump
- [x] Config YAML (DSN, ports, JA3, TLS, service key)
- [x] EVILGINX-LAB.md — how to run real Evilginx

---

## 7. Explicit non-goals / refused

- WiFi password cracking / camera feed hijack
- Unauthorized phishing against third parties
- Shipping default weak secrets to production

---

## 8. Suggested clean architecture (after wipe)

```
Echo/   (or new folder)
  FEATURES.md              ← this file
  EVILGINX-LAB.md
  evilginx2/               ← official upstream (third_party or root)
  wrappers/                ← NEW, small only:
    telegram_notify/       ← watch sessions / hooks
    ngrok_helper/          ← optional CLI sugar
  # NO custom reverse proxy
  # NO PHP control plane for MITM
```

### Porting order (when ready)
1. Use stock Evilginx daily until lures/sessions work.
2. Add **Telegram notifier** reading Evilginx session events or export files.
3. Add **ngrok helper** script (detect URL → print lure host hint).
4. Only then consider UI; never replace Evilginx HTTP MITM with the old Go proxy.

---

## 9. Cleanup note

Custom **frontend** (PHP app, assets, admin) and **backend** (custom Go `aitm` proxy/API, PHP APIs) were removed so the tree stays:

- Feature backlog (`FEATURES.md`)
- Evilginx source + lab guide
- Fresh start for upgrades **on top of real Evilginx**

---

*Generated from the Echo lab build session. Use as a checklist, not as proof the custom proxy was production-ready.*
