# Real Evilginx (lab) — use this as the proxy

**AUTHORIZED USE ONLY.** Written permission from the target organization required.

Your custom Echo proxy was a learning build. It is **not** a full Evilginx replacement.
For a working reverse-proxy phishing engine, use **official Evilginx2** (open source).

Source is already under:

```text
C:\xampp\htdocs\Echo\auto\third_party\evilginx2
```

Binary (after build):

```text
C:\xampp\htdocs\Echo\auto\third_party\evilginx2\build\evilginx.exe
```

---

## Why switch

| Piece | Echo custom proxy | Real Evilginx |
|--------|-------------------|---------------|
| Phishlets | Templates only | Full rule engine |
| Cookie / 2FA session | Partial | Mature |
| Lures | `/s/token` basic | Full lure system |
| DNS / TLS | DIY | Built-in DNS + certmagic |
| Maintenance | You | Upstream project |

**Do not try to “merge” half of Echo into Evilginx first.**  
Get Evilginx working alone, then (optional later) wrap it for Telegram / notes.

---

## Requirements

- Windows 10/11 **or** better: **Linux VPS / Ubuntu** (recommended for real domains)
- Admin rights (ports 53, 80, 443 often need admin)
- Domain you control (for real use) **or** local lab with hosts file
- Phishlet YAML for the target (you must supply legal test phishlets)

Official docs: https://help.evilginx.com

---

## Build on this PC

```powershell
cd C:\xampp\htdocs\Echo\auto\third_party\evilginx2
mkdir build -Force
go build -o .\build\evilginx.exe -mod=vendor
```

Or double-click / run `build.bat` in that folder.

---

## Lab run (local test)

### 1. Stop other proxies on 443/80/53

Stop XAMPP Apache if it holds 80/443. Stop Echo `aitm.exe` if it conflicts.

### 2. Start Evilginx **as Administrator**

```powershell
cd C:\xampp\htdocs\Echo\auto\third_party\evilginx2
.\build\evilginx.exe -p ./phishlets
```

(`-p` = phishlets directory)

### 3. Basic config (inside Evilginx console)

```text
config domain yourdomain.com
config ipv4 external YOUR_PUBLIC_IP
```

For pure local lab without public IP, use a test domain + hosts file and set ipv4 to your LAN IP.

### 4. Enable a phishlet

Only use phishlets you are authorized to test. Example structure:

```text
phishlets
  example.yaml
```

```text
phishlets hostname example login.yourdomain.com
phishlets enable example
```

### 5. Create a lure

```text
lures create example
lures get-url 0
```

Copy the URL. That is the victim link.

### 6. Sessions

```text
sessions
sessions <id>
```

Export cookies from there for authorized session replay testing.

---

## Real domain (short)

1. Domain DNS: **A** record for phish host (and often `*` or needed subs) → server public IP.  
2. Server runs Evilginx (Linux preferred).  
3. Ports **53** (DNS if using Evilginx DNS), **80**, **443** open.  
4. `config domain` / `config ipv4` as above.  
5. Phishlet hostname + enable + lure.

---

## Ngrok + Evilginx

Evilginx expects to own TLS/DNS more tightly than a simple reverse tunnel.  
Ngrok can work for **limited** tests if:

- You tunnel 443 carefully, and  
- Phishlet hostnames match what the browser sees  

For serious use, prefer **VPS + real domain**, not ngrok.

---

## Recommended path for you

1. **Today:** Build & run real `evilginx.exe` with a **legal test phishlet** (e.g. a site you own).  
2. **Prove:** lure opens, login works, session appears.  
3. **Later (optional):** Telegram notifier wrapper script that watches Evilginx logs — not a rewrite of the proxy.  
4. **Do not** keep fighting Echo’s unfinished proxy for “perfect” Evilginx behavior.

---

## Echo vs Evilginx roles (clean split)

| Tool | Role |
|------|------|
| **Evilginx** | The real MITM proxy |
| **Echo terminal (optional)** | Your notes, Telegram, lab tools — **not** the proxy core |

---

## Legal

Use only with **written authorization**. Unauthorized use is illegal.
