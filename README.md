# ogawa929-claude-code-plugins

このリポジトリは [Claude Code](https://docs.anthropic.com/claude/code) 向けの個人用プラグインマーケットプレイスです。エディタ上で Claude の機能を拡張する再利用可能なスキルを厳選して収録しています。各プラグインは `plugins/` ディレクトリ以下に独自の `plugin.json` マニフェストと 1 つ以上のスキルファイルを持ち、トップレベルの `.claude-plugin/marketplace.json` がそれらを登録することで、Claude が名前でプラグインを見つけてインストールできるようになります。

## インストール

このマーケットプレイスを Claude Code に追加し、名前空間付きの名前で任意のプラグインをインストールします。

```
/plugin marketplace add Ogawa929/ogawa929-claude-code-plugins
/plugin install impl-flow@ogawa929
```

プラグインのスキルはプラグイン名で名前空間が分かれているため、上記でインストールしたプラグインは次のようなコマンドを提供します。

```
/impl-flow:spec
```

## 収録プラグイン

| 名前 | 説明 |
|------|------|
| `impl-flow` | ヒアリングを通じてユースケース文書を作成し、独立したエージェントによる敵対的レビューにかけたうえで、機能をコミット単位の実装計画に分解し、各計画で宣言された複雑度に応じたサブエージェントで実行します。`/impl-flow:spec`（設計＋計画）と `/impl-flow:implement` は個別に実行でき、`/impl-flow:all` は全工程を一度に実行します。`/impl-flow:fix` は既存の機能を変更するための軽量な**修正モード**です。新しい文書をヒアリングで一から作るのではなく、報告内容を実装の欠陥・仕様の欠陥・新規要件のいずれかに分類し、既存文書の該当ユースケースを改訂したうえで、3 層の漏れレビュー（ユースケースの整合性、タスクセットの計画に記録されたファイル群、リポジトリ全体）を実施して、部分的な修正で取り残される箇所を洗い出します。生成される計画はどれも、報告された症状で失敗するテストから始まります。 |
| `git-commit` | コミット時にコミット規約を適用する自動起動スキル（スラッシュコマンドなし）。プレフィックス付きの件名（`feat`/`fix`/`docs`/`refactor`/`chore`/`revert`）、末尾に句点を付けない 50 文字以内の体言止めの要約、件名に What・本文に Why、revert しても壊れないコミット粒度を守らせます。メッセージの言語はリポジトリの既存コミットに合わせます。 |
| `statusline-pack` | 設定可能な Claude Code のステータスライン。モデル、ディレクトリ、git ブランチ、コンテキストバー、コストなどを表示します。`/statusline-pack:setup` でプリセットを `~/.claude` にインストールして `settings.json` を設定し、`~/.claude/statusline-pack.json` を編集して表示項目を変え、`/statusline-pack:restore` で以前のステータスラインに戻せます。 |
| `drawio-diagram` | draw.io / diagrams.net ファイル向けの自動起動スキル（スラッシュコマンドなし）。人が読める図にするためのレイアウトルールを適用します。図形・線・ラベルを重ねない、テキストを図形内に収める、分類を色と配置の両方で示す、補足テキストは簡潔にする、キャンバスを内容に合わせて広げる。描画領域が固定されている場合は確認ステップを挟みます。生成した XML の間隔・ラベルの収まり・ページのはみ出し・線の接続点の重複を検査する `scripts/validate_drawio.py` と、ER 図・シーケンス図・状態遷移図・ネットワーク図・クラス図の記法をまとめた `references/diagram-types.md` を同梱しています。 |
| `screen-recorder` | An auto-triggered skill (also `/screen-recorder:screen-recorder`) that opens a self-contained HTML page recording the screen, a window or a browser tab with the browser's Screen Capture API and MediaRecorder, and saves a `.webm` file — nothing is uploaded. MediaRecorder compresses only while recording, so file size is set up front: pick a quality preset (Low by default, Standard, High or Maximum, each a resolution cap, frame rate and bitrate with a size estimate) or custom settings that the page explains with guide values and a bitrate-to-size table, and watch the real rate while recording. The saved file has its duration written into the WebM header so players can seek it. `scripts/open-recorder.sh` opens the page on macOS, Linux, Windows and WSL (using `$BROWSER` when set), and `references/launching.md` explains how to open it elsewhere, including over SSH and in containers. |

## 新しいプラグインの追加

1. **ディレクトリを作成する** – `plugins/` 以下に新しいフォルダを追加します（例: `plugins/my-plugin/`）。
2. **マニフェストを追加する** – そのフォルダ内に、プラグインの名前・バージョン・作者を記述した `.claude-plugin/plugin.json` を作成します。
3. **スキルを追加する** – プラグインディレクトリ内に、コマンド（`commands/*.md`）、スキル（`skills/<name>/SKILL.md`）、エージェント（`agents/*.md`）などのファイルを配置します。
4. **プラグインを登録する** – リポジトリルートの `.claude-plugin/marketplace.json` にエントリを追加し、Claude のマーケットプレイスのインデックスに載るようにします。

## ローカル開発

作業中のプラグインをローカルで検証し、公開せずにそのまま読み込みます。

```
claude plugin validate .
/plugin marketplace add .
/reload-plugins
```

## ライセンス

このプロジェクトは [MIT License](LICENSE) のもとで公開されています。
