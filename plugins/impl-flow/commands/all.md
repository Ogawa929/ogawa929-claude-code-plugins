---
description: impl-flow の全工程（design -> plan -> implement）を 1 回の呼び出しで実行する。計画の作成後、実装開始前に 1 度だけ確認を挟む
argument-hint: [実装したい内容の概要]
model: opus
effort: xhigh
disable-model-invocation: true
---

# impl-flow: all

次の 3 つのファイルを、この順番どおりに最後まで読み、書かれていることをすべて実行してください。どの手順も要約・省略・近道をしてはいけません。`design.md` と `plan.md` は内部用の指示ファイルであり、単独のコマンドではありません。3 つを順に実行し、最初のファイルに `$ARGUMENTS` を渡してください。

1. `${CLAUDE_SKILL_DIR}/design.md`
2. `${CLAUDE_SKILL_DIR}/plan.md`
3. `${CLAUDE_SKILL_DIR}/implement.md`

個別に実行する場合との違いはただ 1 点です。ファイル 2（計画フェーズ）をすべて終えた後、ファイル 3（実装フェーズ）を始める前に、いったん止まって AskUserQuestion を **ちょうど 1 回** 使い、次のどちらにするかをユーザーに尋ねてください。

- このまま実装フェーズに進む
- ここで止める。計画（タスクセットディレクトリの `before/` に保存済み）を先にレビュー・修正・共有し、実装は後から（このセッションでも新しいセッションでも）`/impl-flow:implement {タスクセットディレクトリ}` で開始する

ユーザーが止めることを選んだら、ここで終了します。進むことを選んだ場合にだけ、ファイル 3 の指示に進んでください。

`${CLAUDE_SKILL_DIR}/design.md`（または他の 2 つ）が読めない場合は、記憶からワークフローを即興で組み立てようとせず、止まってその旨をはっきり報告してください。このコマンドには、これら 3 つのファイルに書かれていること以外のロジックはありません。

effort についての注記: このコマンドの frontmatter は呼び出し全体に `xhigh` を設定します。frontmatter の effort レベルはそのターンの終わりまで適用されるため、リーダーを `medium` に下げる単独の `/impl-flow:implement` とは異なり、ここでは実装フェーズも `xhigh` で指揮されます。影響するのはリーダー自身のオーケストレーションだけで、コード変更は引き続き各計画の `complexity` で選ばれた effort で実行されます。実装サブエージェントの frontmatter の `effort` がセッションのレベルより優先されるためです。安価なリーダーにしたい場合は、`/impl-flow:spec` と `/impl-flow:implement` を別々に呼び出してください。
