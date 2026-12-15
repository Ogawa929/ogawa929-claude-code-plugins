# Opening the recorder page

How to open `assets/recorder.html` in each environment, where recordings end up, and what to do when something goes wrong. Explain the matching section to the user in their language. Do not paste the whole file.

## Contents

1. Requirements
2. The launcher script
3. macOS
4. Linux desktop
5. Windows
6. WSL
7. Remote machines (SSH, Dev Containers, Codespaces, Docker)
8. Where recordings are saved
9. Troubleshooting

## 1. Requirements

| Item | Requirement |
|------|-------------|
| Browser | Desktop Chrome, Edge or Firefox, any recent version. Safari may not record WebM; phones and tablets cannot capture the screen |
| How the page is loaded | A secure context: `file://` (opening the file directly), `http://localhost` / `http://127.0.0.1`, or `https://`. On `http://<LAN IP>` the browser hides `getDisplayMedia` and the page reports it |
| Where the browser runs | On the machine whose screen is recorded. A browser on a remote host records the remote screen, not the user's |
| Network | None. The page loads nothing and uploads nothing |

## 2. The launcher script

```bash
bash ${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/scripts/open-recorder.sh          # open the page
bash ${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/scripts/open-recorder.sh --print  # only print where it is
```

Order of attempts:

```
$BROWSER set? ──yes──▶ each ":"-separated entry, "%s" replaced by the target (or target appended)
     │ no / all failed
     ▼
macOS ─▶ open
WSL   ─▶ wslview ─▶ explorer.exe ─▶ cmd.exe /c start
Win   ─▶ explorer.exe ─▶ cmd.exe /c start          (Git Bash, as Claude Code uses on Windows)
Linux ─▶ no $DISPLAY / $WAYLAND_DISPLAY? ─▶ status: no-display (exit 2)
      ─▶ xdg-open ─▶ gio open ─▶ sensible-browser ─▶ x-www-browser
```

On WSL the script hands openers the **Windows** path (`\\wsl.localhost\<distro>\...`), because `$BROWSER` there normally forwards to a Windows program that cannot read a Linux path. If `$BROWSER` is a Linux browser running under WSLg, set `SCREEN_RECORDER_PATH_STYLE=linux`. Note that a WSLg browser sees only Linux windows, so the Windows browser is the better choice for recording the desktop.

## 3. macOS

```bash
open recorder.html                          # default browser
open -a "Google Chrome" recorder.html       # a specific browser
```

The first recording asks for **System Settings → Privacy & Security → Screen Recording** permission for the browser. The browser must be restarted after it is granted.

## 4. Linux desktop

```bash
xdg-open recorder.html
# or: "$BROWSER" recorder.html / google-chrome recorder.html / firefox recorder.html
```

On Wayland, screen capture goes through xdg-desktop-portal, which shows its own picker. If the picker never appears, install the portal package for the desktop (`xdg-desktop-portal-gnome`, `-kde` or `-wlr`).

## 5. Windows

| Shell | Command |
|-------|---------|
| PowerShell | `Start-Process .\recorder.html` |
| cmd | `start "" recorder.html` |
| Git Bash | `start recorder.html` or `explorer.exe "$(cygpath -w recorder.html)"` |
| Explorer | Double-click `recorder.html` |

If Windows asks which app to open the file with, choose Chrome or Edge.

## 6. WSL

The browser runs on Windows and the file lives in the Linux file system. The Windows browser reaches it through the `\\wsl.localhost\<distro>\...` path (`wslpath -w` converts the path).

**With `$BROWSER` set to a Windows bridge** (the launcher's normal case):

```bash
"$BROWSER" "$(wslpath -w recorder.html)"
```

To set up such a bridge, use either option:

```bash
# Option A: wslu
sudo apt install wslu
echo 'export BROWSER=wslview' >> ~/.bashrc

# Option B: a two-line script that passes the target to the Windows default browser
mkdir -p ~/.local/bin
printf '#!/bin/sh\nrundll32.exe url.dll,FileProtocolHandler "$1"\n' > ~/.local/bin/winbrowser
chmod +x ~/.local/bin/winbrowser
echo 'export BROWSER=$HOME/.local/bin/winbrowser' >> ~/.bashrc
```

Option B needs the Windows path (`wslpath -w`). `wslview` accepts either kind of path.

**Without `$BROWSER`:**

```bash
wslview recorder.html                               # if wslu is installed
explorer.exe "$(wslpath -w recorder.html)"          # always available; exits 1 even on success
cmd.exe /c start "" "$(wslpath -w recorder.html)"
```

If company policy blocks `\\wsl.localhost` paths, copy the file to the Windows side and open the copy:

```bash
win_home="$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")"
cp recorder.html "$win_home/Downloads/" && explorer.exe "$(wslpath -w "$win_home/Downloads/recorder.html")"
```

## 7. Remote machines (SSH, Dev Containers, Codespaces, Docker)

Claude Code runs on the remote host, but the screen to record belongs to the user's local machine. The page has to open in the **local** browser.

**Option A: copy the file (simplest).** The page is one self-contained file.

```bash
scp user@host:<plugin-root>/skills/screen-recorder/assets/recorder.html .   # then open it locally
```

In VS Code Remote (SSH, Dev Containers, Codespaces), right-click the file in the Explorer and choose **Download…**.

**Option B: serve it on localhost through port forwarding.** `localhost` counts as a secure context.

```bash
# on the remote host
python3 -m http.server 8765 --bind 127.0.0.1 --directory "${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/assets"

# on the local machine (skip this with VS Code / Codespaces, which forward the port themselves)
ssh -N -L 8765:127.0.0.1:8765 user@host
```

Then open `http://localhost:8765/recorder.html` locally. A Codespaces forwarded URL (`https://…app.github.dev`) also works because it is https. Stop the server afterwards. Never open the page as `http://<host IP>:8765`: that is not a secure context, and screen capture is unavailable.

With either option the recording is saved on the local machine. Upload it (`scp`, drag-and-drop into VS Code) if it is needed on the remote host.

## 8. Where recordings are saved

| Button | Location |
|--------|----------|
| **Save as…** (Chrome, Edge) | Wherever the user picks in the save dialog |
| **Download** | The browser's download folder |

Default download folders:

| Environment | Folder |
|-------------|--------|
| macOS / Linux | `~/Downloads` |
| Windows | `%USERPROFILE%\Downloads` |
| WSL (Windows browser) | `/mnt/c/Users/<windows-user>/Downloads`, found with `wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null \| tr -d '\r')"` |
| Remote setups | The local machine's download folder, not the remote host |

File names default to `screen-recording-YYYYMMDD-HHMMSS.webm`.

## 9. Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| Page says it needs a secure context | Loaded from `http://<IP>` | Open the file directly, or use `http://localhost` / https |
| Page says screen capture is not supported | Phone, tablet or very old browser | Desktop Chrome, Edge or Firefox |
| Page says it cannot record WebM | Safari | Chrome, Edge or Firefox |
| Nothing opens on WSL | `$BROWSER` was given a Linux path, or no bridge exists | Run `open-recorder.sh --print` and pass `target` to `explorer.exe`; set up a bridge (§ 6) |
| Windows asks "How do you want to open this file?" | No default app for `.html` | Pick Chrome or Edge |
| `\\wsl.localhost` path refused | Policy or an old WSL build (`\\wsl$\...`) | Copy the file to the Windows side (§ 6) |
| `status: no-display` | SSH, container or CI shell without a GUI | § 7 |
| No sound in the recording | **Share audio** not ticked, or a single window was shared (Chrome has no window audio) | Tick it; share a tab or, on Windows, the entire screen |
| macOS: black screen or no picker entries | Screen Recording permission missing | System Settings → Privacy & Security → Screen Recording, then restart the browser |
| File bigger than the estimate | Heavy motion on screen | Lower the preset or the custom bitrate; watch **Rate** while recording |
| Choppy video at 60 fps | CPU-bound VP9 encoding | Use 30 fps or the VP8 codec |
| Player shows no length or cannot seek | The duration patch was skipped (the page warned) | `ffmpeg -i in.webm -c copy out.webm` |
| Recording stopped by itself | The shared tab or window closed, or **Stop sharing** was clicked | Expected; everything recorded until then is kept |
