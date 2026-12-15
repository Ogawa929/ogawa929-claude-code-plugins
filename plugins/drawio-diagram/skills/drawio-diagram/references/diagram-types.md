# 記法別のルール

`SKILL.md` のレイアウトモデルは階層型のブロック図を前提としている。箱のノード、ノード間の線、1 本の流れの軸。以下の記法はこの前提を崩す。各項目では、レイアウトの軸、どの必須条件が緩和されるか、使うべき draw.io のスタイルを示す。ここに挙げていないことはすべて引き続き適用される。特に、10px のグリッド、色＋配置によるグループ化、キャンバスのサイズ調整、簡潔なテキストである。

## ER 図

**レイアウトの軸** — 依存の向きに沿った 1 本の軸。参照される（親）テーブルを左に、参照する（子）テーブルを右に置く。中間テーブルは、結び付ける 2 つのテーブルの間に置く。トラックの順序: 外部キーを共有するテーブルを隣り合わせにし、リレーションの線を短く保つ。

**緩和されるもの**
- *条件 1（40px の間隔）* はテーブル内の属性行には適用しない。属性行は設計上、間隔 0 で積み重なる。テーブルどうしの間には引き続き適用する（40px 以上、主題領域の間は 80px 以上）。
- *条件 7（2 行以内）* は属性一覧には適用しない。**テーブル名** は引き続きこれに従う。

**スタイル**

```
table:  swimlane;childLayout=stackLayout;horizontal=1;startSize=30;horizontalStack=0;
        resizeParent=1;resizeParentMax=0;resizeLast=0;collapsible=1;marginBottom=0;
        whiteSpace=wrap;html=1;fillColor=#dae8fc;strokeColor=#6c8ebf;
row:    shape=partialRectangle;top=0;left=0;bottom=0;right=0;align=left;
        verticalAlign=middle;spacingLeft=6;whiteSpace=wrap;html=1;fillColor=none;
```

行の高さは既定で 30。テーブルの高さ = `startSize + 行数 × 30`。行はテーブルのセルの子で、`y` は相対座標、`x=0`、`width` はテーブルの幅。

**リレーションの線** — 鳥の足記法。外部キーの列が重要な場合は、テーブルではなく行のセルに接続する。

| カーディナリティ | スタイルの断片 |
|-------------|----------------|
| 1 : N | `startArrow=ERone;startFill=0;endArrow=ERmany;endFill=0;` |
| 1 : 1 | `startArrow=ERone;startFill=0;endArrow=ERone;endFill=0;` |
| 0..1 : N | `startArrow=ERzeroToOne;startFill=0;endArrow=ERmany;endFill=0;` |
| N : M | `startArrow=ERmany;startFill=0;endArrow=ERmany;endFill=0;` |

古典的な ER のルーティングにするには、`orthogonalEdgeStyle` の代わりに `edgeStyle=entityRelationEdgeStyle;` を付ける。

## シーケンス図

**レイアウトの軸** — 2 本の軸で、これは意図的なもの。**縦 = 時間**、**横 = アクター**。`SKILL.md` の単一軸のルールは適用しない。アクターは上部に等間隔で並べ（メッセージのラベルが収まるよう `gapX` は 120 以上）、メッセージは上から下へ、連続する矢印の間を 40px 以上空けて並べる。

**緩和されるもの**
- *条件 2（どの線も図形を横切らない）* は、メッセージがライフラインを横切ることには適用しない。関係のないライフラインの上をメッセージが通るのは通常の記法である。ただし、メッセージが *活性化バー* や注記を横切ることには **引き続き適用する**。迂回させるか、アクターの間隔を広げる。
- *条件 1* は、ライフラインとそれ自身の活性化バーの間（設計上重なる）や、アクターの頭部とそのライフラインの間には適用しない。

**スタイル**

```
lifeline:    shape=umlLifeline;perimeter=lifelinePerimeter;whiteSpace=wrap;html=1;
             container=1;collapsible=0;recursiveResize=0;outlineConnect=0;size=40;
activation:  html=1;points=[];perimeter=orthogonalPerimeter;fillColor=#ffffff;
             strokeColor=#000000;   (幅 10、ライフラインの子)
message:     html=1;verticalAlign=bottom;endArrow=block;
reply:       html=1;verticalAlign=bottom;endArrow=open;endSize=8;dashed=1;
self-call:   edgeStyle=orthogonalEdgeStyle;html=1;align=left;spacingLeft=4;
             endArrow=block;rounded=0;   + 行きと帰りのウェイポイント、幅 30px
frame:       shape=umlFrame;whiteSpace=wrap;html=1;width=60;height=30;  (alt / loop / opt)
```

ライフラインの `height` は最後のメッセージより下まで届かせる。縦の間隔を詰めるのではなく、ライフラインとページを一緒に伸ばす。

## 状態遷移図 / アクティビティ図

**レイアウトの軸** — 1 本の軸だが、グラフは **循環する** ので、循環上のノードについては `層 = 始点からの距離` が定まらない。次のように近似する。

1. 初期状態から BFS を行い、BFS の深さを層とする。
2. 遷移先の層が遷移元の層以下になる線は **後退辺** である。印を付け、`SKILL.md` の逆向きの線のルールに従ってブロックの外側を回す。
3. 自己遷移は片側でループさせる: `exitX=1;exitY=0.25;entryX=1;entryY=0.75;` とし、図形の 40px 外側に 2 つのウェイポイントを置く。入ってくる線がすでに使っている側でループさせてはいけない。

**スタイル**

```
state:     rounded=1;arcSize=20;whiteSpace=wrap;html=1;
initial:   ellipse;fillColor=#000000;strokeColor=none;   (30 × 30)
final:     ellipse;shape=endState;fillColor=#000000;strokeColor=#000000;  (30 × 30)
decision:  rhombus;whiteSpace=wrap;html=1;   (80 × 80。ラベルは図形ではなく出ていく線に付ける)
```

ガード条件は線の上に `[condition]` として `labelBackgroundColor=#FFFFFF;` を付けて書き、4 語以内に収める。

## ネットワーク図

**レイアウトの軸** — ハブ＆スポークやメッシュのトポロジーには単一の流れの向きがない。使える選択肢は 2 つ。

- **階層型**（推奨。`SKILL.md` のモデルに合うのはこちら）: インターネット → エッジ → コア → アクセス → ホスト。1 つの階層を 1 つのトラックにする。各階層を色＋配置のルールにおける分類として扱う。
- **放射型**: トポロジーが本当にスター型の場合だけ。ハブを中心に置き、スポークを円周上に置く。`x = cx + r·cos θ`、`y = cy + r·sin θ` を 10px のグリッドに揃え、隣り合うスポークの外接矩形の間を 40px 以上空ける（したがって `r ≥ (n × (nodeWidth + 40)) / 2π`）。

**緩和されるもの** — なし。特に条件 2 は引き続き成り立つ。メッシュでは、階層化で取り除けない交差に `jumpStyle=arc` を使う。

**スタイル** — ネットワークのステンシルはアイコンの下に自前のラベルを持つので、図形の幅はテキストの幅ではなく *アイコン* の幅になる。

```
sketch=0;html=1;outlineConnect=0;fontColor=#232F3E;verticalLabelPosition=bottom;
verticalAlign=top;align=center;shape=mxgraph.networks.<name>;fillColor=#666666;
```

よく使う `<name>` の値: `router`、`switch`、`firewall`、`server`、`cloud`、`pc`、`load_balancer`。ラベルは図形の **下** に付くので、ラベルが次の階層に触れないよう `gapY ≥ 60` を確保する。条件 1 においては、そのラベルも図形として扱う。

## クラス図

**レイアウトの軸** — 継承の向きに沿った 1 本の軸。スーパークラスを上に、サブクラスを下に置く（上→下）。コンポジションと関連の線はトラック間を横に通す。

**緩和されるもの** — ER と同じ。属性行とメソッド行は間隔 0 で積み重なり、2 行以内のルールの対象外。クラス名は対象外ではない。

**スタイル** — ER の `swimlane` + `partialRectangle` の組み合わせが使え、属性とメソッドの間に区切り線を入れる。

```
divider row: line;strokeWidth=1;fillColor=none;align=left;verticalAlign=middle;
             spacingTop=-1;spacingLeft=3;spacingRight=3;rotatable=0;labelPosition=right;
             points=[];portConstraint=eastwest;   (高さ 8)
inheritance: endArrow=block;endSize=16;endFill=0;html=1;
composition: endArrow=diamondThin;endFill=1;endSize=14;html=1;
aggregation: endArrow=diamondThin;endFill=0;endSize=14;html=1;
```

## その他

記法がここに挙がっていなければ、描く前に 1 つ問う: **それは 1 本の軸に沿って線でつながれた箱に還元できるか？** できるなら、`SKILL.md` をそのまま使う。できないなら、その記法がどの必須条件を破るか、なぜかを述べ、緩和を提案し、描く前にユーザーに確認する。
