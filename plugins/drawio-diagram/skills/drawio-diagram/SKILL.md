---
name: drawio-diagram
description: draw.io / diagrams.net の図を作成・編集するときに使う — `.drawio`、`.drawio.xml`、mxGraph XML のファイル、または draw.io が指定されているか作業形式になっている図の依頼（「構成図を作って」「フロー図を draw.io で」「ER図/シーケンス図/状態遷移図を描いて」「アーキテクチャ図」「この図のレイアウトを直して」"architecture diagram", "flowchart", "update the .drawio"）。人が読める図にするためのレイアウトルールを適用する: 図形・線・ラベルを重ねない、テキストを図形内に収める、分類を色と配置で示す、キャンバスを内容に合わせて広げる。ユーザーが別の形式（Mermaid、PlantUML、Graphviz、SVG、画像）を求めている場合は使わない。
---

# draw.io 図のレイアウト

拡大したり指で線をなぞったりしなくても人が読める図を描くためのレイアウトルール。

ここでのモデルは **階層型のブロック図** を前提とする。箱のノード、ノード間の線、1 本の流れの軸。ER のテーブル、シーケンスのライフライン、循環のあるグラフでは特定のルールが緩和されるので、それらを描く前に `references/diagram-types.md` を読むこと。

## 必須条件

条件 1〜4 は **構造によって** 満たす。draw.io のルーターがどこに線を引くかはあなたには見えないので、確認したと主張してはいけない。

1. 兄弟の図形（同じ `parent`）は、少なくとも一方の軸で 40px 以上離す。入れ子は例外で、コンテナ、背景の矩形、凡例の枠は図形を内包してよく、内包される図形はその枠線から 20px 以上内側に置く。
2. どの線も図形を横切らない。すべての線は確保した通り道を通す（「線」を参照）。
3. 2 本の線が重ならない。すべての線に専用の接続点を割り当て、平行する線の組にはそれぞれ別のウェイポイントのオフセットを与える。
4. すべてのラベルは「テキスト」の計算式で求めたサイズの図形に収まる。線のラベルには不透明な背景を付ける。
5. ノードが 2 つ以上の責務、所有者、環境、フェーズに分かれる場合は、分類を色 **と** 配置の両方で示す。
6. キャンバスをレイアウトに合わせる。キャンバスを広げ、内容を縮めない。
7. ラベルは名詞句で、2 行以内かつ全角 20 文字以内。それより長いテキストは注記に入れる。

ワークフローの手順 6 は条件 1、4、6 と、条件 3 の前提となる接続点を検査する。残りはレイアウトで担保する。

## ジオメトリ

すべての `x`、`y`、`width`、`height` を **10px のグリッド** に揃える。座標は絶対座標だが、コンテナ内では親からの相対座標になる。

| 項目 | 値 |
|------|-------|
| キャンバスの余白 | 40px |
| 既定のノード | 160 × 60（小 120 × 40、ラベルが長い場合 200 × 60） |
| 層間の `gapX` | 80px。ラベル付きの線が通る箇所では **線のラベル幅 + 20 以上** |
| トラック間の `gapY` | 40px |
| グループ / スイムレーン間 | 80px 以上 |
| コンテナの枠線から子までの距離 | 20px 以上 |

流れの向きを 1 つ（左→右 か 上→下）に決め、主要な線はすべてその向きに保つ。各ノードには **層**（流れに沿った、始点からの距離）と **トラック**（流れを横切る方向の位置）を割り当てる。このファイルで *レーン* と言えば、常にスイムレーンを指す。

ノードのサイズはまちまちなので、座標は 1 つのノード幅からではなく累積和から求める。

```
colW[i] = 層 i のノードの最大幅
rowH[j] = トラック j のノードの最大高さ

x[i] = margin + Σ(k<i) (colW[k] + gapX)     層 i のすべてのノードの x は x[i]
y[j] = margin + Σ(k<j) (rowH[k] + gapY)     トラック j のすべてのノードの y は y[j]
```

これにより、どんなノードサイズでも条件 1 が構造的に満たされる。2 つのノードが層 *と* トラックの両方を共有するのはレイアウトの誤りなので、トラックを分ける。

## 線

基本スタイル: `edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;`。

**配線の通り道を確保する。** 層間の `gapX` の帯が、線が曲がる場所になる。隣接しない線や逆向きの線は、通り道かブロックの外周を通し、内部を横切らせない。これが条件 2 を満たす仕組みである。

- **接続点を固定する。** `exitX/exitY/exitDx/exitDy` と `entryX/entryY` を指定し、線が図形の中心ではなく決まった点から出るようにする。左→右なら `exitX=1;exitY=0.5;entryX=0;entryY=0.5`。`Dx/Dy` のピクセルオフセットは通常 `0` だが、draw.io 自身がそうするので、省略せずに出力する。
- **同じ辺を共有する線は扇状に分ける**: `exitY=0.25 / 0.5 / 0.75`。1 つのノード上で 2 本の線が同じ接続点の値を共有するのは欠陥であり、バリデータが指摘する。
- **同じノードの組の間の平行な線**: ウェイポイントを 20px 以上ずらす。
- **逆向きの線**: 一番上のトラックより上か、一番下のトラックより下に明示的なウェイポイントを置き、それが収まるようにキャンバスを広げる。
- **交差** には、飛び越える側の線に `jumpStyle=arc;jumpSize=6;` を付ける。ただし、1 つの層の中で交差が起きるならトラックの順序が間違っているので、並べ替えること。
- **線のラベル**: `labelBackgroundColor=#FFFFFF;`、1〜4 語、角ではなく直線部分に置き、収まるように `gapX` を広げる。あちこちにラベルが必要になるなら、そのレイアウトにはスイムレーンか凡例が必要だということ。

## 図形内のテキスト

常に `whiteSpace=wrap;html=1;` を付ける。付けないと draw.io はラベルを 1 行で描画し、はみ出させてしまう。

`fontSize=12`（既定値）の場合の計算。それ以外では両方を `fontSize / 12` 倍する。

```
lineWidth ≈ (全角文字数 × 12) + (半角文字数 × 7)   ← 最も長い行で計算
width     ≥ lineWidth + 20      (左右それぞれ 10px の余白)
height    ≥ 行数 × 18 + 16
```

最も長い行で測ること。draw.io の折り返しは均等には分割しないので、平均を取ると過小評価になる。

- 1 つの図形に 1 つの考え。補足の文章は余白に置いた注記（`shape=note;size=20;`）に入れる。流れの外に、どの図形からも 40px 以上離し、灰色で小さめにする。
- テキスト要素も図形であり、条件 1 に従う。
- 本質的に複数行になる記法（ER の属性一覧）は条件 7 の対象外。`references/diagram-types.md` を参照。

## 色と配置によるグループ化

分類は **2 回** 示す。配置で目にまとまりを感じさせ、色でそれを裏付ける。1 つのトラック、層、コンテナにつき 1 つの分類を置く。スイムレーンか、破線の背景矩形（`verticalAlign=top`、薄い `fillColor`）にグループのタイトルを付け、隣のグループから 80px 以上離す。

分類は **6 つ以内** に抑え、色だけに情報を担わせないこと。タイトル、配置、形状でも示し、グレースケールや色覚多様性のある読み手にも伝わるようにする。ラベルに書かれていない意味を色が持つ場合は凡例を加える。

| 枠 | スタイル | 用途 |
|------|-------|-----|
| 1 | `fillColor=#dae8fc;strokeColor=#6c8ebf` | 主要（青） |
| 2 | `fillColor=#d5e8d4;strokeColor=#82b366` | 2 番目（緑） |
| 3 | `fillColor=#ffe6cc;strokeColor=#d79b00` | 3 番目（オレンジ） |
| 4 | `fillColor=#e1d5e7;strokeColor=#9673a6` | 4 番目（紫） |
| 5 | `fillColor=#f8cecc;strokeColor=#b85450` | エラー / 警告専用（赤） |
| 6 | `fillColor=#f5f5f5;strokeColor=#666666` | 中立 / 外部 |

## キャンバスのサイズ

draw.io はページからはみ出した内容を **切り取らない**。はみ出した部分を黙って追加ページに並べ、警告なしに図を 2 つに分断してしまう。

先にレイアウトし、それからページをレイアウトに合わせる。`<mxGraphModel>` の `pageWidth` / `pageHeight` を設定するか、無制限のキャンバスにするなら `page="0"` を指定し、外側を回るウェイポイントも含めたすべての周りに 40px の余白を取る。ページに収めるために図形、フォント、間隔を縮めてはいけない。

**ユーザーが描画領域を固定している場合**（ページサイズ、スライド、既存ファイルのキャンバス）で、最小の間隔でも内容が収まらないときは、**止まって確認する**。必要なサイズを示したうえで、(1) 広げる / 横向きにする、(2) 複数ページや部分図に分割する、(3) グループを 1 つのノードにまとめて詳細を削る、を提示する。ページから黙ってはみ出させたり、ユーザーが指定したキャンバスのサイズを変えたりしてはいけない。

## 既存ファイルの扱い

`.drawio` ファイルは **圧縮されている** ことが多い。`<diagram>` が `<mxGraphModel>` ではなく base64 の塊を持っていれば、それは deflate-raw + base64 + URI エンコードされている。編集前にデコードし、書き戻すときはプレーンな XML にする。draw.io は非圧縮のファイルも問題なく読める。

```bash
python3 -c "import base64,zlib,urllib.parse,sys;print(urllib.parse.unquote(zlib.decompress(base64.b64decode(sys.argv[1]),-15).decode()))" '<blob>'
```

既存の `mxCell` の id（線は id でノードを参照する）と `<diagram id=... name=...>` を保ち、他のページには手を付けず、現在の `pageWidth`/`pageHeight` を読み取る。それが、上のルールが適用される固定の描画領域になる。

## ワークフロー

0. **既存ファイルか？** 読み込み、必要なら展開し、id とページサイズを記録する。
1. **収集する** ノード、線、各ノードの分類。単純なブロック図でなければ、ここで `references/diagram-types.md` を読む。
2. **割り当てる** 流れの向き、続いて各ノードの層とトラック。
3. **計算する** `colW`/`rowH` と累積座標。ノード表（`id, label, x, y, w, h, category, parent`）を書き出す。
4. **線の接続点と通り道を割り当てる** — 共有する辺は扇状に分け、逆向きの線と隣接しない線のウェイポイントを決める。
5. **XML を出力する**: コンテナ、ノード、線の順（重なり順のため）。
6. **バリデータを実行し**、通るまで座標を直す。
   ```bash
   python3 ${CLAUDE_PLUGIN_ROOT}/skills/drawio-diagram/scripts/validate_drawio.py <file.drawio>
   ```
7. **報告する** 図が何を示しているかを 1〜2 文で。加えて、バリデータが検査できなかったこと。

## 例

2 つのグループに分かれた 2 つの層、扇状に分けた順方向の線の組、ブロックの上を回る逆向きの線。

```xml
<mxfile host="app.diagrams.net">
  <diagram id="flow-1" name="Flow">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" page="1"
                  pageWidth="1100" pageHeight="850" math="0" shadow="0">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>

        <!-- コンテナを先に: 内容の背後に描画される -->
        <mxCell id="g1" value="Frontend" style="rounded=0;whiteSpace=wrap;html=1;fillColor=#dae8fc;strokeColor=#6c8ebf;dashed=1;opacity=30;verticalAlign=top;fontStyle=1" vertex="1" parent="1">
          <mxGeometry x="40" y="60" width="240" height="260" as="geometry"/>
        </mxCell>
        <mxCell id="g2" value="Backend" style="rounded=0;whiteSpace=wrap;html=1;fillColor=#d5e8d4;strokeColor=#82b366;dashed=1;opacity=30;verticalAlign=top;fontStyle=1" vertex="1" parent="1">
          <mxGeometry x="360" y="60" width="240" height="260" as="geometry"/>
        </mxCell>

        <!-- 層 0 トラック 0 -->
        <mxCell id="n1" value="ログイン画面" style="rounded=0;whiteSpace=wrap;html=1;fillColor=#dae8fc;strokeColor=#6c8ebf" vertex="1" parent="1">
          <mxGeometry x="80" y="120" width="160" height="60" as="geometry"/>
        </mxCell>
        <!-- 層 1 トラック 0 : x = 80 + 160 + gapX(160、ラベルのため広げた値) -->
        <mxCell id="n2" value="認証API" style="rounded=0;whiteSpace=wrap;html=1;fillColor=#d5e8d4;strokeColor=#82b366" vertex="1" parent="1">
          <mxGeometry x="400" y="120" width="160" height="60" as="geometry"/>
        </mxCell>
        <!-- 層 1 トラック 1 : y = 120 + 60 + gapY(40) -->
        <mxCell id="n3" value="セッション発行" style="rounded=0;whiteSpace=wrap;html=1;fillColor=#d5e8d4;strokeColor=#82b366" vertex="1" parent="1">
          <mxGeometry x="400" y="220" width="160" height="60" as="geometry"/>
        </mxCell>

        <mxCell id="e1" value="POST /login" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;exitX=1;exitY=0.5;exitDx=0;exitDy=0;entryX=0;entryY=0.5;entryDx=0;entryDy=0;labelBackgroundColor=#FFFFFF;" edge="1" parent="1" source="n1" target="n2">
          <mxGeometry relative="1" as="geometry"/>
        </mxCell>
        <!-- n1 から出る 2 本目の線: exitY を変え、同じ接続点は使わない -->
        <mxCell id="e2" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;exitX=1;exitY=0.75;exitDx=0;exitDy=0;entryX=0;entryY=0.5;entryDx=0;entryDy=0;" edge="1" parent="1" source="n1" target="n3">
          <mxGeometry relative="1" as="geometry"/>
        </mxCell>
        <!-- 逆向きの線: ウェイポイントはブロック全体の上、余白の内側 -->
        <mxCell id="e3" value="expired" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;exitX=0.5;exitY=0;exitDx=0;exitDy=0;entryX=0.5;entryY=0;entryDx=0;entryDy=0;labelBackgroundColor=#FFFFFF;jumpStyle=arc;jumpSize=6;" edge="1" parent="1" source="n3" target="n1">
          <mxGeometry relative="1" as="geometry">
            <Array as="points">
              <mxPoint x="480" y="20"/>
              <mxPoint x="160" y="20"/>
            </Array>
          </mxGeometry>
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

## アンチパターン

- ノードを同じ座標に積み重ね、draw.io がうまく並べてくれると期待する。読み込み時の自動レイアウトはない。
- `whiteSpace=wrap;html=1;` を省略し、ラベルが枠からはみ出る理由が分からなくなる。
- 線を既定の中心どうしのルーティングに任せ、5 本の線が 1 点に集まる。
- 既存ファイルの編集中に id を振り直し、すべての線を外してしまう。
- 箱の中に文章を書く: `ユーザーがログインボタンを押すと認証APIにリクエストを送信する` は注記に入れ、箱には `ログイン画面` と書く。
- バリデータを実行せずに「重なりなし、確認済み」と報告する。描画されたルーティングはあなたには見えない。
