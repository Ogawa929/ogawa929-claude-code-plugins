# statusline-pack

設定可能な Claude Code のステータスラインです。モデル名、作業ディレクトリ、git ブランチ、コンテキスト使用量バー、コスト、セッション時間などを 1 行で表示します。Claude Code のプラグインは自身の `settings.json` で `statusLine` を提供できないため、このプラグインは代わりに、レンダラーをユーザー設定にコピーして `~/.claude/settings.json` からそれを参照させるセットアップコマンドを提供します。

## インストール / 使い方

```
/plugin install statusline-pack@ogawa929
/statusline-pack:setup
/statusline-pack:restore
```

`/statusline-pack:setup` は、引数でプリセットを直接指定しない限り（例: `/statusline-pack:setup full`）、レイアウトプリセットを選ぶよう尋ねます。`/statusline-pack:restore` は、セットアップ実行前に `settings.json` にあった `statusLine` の値を元に戻します。

## プリセット

3 つのプリセットはいずれも 1 行で、それぞれが 1 つ上のプリセットを拡張したものです。

| プリセット | セグメント | 必要な幅 |
| --- | --- | --- |
| `minimal` | `model`, `dir`, `git`, `context` | 約 45 桁 |
| `standard` | …に加えて `cost`, `duration`, `effort` | 約 70 桁 |
| `full` | …に加えて `lines`, `ratelimit`, `thinking`, `style` | 約 115 桁 |

（短いプロジェクト名とブランチ名で計測した値です。ディレクトリ名やブランチ名が長いとこれより広くなります。）

`standard` の出力例:

```
[Opus] | 📁 my-app | 🌿 main | ▓▓▓░░░░░░░ 31% | $0.42 | 12m | ⚡high
```

**行内の並び順は優先順位です。** ターミナルの幅が行に必要な幅より狭い場合、末尾からセグメントが削られる（後述の「注意事項」にある `COLUMNS` の項を参照）ため、ウィンドウを狭めるにつれて `full` は `standard`、さらに `minimal` へと縮退します。常に見たいものを先頭に置いてください。したがって 80 桁のターミナルで `full` を選んでも無駄にはなりません。ウィンドウを広げたときにだけ末尾が表示されるというだけです。

## 設定

セグメントと表示オプションは `~/.claude/statusline-pack.json` にあります。

```json
{
  "lines": [
    ["model", "dir", "git", "context", "cost", "duration", "effort"]
  ],
  "color": true,
  "emoji": true
}
```

- `lines`: 出力 1 行につき 1 つの配列。プリセットは 1 行ですが、複数行にも対応しています。行内のセグメントは ` | ` で連結されます。表示する値がないセグメントは区切り文字ごと消え、すべてのセグメントが消えた行は出力されません。
- `color`: `false` にすると ANSI エスケープコードを完全に無効にします。
- `emoji`: `false` にすると絵文字を ASCII のラベルに置き換えます。コンテキストバーも `▓░` から `#.` に切り替わります。
- 手での編集は**次回のステータスライン更新**から反映されます。セットアップの再実行や Claude Code の再起動は不要です。
- `/statusline-pack:setup` を再実行すると、新たに選んだプリセットでこのファイルが上書きされ、手での編集は失われます。

## セグメント

| ID | 例 | 取得元フィールド | 備考 |
| --- | --- | --- | --- |
| `model` | `[Opus]` | `model.display_name` | |
| `dir` | `📁 my-app` | `workspace.current_dir` | ベース名のみ |
| `git` | `🌿 main` | `git branch --show-current` | git リポジトリ外では非表示 |
| `repo` | `ogawa929/plugins` | `workspace.repo.owner` / `.name` | どのプリセットにも含まれない |
| `worktree` | `⑂ feature-x` | `workspace.git_worktree`、なければ `worktree.name` | どのプリセットにも含まれない |
| `context` | `▓▓▓░░░░░░░ 31%` | `context_window.used_percentage` | 60% で太字、80% で赤。不明な間は `--%` |
| `cost` | `$0.42` | `cost.total_cost_usd` | クライアント側の推定値 |
| `duration` | `12m` | `cost.total_duration_ms` | |
| `lines` | `+156/-23` | `cost.total_lines_added` / `_removed` | |
| `effort` | `⚡high` | `effort.level` | effort レベルのないモデルでは表示されない |
| `thinking` | `🧠 on` | `thinking.enabled` | |
| `fast` | `🚀fast` | `fast_mode` | 有効時のみ表示。どのプリセットにも含まれない |
| `style` | `✨ Concise` | `output_style.name` | `default` スタイルでは非表示 |
| `vim` | `NORMAL` | `vim.mode` | どのプリセットにも含まれない |
| `pr` | `🔗#42 pending` | `pr.number` / `pr.review_state` | どのプリセットにも含まれない |
| `ratelimit` | `5h 24% / 7d 41%` | `rate_limits.five_hour` / `.seven_day` | 60% で黄、80% で赤 |

## `~/.claude` に書き込まれるファイル

| パス | 用途 |
| --- | --- |
| `~/.claude/statusline-pack.py` | ステータスラインのスクリプト本体。`settings.json` はこのコピーを参照する |
| `~/.claude/statusline-pack.json` | 表示設定。手で編集するのはこのファイル |
| `~/.claude/statusline-pack.backup.json` | 以前の `statusLine`。最初の適用前に保存される |

`/statusline-pack:setup` が `settings.json` に書き込むのは `statusLine` キーだけで、それ以外のキーには一切触れません。

## 注意事項

- **プラグインをアップグレードしても、インストール済みのステータスラインは自動では更新されません。** 実際に動いているコピーは `~/.claude/` 以下にあるため、プラグインの更新後は `/statusline-pack:setup` を再実行して更新してください。
- `cost.total_cost_usd` はクライアント側の推定値で、実際の請求額と一致しない場合があります。`/clear` でリセットされます。
- `rate_limits` は Claude.ai の Pro/Max プランでのみ、しかもセッションの最初の API 応答以降にしか Claude Code に送られないため、`full` プリセットでも `ratelimit` セグメントが表示されないことがあります。
- ターミナル幅に応じた切り詰めは環境変数 `COLUMNS` に依存し、Claude Code v2.1.153 以降でのみ機能します。それより古いバージョンでは行は切り詰められません。
- 対応プラットフォームは macOS、Linux、WSL です。Windows は未検証です。Windows では Claude Code が Git Bash / PowerShell 経由でステータスラインのスクリプトを実行しますが、shebang とパスの扱いは確認していません。
- デバッグ時は、環境変数 `STATUSLINE_PACK_CONFIG` で別の設定ファイルを指定できます。レンダラーをローカルでプレビューするには次を実行します。
  ```
  sed "s|{CWD}|$PWD|g" scripts/samples/01-full.json | python3 scripts/statusline.py
  ```

## ライセンス

MIT
