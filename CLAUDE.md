# CLAUDE.md

Claude Code 向けの個人用プラグインマーケットプレイス。各プラグインは `plugins/<name>/` 以下に置き、ルートの `.claude-plugin/marketplace.json` がそれらすべてを登録する。

## ブランチ運用

- **`main` に直接コミットしない。** 変更を加える前に必ずブランチを切る。
- ブランチは `main`、`feat/<topic>`、`fix/<topic>` の 3 種類のみ。新機能は `feat/`、バグ修正は `fix/` に置く。
- 作業は PR を通じて `main` に取り込み、既定は **squash merge**。マージ後はブランチを削除する。
- squash したコミットメッセージがそのまま `main` の履歴になるため、PR タイトルは履歴のエントリとして書く。英語・命令形で、末尾に `(#<PR番号>)` を付ける。例: `Add statusline-pack: a configurable status line plugin (#8)`。

## 構成

| パス | 役割 |
|------|------|
| `plugins/<name>/.claude-plugin/plugin.json` | プラグインのマニフェスト（name / version / description / author / license） |
| `plugins/<name>/commands/*.md` | スラッシュコマンド。`/<plugin>:<command>` で呼び出す |
| `plugins/<name>/skills/<name>/SKILL.md` | 自動起動スキル |
| `plugins/<name>/agents/*.md` | サブエージェント定義 |
| `plugins/<name>/output-styles/*.md` | 出力スタイル |
| `.claude-plugin/marketplace.json` | レジストリ。新しいプラグインは必ずここにも追加する |
| `tasks/` | impl-flow の作業ファイル。git 管理外で、コミットしない |

## プラグインの追加・変更

1. `plugins/<name>/` を作成し、`.claude-plugin/plugin.json` を置く（`author` は `Teruyoshi Ogawa`、`license` は `MIT`、初回リリースは `0.1.0`）。
2. コマンド / スキル / エージェント / 出力スタイルのファイル本体を追加する。
3. `.claude-plugin/marketplace.json` にエントリを追加する（`name`、`source`、`description`、必要に応じて `category` / `tags`）。
4. `README.md` の「収録プラグイン」表を更新する。
5. 機能変更や破壊的変更のたびに `plugin.json` の `version` を上げる。

`plugin.json`、`marketplace.json`、README の表、ディスク上の実ファイルの 4 つを常に同期させる。

## 検証

- コミット前に `claude plugin validate .` を実行する。CI（`.github/workflows/validate-plugins.yml`）も `.claude-plugin/**` と `plugins/**` の変更時に同じチェックを実行する。
- プラグインをローカルで試すには `/plugin marketplace add .` を実行してから `/reload-plugins` する。

## 記述スタイル

- プラグインのドキュメント、説明文（`plugin.json` / `marketplace.json` の description）、コマンド・スキル・エージェントの本文、README は日本語で書く。
- 自動起動スキルの `description` は起動判定に使われるため、日本語と英語の両方のトリガー語を併記する。
- `name`、`tags`、構造化ヘッダーのキーなど、機械が読む識別子は英語のまま変えない。
- コミットメッセージと PR タイトルは英語で書く（上記「ブランチ運用」を参照）。
- ユーザーとの会話は日本語で行う。
