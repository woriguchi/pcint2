# PC-インタープリタ2

SHARPのポケコンPC-1245・PC-1250・PC-1251・PC-1255で動く、ゲーム向けのBASIC風言語のインタープリタです。RAMを18KBに増設したPC-1245のための[増設RAM版](#増設ram版)もあります。プログラムはBASICと同じように行番号を付けて入力し、マシン語のインタープリタが高速に実行します。PiO 1986年8月号の「PC-インタープリタ」(Fan_PC-1251氏作)を設計し直し、実行を速くするとともに、ゲーム向けの命令を加えました。

[![CAVE FLYの画面](videos/fly.gif)](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/fly.bas&run)

**[ブラウザで実行](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/fly.bas&run)** ・ [プログラミングマニュアル](manual.md) ・ [音付きの動画](videos/demo.mp4)

PC-1245版は974バイトで、オリジナル版の976バイトより小さく、計算は約2倍速くなりました。そのうえで、画面全体のスクロール、背景を壊さない重ね描き、当たり判定、キーの同時押し、サブルーチン、得点の計算、数の表示を加えています。

![スクロール、重ね描き、当たり判定の図、ゲームを書きやすくする命令、サイズと速さの比較](images/highlights.png)

- PC-インタープリタのオリジナル版と比べて、代入や計算はPC-1245・1250で約2倍、PC-1251で約3倍、離れた行への`GOTO`は8〜13倍の速さ
- オリジナル版にはなかった、1ドット単位の横スクロール(`LEFT$`・`RIGHT$`)
- 重ね描きと当たり判定(`GRAD`)
- キーの同時押し(`KEY`)
- サブルーチン(`GOSUB`・`RETURN`)
- 変数の値の表示(`PRINT`)と、6桁の得点の計算(`DMS`)

## サンプルプログラム

| ゲーム | 機種 | 操作 | デモ | 動画 | カセット音声 |
|---|---|---|---|---|---|
| [CAVE FLY](pc1251/fly.bas) | PC-1251・1255 | 8と2で上下 | [実行](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/fly.bas&run) | [mp4](videos/fly.mp4) | [wav](pc1251/wav/fly.wav) |
| [UFO SHOT](pc1251/ufo.bas) | PC-1251・1255 | 8と2で上下、ピリオドで発射 | [実行](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/ufo.bas&run) | [mp4](videos/ufo.mp4) | [wav](pc1251/wav/ufo.wav) |
| [STAR LINE](pc1251/star.bas) | PC-1251・1255 | 8と2で上下、ピリオドで発射 | [実行](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/star.bas&run) | | [wav](pc1251/wav/star.wav) |
| [CAVE DRIFT](pc1251/drift.bas) | PC-1251・1255 | 8と2で上下、4と6で左右 | [実行](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/drift.bas&run) | | [wav](pc1251/wav/drift.wav) |
| [JUMP 45](pc1245/jump45.bas) | PC-1245 | 8・2・5・ピリオドで跳ぶ | [実行](https://sc61box.github.io/?model=1245&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1245/jump45.bas&run) | [mp4](videos/jump45.mp4) | [wav](pc1245/wav/jump45.wav) |
| [SQUASH 45](pc1245/squash45.bas) | PC-1245 | 8と2でラケットを上下 | [実行](https://sc61box.github.io/?model=1245&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1245/squash45.bas&run) | [mp4](videos/squash45.mp4) | [wav](pc1245/wav/squash45.wav) |
| [STAR LINE 45](pc1245/star45.bas) | PC-1245 | 8と2で上下、ピリオドで発射 | [実行](https://sc61box.github.io/?model=1245&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1245/star45.bas&run) | | [wav](pc1245/wav/star45.wav) |
| [CAVE LINE 45](pc1245/cave45.bas) | PC-1245 | 8と2で上下 | [実行](https://sc61box.github.io/?model=1245&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1245/cave45.bas&run) | | [wav](pc1245/wav/cave45.wav) |
| [JUMP 50](pc1250/jump50.bas) | PC-1250 | 8・2・5・ピリオドで跳ぶ | [実行](https://sc61box.github.io/?model=1250&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1250/jump50.bas&run) | | [wav](pc1250/wav/jump50.wav) |
| [SQUASH 50](pc1250/squash50.bas) | PC-1250 | 8と2でラケットを上下 | [実行](https://sc61box.github.io/?model=1250&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1250/squash50.bas&run) | | [wav](pc1250/wav/squash50.wav) |
| [CAVE FLY](pc1245x/fly.bas) | PC-1245(増設RAM版) | 8と2で上下 | [実行](https://sc61box.github.io/?model=1245x&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1245x/fly.bas&run) | | [wav](pc1245x/wav/fly.wav) |
| [UFO SHOT](pc1245x/ufo.bas) | PC-1245(増設RAM版) | 8と2で上下、ピリオドで発射 | [実行](https://sc61box.github.io/?model=1245x&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1245x/ufo.bas&run) | | [wav](pc1245x/wav/ufo.wav) |

「実行」のリンクは、ブラウザ版の[sc61box](https://sc61box.github.io/)でゲームをすぐに始めます。sc61boxに残っている前回のプログラムは書き換わります。

### 矢印キーでの操作

sc61boxでサンプルプログラムを読み込むと、パソコンの矢印キーが8・2・4・6のキーになります。テンキーのないパソコンでも、そのまま矢印キーで操作できます。数字キーも使えます。

| ポケコンのキー | 8 | 2 | 4 | 6 |
|---|---|---|---|---|
| パソコンのキー | ↑ | ↓ | ← | → |

プログラムの行を直すときなど、矢印キーを元の↑↓◀▶に戻したいときは、Macでは`Command`+`K`、Windowsでは`Ctrl`+`K`を押します。もう一度押すと8・2・4・6になります。

自分で作ったゲームも、`.bas`ファイルに`# arrows: 8246`の行を書いておくと、読み込んだときに矢印キーが8・2・4・6になります。sc61boxのデスクトップ版では、0.7.14から使えます。

UFO SHOT

![UFO SHOTの画面](videos/ufo.gif)

JUMP 45

![JUMP 45の画面](videos/jump45.gif)

SQUASH 45

![SQUASH 45の画面](videos/squash45.gif)

## pcint2のファイル

| | PC-1245版 | PC-1250版 | PC-1251/1255版 | 増設RAM版(PC-1245) |
|---|---|---|---|---|
| 番地 | C202〜C5CF | C202〜C5CF | C0F3〜C5CF | C0EA〜C5CF |
| サイズ | 974バイト | 974バイト | 1,245バイト | 1,254バイト |
| プログラムの上限 | 512バイト | 464バイト | 2,241バイト・8,385バイト | 16,616バイト(RAM 18KB) |
| ソース | [pcint2.asm](pc1245/pcint2.asm) | [pcint2.asm](pc1250/pcint2.asm) | [pcint2.asm](pc1251/pcint2.asm) | [pcint2.asm](pc1245x/pcint2.asm) |
| 番地・コード・命令を並べたダンプ | [pcint2.hex](pc1245/pcint2.hex) | [pcint2.hex](pc1250/pcint2.hex) | [pcint2.hex](pc1251/pcint2.hex) | [pcint2.hex](pc1245x/pcint2.hex) |
| 番地とコードだけのダンプ(PGP Memory Dump) | [pcint2.dmp](pc1245/pcint2.dmp) | [pcint2.dmp](pc1250/pcint2.dmp) | [pcint2.dmp](pc1251/pcint2.dmp) | [pcint2.dmp](pc1245x/pcint2.dmp) |
| バイナリ | [pcint2.bin](pc1245/pcint2.bin) | [pcint2.bin](pc1250/pcint2.bin) | [pcint2.bin](pc1251/pcint2.bin) | [pcint2.bin](pc1245x/pcint2.bin) |
| カセット音声 | [pcint2.wav](pc1245/wav/pcint2.wav) | [pcint2.wav](pc1250/wav/pcint2.wav) | [pcint2.wav](pc1251/wav/pcint2.wav) | [pcint2.wav](pc1245x/wav/pcint2.wav) |

PC-1250版は、PC-1245版の画面を120列、24桁に広げたものです。使える命令はPC-1245版と同じです。

.hexはIntel HEXではありません。.binには番地の情報がないので、読み込むときに表の先頭の番地を指定します。

![機能、サイズ、プログラムを書ける量を、オリジナル版と各版で比べた図](images/tradeoff.png)

### 増設RAM版

増設RAM版は、RAMを16KB増設して18KBにしたPC-1245のための版です。`MEM`を実行して17870と表示されれば使えます。

- PC-1251/1255版と同じ命令が使えます。`PRINT`の10進3桁の表示、`CHR$`、`;`、5段の`GOSUB`、`COM$`は、PC-1245版にはない機能です。
- 式や命令の速さもPC-1251/1255版と同じです。
- 画面は80列に合わせてあり、`LEFT$`で描いた列は右端にすぐ出ます。1ドットのスクロールは約8msです。

**増設していないPC-1245では使わないでください。** プログラムとpcint2の番地が重なり、暴走します。

sc61boxで動かすときは、機種に「PC-1245(RAM 18KB)」を選びます(デスクトップ版は0.7.15以降で、`--model 1245x`を付けて起動します)。上の表の「実行」のリンクでは、この機種が自動で選ばれます。

## 使い方

### sc61box

[sc61box](https://github.com/woriguchi/sc61box)の0.7.12以降でサンプルプログラムの.basを開くと、同じフォルダのpcint2.hexも読み込まれます。ブラウザ版では、.basとpcint2.hexを一緒に選びます。RUNモードで`DEF`、`A`の順に押すと始まります。

### カセット音声

RUNモードで、pcint2、ゲームの順に読み込みます。

1. `CLOAD M`を実行し、機種に合ったpcint2.wavを再生します。ファイル名はどの版も同じなので、フォルダを確かめてください(PC-1245は`pc1245`、PC-1251・1255は`pc1251`、PC-1250は`pc1250`、増設RAM版は`pc1245x`)。
2. `CLOAD`を実行し、ゲームのwavを再生します。
3. `DEF`、`A`の順に押します。

### 自作のゲーム

pcint2を読み込み、PROモードでゲームのプログラムを行番号付きで入力します。RUNモードで`CALL &C300`を実行すると始まります。書き方は[プログラミングマニュアル](manual.md)にあります。

### ソースのアセンブル

sc61boxのリポジトリにあるアセンブラを使います。sc61boxのフォルダで実行します。

```sh
uv run python tools/asm61860.py <このリポジトリ>/pc1251/pcint2.asm pcint2.hex
```

## ライセンス

[MIT License](LICENSE)

## English

PC-Interpreter 2 is a fast machine-code interpreter for a BASIC-like game language on the SHARP PC-1245, PC-1250, PC-1251 and PC-1255 pocket computers. It is based on "PC-インタープリタ" by Fan_PC-1251 (PiO magazine, August 1986). It runs assignments and arithmetic about 2 to 3 times as fast as the original, and adds dot scrolling, overlay drawing with hit detection, simultaneous key reading, subroutines and a 6-digit score counter.

The `pc1245x` folder has a version for a PC-1245 whose RAM has been expanded to 18 KB (`MEM` shows 17870). It has all the features and speed of the PC-1251/1255 version on the 16-character display, with room for 16,616 bytes of program. Do not use it on an unexpanded PC-1245: the program would overlap the interpreter and crash.

The 実行 (Run) links in the table above start each game in the browser. The arrow keys work as 8, 2, 4 and 6 in these games; press Command+K on a Mac or Ctrl+K on Windows to switch them back. Assembly source, hex dumps, binaries and cassette audio (load with `CLOAD M`, then `CLOAD` the game and press `DEF` `A`) are included. The [manual](manual.md) is in Japanese. Released under the [MIT License](LICENSE).
