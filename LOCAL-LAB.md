# Echo local lab (fast path)

## 1. Hosts file (required — fixes "not found")

Windows does **not** know `login.localhost` until you add it.

**Right‑click → Run as Administrator:**

```text
C:\xampp\htdocs\Echo\add-local-hosts.ps1
```

This maps e.g.:

```text
127.0.0.1   login.localhost
127.0.0.1   www.login.localhost
127.0.0.1   academy.login.localhost
```

Test:

```powershell
ping login.localhost
```

Should show `127.0.0.1`.

## 2. Start Echo (developer mode = self-signed TLS)

```powershell
cd C:\xampp\htdocs\Echo
.\start-echo.ps1
```

## 3. Inside Echo — easy wizard (recommended)

```text
setup
```

Answer the questions (press **Enter** for defaults):

1. Base domain → `localhost`  
2. External IP → `127.0.0.1`  
3. Bind IP → `0.0.0.0`  
4. Phishlet name → `example`  
5. Hostname → `login.localhost`  
6. Create lure? → `Y`

It applies config, enables the phishlet, prints **hosts** lines, creates a lure URL, and refreshes the UI.

**Even faster (no questions):**

```text
setup quick
```

Then Admin hosts (use the host list the wizard printed):

```powershell
.\add-local-hosts.ps1 -Hosts "academy.login.localhost,login.localhost"
```

Open the lure URL. Accept the certificate warning (developer mode).

### Manual commands (old way)

```text
config domain localhost
config ipv4 external 127.0.0.1
config ipv4 bind 0.0.0.0
phishlets hostname example login.localhost
phishlets enable example
phishlets get-hosts example
lures create example
lures get-url 0
```

## 4. If still "not found"

| Check | Fix |
|--------|-----|
| hosts missing name | Admin: `.\add-local-hosts.ps1 -Hosts "that.hostname"` |
| wrong URL | Use `lures get-url 0`, not a random path |
| Apache on 443 | Stop XAMPP Apache |
| not developer mode | Use `.\start-echo.ps1` (default is `-developer`) |
| DNS cache | `ipconfig /flushdns` |

## Public domain later

```powershell
.\start-echo.ps1 -Public
```
