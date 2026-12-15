# 録画ページの開き方

環境ごとの `assets/recorder.html` の開き方、録画の保存先、うまくいかないときの対処をまとめる。ユーザーには該当する節だけを、ユーザーの言語で説明する。ファイル全体を貼り付けない。

## 目次

1. 動作要件
2. 起動スクリプト
3. macOS
4. Linux デスクトップ
5. Windows
6. WSL
7. リモートマシン（SSH、Dev Containers、Codespaces、Docker）
8. 録画の保存先
9. トラブルシューティング

## 1. 動作要件

| 項目 | 要件 |
|------|------|
| ブラウザ | デスクトップ版の Chrome・Edge・Firefox（最近のバージョンならどれでもよい）。Safari は WebM で録画できない場合があり、スマートフォンとタブレットは画面をキャプチャできない |
| ページの読み込み方 | 安全なコンテキストであること。`file://`（ファイルを直接開く）、`http://localhost` / `http://127.0.0.1`、`https://` のいずれか。`http://<LAN の IP>` ではブラウザが `getDisplayMedia` を無効にし、ページがその旨を表示する |
| ブラウザを動かす場所 | 録画したい画面があるマシン。リモートホスト上のブラウザが録画するのはリモートの画面であり、ユーザーの画面ではない |
| ネットワーク | 不要。ページは何も読み込まず、何もアップロードしない |

## 2. 起動スクリプト

```bash
bash ${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/scripts/open-recorder.sh          # ページを開く
bash ${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/scripts/open-recorder.sh --print  # 開かずに場所だけ表示する
```

試す順番:

```
$BROWSER あり？ ──yes──▶ ":" 区切りの各エントリを順に試す（"%s" を対象パスに置換、なければ末尾に追加）
     │ なし / すべて失敗
     ▼
macOS ─▶ open
WSL   ─▶ wslview ─▶ explorer.exe ─▶ cmd.exe /c start
Win   ─▶ explorer.exe ─▶ cmd.exe /c start          （Git Bash。Windows 版 Claude Code が使うシェル）
Linux ─▶ $DISPLAY / $WAYLAND_DISPLAY がない？ ─▶ status: no-display（終了コード 2）
      ─▶ xdg-open ─▶ gio open ─▶ sensible-browser ─▶ x-www-browser
```

WSL では、スクリプトは起動コマンドに **Windows 形式** のパス（`\\wsl.localhost\<distro>\...`）を渡す。WSL の `$BROWSER` は通常 Windows 側のプログラムに転送する仕組みで、Linux 形式のパスを読めないためである。`$BROWSER` が WSLg 上で動く Linux 版ブラウザなら、`SCREEN_RECORDER_PATH_STYLE=linux` を設定する。ただし WSLg のブラウザからは Linux のウィンドウしか見えないので、デスクトップを録画するなら Windows 側のブラウザのほうが適している。

## 3. macOS

```bash
open recorder.html                          # 既定のブラウザ
open -a "Google Chrome" recorder.html       # ブラウザを指定する
```

初回の録画時に、ブラウザに対する **システム設定 → プライバシーとセキュリティ → 画面収録** の許可を求められる（項目名は macOS のバージョンによって少し異なる）。許可したあとはブラウザの再起動が必要。

## 4. Linux デスクトップ

```bash
xdg-open recorder.html
# または: "$BROWSER" recorder.html / google-chrome recorder.html / firefox recorder.html
```

Wayland では画面キャプチャが xdg-desktop-portal を経由し、ポータル独自の選択画面が出る。選択画面が出ない場合は、デスクトップ環境に合ったポータルのパッケージ（`xdg-desktop-portal-gnome`、`-kde`、`-wlr`）をインストールする。

## 5. Windows

| シェル | コマンド |
|--------|----------|
| PowerShell | `Start-Process .\recorder.html` |
| cmd | `start "" recorder.html` |
| Git Bash | `start recorder.html` または `explorer.exe "$(cygpath -w recorder.html)"` |
| エクスプローラー | `recorder.html` をダブルクリック |

Windows が「このファイルを開く方法を選んでください」と聞いてきたら、Chrome か Edge を選ぶ。

## 6. WSL

ブラウザは Windows 上で動き、ファイルは Linux のファイルシステムにある。Windows のブラウザは `\\wsl.localhost\<distro>\...` のパスでファイルに届く（`wslpath -w` でパスを変換できる）。

**`$BROWSER` が Windows への橋渡しになっている場合**（起動スクリプトの通常のケース）:

```bash
"$BROWSER" "$(wslpath -w recorder.html)"
```

橋渡しを用意するには、次のどちらかを使う。

```bash
# 方法 A: wslu を使う
sudo apt install wslu
echo 'export BROWSER=wslview' >> ~/.bashrc

# 方法 B: 対象を Windows の既定のブラウザに渡す 2 行のスクリプト
mkdir -p ~/.local/bin
printf '#!/bin/sh\nrundll32.exe url.dll,FileProtocolHandler "$1"\n' > ~/.local/bin/winbrowser
chmod +x ~/.local/bin/winbrowser
echo 'export BROWSER=$HOME/.local/bin/winbrowser' >> ~/.bashrc
```

方法 B には Windows 形式のパス（`wslpath -w`）が必要。`wslview` はどちらの形式のパスも受け付ける。

**`$BROWSER` がない場合:**

```bash
wslview recorder.html                               # wslu がインストールされていれば
explorer.exe "$(wslpath -w recorder.html)"          # 常に使える。成功しても終了コード 1 を返す
cmd.exe /c start "" "$(wslpath -w recorder.html)"
```

会社のポリシーで `\\wsl.localhost` のパスが禁止されている場合は、ファイルを Windows 側にコピーし、そのコピーを開く。

```bash
win_home="$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")"
cp recorder.html "$win_home/Downloads/" && explorer.exe "$(wslpath -w "$win_home/Downloads/recorder.html")"
```

## 7. リモートマシン（SSH、Dev Containers、Codespaces、Docker）

Claude Code はリモートホストで動いているが、録画したい画面はユーザーのローカルマシンにある。ページは **ローカル** のブラウザで開く必要がある。

**方法 A: ファイルをコピーする（いちばん簡単）。** ページは自己完結した 1 ファイルである。

```bash
scp user@host:<plugin-root>/skills/screen-recorder/assets/recorder.html .   # その後ローカルで開く
```

VS Code のリモート開発（SSH、Dev Containers、Codespaces）では、エクスプローラーでファイルを右クリックして **ダウンロード...** を選ぶ。

**方法 B: ポートフォワーディング経由で localhost から配信する。** `localhost` は安全なコンテキストとして扱われる。

```bash
# リモートホスト側
python3 -m http.server 8765 --bind 127.0.0.1 --directory "${CLAUDE_PLUGIN_ROOT}/skills/screen-recorder/assets"

# ローカルマシン側（VS Code / Codespaces はポートを自動で転送するので不要）
ssh -N -L 8765:127.0.0.1:8765 user@host
```

そのうえでローカルで `http://localhost:8765/recorder.html` を開く。Codespaces が転送した URL（`https://…app.github.dev`）も https なので使える。使い終わったらサーバーを止める。`http://<ホストの IP>:8765` では絶対に開かない。安全なコンテキストではないため、画面キャプチャが使えない。

どちらの方法でも、録画はローカルマシンに保存される。リモートホストで必要なら、アップロードする（`scp`、VS Code へのドラッグ＆ドロップ）。

## 8. 録画の保存先

| ボタン | 保存先 |
|--------|--------|
| **保存先を選んで保存**（Save as…。Chrome、Edge） | 保存ダイアログでユーザーが選んだ場所 |
| **ダウンロード**（Download） | ブラウザのダウンロードフォルダ |

既定のダウンロードフォルダ:

| 環境 | フォルダ |
|------|----------|
| macOS / Linux | `~/Downloads` |
| Windows | `%USERPROFILE%\Downloads` |
| WSL（Windows のブラウザ） | `/mnt/c/Users/<Windows のユーザー名>/Downloads`。`wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null \| tr -d '\r')"` で求められる |
| リモート環境 | ローカルマシンのダウンロードフォルダ（リモートホストではない） |

ファイル名の既定は `screen-recording-YYYYMMDD-HHMMSS.webm`。

## 9. トラブルシューティング

| 症状 | 原因 | 対処 |
|------|------|------|
| 安全なコンテキストが必要だとページに表示される | `http://<IP>` から読み込んだ | ファイルを直接開くか、`http://localhost` / https を使う |
| 画面キャプチャに対応していないとページに表示される | スマートフォン、タブレット、非常に古いブラウザ | デスクトップ版の Chrome・Edge・Firefox を使う |
| WebM で録画できないとページに表示される | Safari | Chrome・Edge・Firefox を使う |
| WSL で何も開かない | `$BROWSER` に Linux 形式のパスが渡った、または橋渡しがない | `open-recorder.sh --print` を実行して `target` を `explorer.exe` に渡す。橋渡しを用意する（6 節） |
| Windows が「このファイルを開く方法を選んでください」と聞いてくる | `.html` の既定のアプリがない | Chrome か Edge を選ぶ |
| `\\wsl.localhost` のパスが拒否される | ポリシー、または古い WSL（`\\wsl$\...`） | ファイルを Windows 側にコピーする（6 節） |
| `status: no-display` | GUI のない SSH・コンテナ・CI のシェル | 7 節 |
| 録画に音が入っていない | **音声を共有** にチェックしていない、または単一ウィンドウを共有した（Chrome はウィンドウの音声を録れない） | チェックを入れる。タブか、Windows なら画面全体を共有する |
| macOS で画面が真っ黒、または選択画面に項目がない | 画面収録の許可がない | システム設定 → プライバシーとセキュリティ → 画面収録 で許可し、ブラウザを再起動する |
| ファイルが目安より大きい | 画面の動きが激しい | プリセットかカスタムのビットレートを下げる。録画中は **ペース** を見る |
| 60 fps で映像がカクつく | VP9 のエンコードで CPU が追いつかない | 30 fps にするか、VP8 コーデックを使う |
| プレーヤーで長さが出ない・シークできない | 再生時間の書き込みが行われなかった（ページが警告を出している） | `ffmpeg -i in.webm -c copy out.webm` |
| 録画が勝手に止まった | 共有していたタブやウィンドウが閉じられた、または **共有を停止** が押された | 想定どおりの動作。それまでに録画した分は残っている |
