---
name: screen-recorder
description: Use when the user wants to record a video of their screen, a window or a browser tab ("画面録画して", "画面を撮影したい", "操作を動画で残したい", "スクリーンレコーディング", "record my screen", "make a screen recording"), or asks how to open this screen recorder on another machine, OS or remote setup. Opens a self-contained HTML page that records with the browser's Screen Capture API and MediaRecorder and saves a .webm file. File size is set up front by a quality preset (resolution, frame rate, bitrate), because MediaRecorder compresses only while recording and the page does not re-encode afterwards. Do NOT use for still screenshots, for terminal-session recording (asciinema), or for editing or converting an existing video.
---

# Screen Recorder

A one-file page records the screen in the user's own browser and saves WebM. Claude opens the page and explains the choices. The recording itself needs the user's clicks: browsers do not let a script choose what to share.

| File | Role |
|------|------|
| `assets/recorder.html` | The recorder page. No dependencies, works offline, uploads nothing |
| `scripts/open-recorder.sh` | Detects the environment and opens the page |
| `references/launching.md` | How to open the page on each OS and remote setup, where files are saved, troubleshooting |

## Workflow

1. **Open the page.**

   ```bash
   bash ${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/scripts/open-recorder.sh
   ```

   It prints `key: value` lines (`environment`, `page`, `target`, `file-url`, `opener`, `status`). Act on `status`:

   | status | Meaning | Next |
   |--------|---------|------|
   | `launched` | An opener ran | Step 2 |
   | `no-display` (exit 2) | No graphical session: SSH, container, CI | `references/launching.md` § Remote machines |
   | `failed` (exit 1) | No opener worked | Give the user `file-url` to paste into Chrome, Edge or Firefox; for a lasting fix, `references/launching.md` |

   Do not retry the script with guessed variations; read the reference instead. `launched` means only that the opener ran. If the user sees no page, go to the reference's troubleshooting table.

2. **Tell the user how to record**, briefly and in their language:
   1. Pick a quality preset (table below; Low is the default). The page remembers the choice for next time.
   2. Optionally tick screen/tab audio and microphone.
   3. Press **Start recording** and choose an entire screen, a window or a tab in the browser's dialog. For sound, tick **Share audio** in that dialog.
   4. Stop with **Stop & finish** or the browser's **Stop sharing** bar. Pause and resume are available.
   5. Check the playback, edit the file name, then **Save as…** (pick a location; Chrome and Edge) or **Download** (the browser's download folder).

3. **If the user wants the file in the project** (to attach to a PR or issue), find the newest download and copy it after they confirm. Default folders: macOS and Linux `~/Downloads`, Windows `%USERPROFILE%\Downloads`. On WSL the browser is the Windows one, so look on the Windows side:

   ```bash
   ls -t "$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")/Downloads"/screen-recording-*.webm | head -1
   ```

## Quality presets

| Preset | Max resolution | fps | Video | Audio | Estimate |
|--------|----------------|-----|-------|-------|----------|
| Low (default) | 1280×720 | 15 | 500 kbps | 64 kbps | ≈ 4 MB/min |
| Standard | 1920×1080 | 30 | 1.5 Mbps | 96 kbps | ≈ 12 MB/min |
| High | 1920×1080 | 30 | 4 Mbps | 128 kbps | ≈ 31 MB/min |
| Maximum | native | 60 | 8 Mbps | 160 kbps | ≈ 61 MB/min |

Estimate = (video + audio kbps) × 60 ÷ 8 ÷ 1000, with audio counted only when it is on. The bitrate is the encoder's target, not a guarantee:

- Mostly still screens (documents, an IDE, slides) come out well below the estimate.
- Full-screen motion (video playback, games) can exceed it. In a Chrome test with full-screen motion, Standard came out about 20% over and Low stayed under.
- High and Maximum work as ceilings: the encoder spends only what the content needs, so they are often far below their estimate.

The page shows the estimate for the current settings, and the real rate (MB/min) while recording.

Choosing for the user:

- **Must fit an upload limit** (chat, issue tracker): divide the limit by the estimate to get the maximum minutes. Prefer Low for anything longer than a few minutes.
- **Small text must stay readable** (code, terminal): Standard or High. Do not go below 1080p for code.
- **Smooth motion** (animation, games): Maximum.
- **Anything else**: *Advanced settings* lets the user set each value. The page explains every setting with guide values, and has a bitrate-to-size table whose rows apply their value on click. Changing any value switches to custom settings.

How the advanced settings interact, for explaining them:

| Setting | Effect on size | Effect on picture | Guide |
|---------|----------------|-------------------|-------|
| Video bitrate | Decides it (1 Mbps ≈ 7.5 MB/min) | Too low blurs or blocks moving parts | 300–500 kbps 720p walkthrough · 1–1.5 Mbps 1080p code · 4 Mbps+ heavy motion |
| Max resolution | Small; still screens shrink when lowered | Lower = cleaner at the same bitrate; higher keeps fine text but needs more bitrate | 720p flow of a walkthrough · 1080p small text |
| Frame rate | Small on still screens, larger on busy ones | Lower = choppier motion, cleaner frames | 5–10 slides · 15 clicks · 30 scrolling · 60 games/video |
| Audio bitrate | Minor (64 kbps ≈ 0.5 MB/min) | — | 48–64 voice · 96–128 with music/effects |
| Codec | None at the same bitrate | Efficiency and CPU load: VP9 balanced (default), VP8 lighter, AV1 most efficient but heaviest | Lower the bitrate when moving to a more efficient codec |

## Limits: do not promise these

- **No compression after recording.** MediaRecorder compresses only while recording, and this page does not re-encode a finished file. Re-encoding is possible with ffmpeg (`ffmpeg -i in.webm -c:v libvpx-vp9 -crf 40 -b:v 0 -c:a copy out.webm`) or, inside a browser, with the WebCodecs API, but neither is part of this skill. Offer ffmpeg only if it is installed.
- **The resolution cap is a request to the browser.** Chrome and Edge apply it; if a browser ignores it, the page shows a warning with the actual size.
- **Browsers:** desktop Chrome, Edge and Firefox. Safari may not record WebM, and phones and tablets have no screen capture. The page detects both and says so.
- **Audio depends on the browser and OS.** Chrome shares tab audio everywhere and entire-screen audio on Windows and ChromeOS. It records no audio for a single window, and Firefox records no screen audio at all. The microphone works everywhere.
- **Secure context only.** The page must load from `file://`, `http://localhost` or `https://`. A plain `http://` LAN address disables screen capture.
- **Claude cannot press the buttons or pick the screen.** The user does both.
- The saved file has its duration written into the WebM header, which MediaRecorder leaves out, so players can show its length and seek. If the page warns that this failed, `ffmpeg -i in.webm -c copy out.webm` repairs the file.

## Explaining setup on another machine

When the user asks how someone else can open the recorder, or the launcher failed, read `references/launching.md` and give the section for that environment. Quick map:

| Environment | One-liner |
|-------------|-----------|
| macOS | `open recorder.html` |
| Linux desktop | `xdg-open recorder.html` |
| Windows (PowerShell) | `Start-Process .\recorder.html` |
| WSL | `"$BROWSER" "$(wslpath -w recorder.html)"` or `explorer.exe "$(wslpath -w recorder.html)"` |
| SSH, Dev Container, Codespaces | Copy the file to the local machine, or serve it on localhost through port forwarding |

The page is a single self-contained file, so the simplest way to share it is to send `recorder.html` itself: double-clicking it opens it in the default browser.
