---
description: /statusline-pack:setup を取り消し、以前のステータスラインを ~/.claude/settings.json に戻します。statusline-pack が一度も適用されていなければ何もしません。
disable-model-invocation: true
---

# statusline-pack: restore

プラグインの `restore.py` スクリプトを実行して statusline-pack による `~/.claude/settings.json` への変更を取り消し、その結果を報告します。以下の手順を順番に実行してください。

## 1. スクリプトを実行する

引数なしで、次をそのまま実行します。

```
python3 "${CLAUDE_PLUGIN_ROOT}/scripts/restore.py"
```

**`~/.claude/settings.json` を Edit や Write ツールで自分で編集してはいけません。** 書式や変更対象外のキーを実行のたびに安定させるため、このファイルの読み書きはすべてこのスクリプトの役割です。

スクリプトが 0 以外の終了コードで終わった場合は、その stderr 出力をそのままユーザーに示し、そこで止めてください。手動での復旧や、手でファイルを編集するやり方に切り替えることはしないでください。

## 2. 結果を報告する

スクリプトの stdout を読み、次の 3 つの結果のどれが起きたかを報告します。

- 以前の `statusLine` 設定が元に戻された
- `statusLine` キーが完全に削除された（statusline-pack の適用前にはステータスラインが設定されていなかった）
- statusline-pack は現在適用されていなかったため、`settings.json` は変更されなかった。この場合は、スクリプトの出力に示された現在の `statusLine` 設定（あれば）も報告する

## 3. 締めくくり

ステータスラインが元に戻された、または削除された場合（上記の 1 つ目か 2 つ目の結果）は、`~/.claude/statusline-pack.py` と `~/.claude/statusline-pack.json` は削除されずに残っているため、`/statusline-pack:setup` でいつでも以前のカスタマイズを失わずに statusline-pack を再適用できることをユーザーに伝えてください。
