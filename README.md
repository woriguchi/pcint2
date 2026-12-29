# PC-インタープリタ2

SHARPのポケコンPC-1245・PC-1250・PC-1251・PC-1255で動く、ゲーム向けのBASIC風言語のインタープリタです。RAMを18KBに増設したPC-1245のための[増設RAM版](#増設ram版)もあります。プログラムはBASICと同じように行番号を付けて入力し、マシン語のインタープリタが高速に実行します。PiO 1986年8月号の「PC-インタープリタ」(Fan_PC-1251氏作)を設計し直し、実行を速くするとともに、ゲーム向けの命令を加えました。

[![CAVE FLYの画面](videos/fly.gif)](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/fly.bas&run)

**[ブラウザで実行](https://sc61box.github.io/?model=1251&load=https://raw.githubusercontent.com/woriguchi/pcint2/main/pc1251/fly.bas&run)** ・ [プログラミングマニュアル](manual.md) ・ [音付きの動画](videos/demo.mp4)

処理系のサイズは、PC-1245版が975バイト、PC-1251/1255版が1,240バイトです。PC-1245版は、オリジナル版の976バイトより小さく、計算は約2倍速くなりました。そのうえで、画面全体のスクロール、背景を壊さない重ね描き、当たり判定、キーの同時押し、サブルーチン、得点の計算、数の表示を加えています。

![スクロール、重ね描き、当たり判定の図、ゲームを書きやすくする命令、サイズと速さの比較](images/highlights.png)

- PC-インタープリタのオリジナル版と比べて、代入や計算はPC-1245・1250で約2倍、PC-1251で約3倍、離れた行への`GOTO`は8〜13倍の速さ
- オリジナル版にはなかった、1ドット単位の横スクロール(`LEFT$`・`RIGHT$`)
- 重ね描きと当たり判定(`GRAD`)
- 同時に押したキーの読み取り(`KEY`)
- サブルーチン(`GOSUB`・`RETURN`)
- 変数の値の表示(`PRINT`)と、6桁の得点の計算(`DMS`)
- 0〜9は1桁で書け、負の数も書ける(`A=5`、`D=-1`)

### オリジナル版との比較

オリジナル版は、PC-1245とPC-1251で同じマシン語を使います。時間は、オリジナル版でも動くように、数を2桁で書いて測りました。「—」は、その版をその機種で使わないことを表します。

| 項目 | オリジナル版 | PC-1245版 | PC-1251/1255版 | 増設RAM版(PC-1245) |
|---|---:|---:|---:|---:|
| **処理系のサイズ** | **976バイト** | **975バイト** | **1,240バイト** | **1,249バイト** |
| オリジナル版との差 | — | −1バイト | +264バイト | +273バイト |
| プログラムの上限(PC-1245) | 510バイト | 511バイト | — | 16,621バイト(RAM 18KB) |
| プログラムの上限(PC-1251) | 2,510バイト | — | 2,246バイト | — |
| プログラムの上限(PC-1255) | 8,654バイト | — | 8,390バイト | — |
| `A=B`の時間 | 3.1ms | 1.4ms | 0.9ms | 0.9ms |
| `A=A+01`の時間 | 4.8ms | 2.2ms | 1.6ms | 1.6ms |
| 20行先への`GOTO`の時間 | 23.5ms | 2.8ms | 1.8ms | 1.8ms |
| 1ドットのスクロール | なし | あり | あり | あり |
| 重ね描きと当たり判定 | なし | あり | あり | あり |
| キーの同時押し | なし | あり | あり | あり |
| 6桁の得点の計算 | なし | あり | あり | あり |
| サブルーチン | なし | 3段 | 5段 | 5段 |
| `PRINT`で書けるもの | 文字列 | 文字列、16進2桁 | 文字列、16進2桁、10進3桁、文字コードの文字 | 文字列、16進2桁、10進3桁、文字コードの文字 |
| マシン語の呼び出し(`COM$`) | あり | なし | あり | あり |

PC-1250版のサイズと機能はPC-1245版と同じで、プログラムの上限は463バイトです。

### 数の書き方の変更(2026年12月28日)

オリジナル版と、2026年12月27日までのPC-インタープリタ2では、数を必ず16進2桁で書く決まりでした。12月28日の版から、0〜9を1桁で書け、負の数も書けます。

| 2桁の書き方(すべての版で使える) | 12月28日の版で加わった書き方 |
|---|---|
| `A=05` | `A=5` |
| `A=A-01` | `A=A-1` |
| `D=FF`(−1) | `D=-1` |

- 2桁で書いたプログラムも、そのまま動きます。
- PC-インタープリタ2では、1桁で書けるようになったあとも、数はすべて16進数字で書きます。`A=10`は10ではなく16です。
- `A=5:B=3`の`:`は省けません。省くと`5B`という1つの数と読まれます。
- 1桁で書くと1バイト短くなり、2桁で書くと少し速くなります。

詳しくは、マニュアルの[数と変数](manual.md#数と変数)にあります。

この変更で、PC-1245版とPC-1250版は、プログラムの上限が1バイト減りました(511バイトと463バイト)。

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

自分で作ったゲームも、`.bas`ファイルに`# arrows: 8246`の行を書いておくと、読み込んだときに矢印キーが8・2・4・6になります。

### ゲームの画面

UFO SHOT

![UFO SHOTの画面](videos/ufo.gif)

JUMP 45

![JUMP 45の画面](videos/jump45.gif)

SQUASH 45

![SQUASH 45の画面](videos/squash45.gif)

## pcint2のファイル

| | PC-1245版 | PC-1250版 | PC-1251/1255版 | 増設RAM版(PC-1245) |
|---|---|---|---|---|
| 番地 | C201〜C5CF | C201〜C5CF | C0F8〜C5CF | C0EF〜C5CF |
| サイズ | 975バイト | 975バイト | 1,240バイト | 1,249バイト |
| プログラムの上限 | 511バイト | 463バイト | 2,246バイト(PC-1251)、8,390バイト(PC-1255) | 16,621バイト(RAM 18KB) |
| ソース | [pcint2.asm](pc1245/pcint2.asm) | [pcint2.asm](pc1250/pcint2.asm) | [pcint2.asm](pc1251/pcint2.asm) | [pcint2.asm](pc1245x/pcint2.asm) |
| 命令の注記を付けたダンプ(sc61box用) | [pcint2.hex](pc1245/pcint2.hex) | [pcint2.hex](pc1250/pcint2.hex) | [pcint2.hex](pc1251/pcint2.hex) | [pcint2.hex](pc1245x/pcint2.hex) |
| 番地とコードだけのダンプ(PokecomGO+用) | [pcint2.dmp](pc1245/pcint2.dmp) | [pcint2.dmp](pc1250/pcint2.dmp) | [pcint2.dmp](pc1251/pcint2.dmp) | [pcint2.dmp](pc1245x/pcint2.dmp) |
| バイナリ | [pcint2.bin](pc1245/pcint2.bin) | [pcint2.bin](pc1250/pcint2.bin) | [pcint2.bin](pc1251/pcint2.bin) | [pcint2.bin](pc1245x/pcint2.bin) |
| カセット音声 | [pcint2.wav](pc1245/wav/pcint2.wav) | [pcint2.wav](pc1250/wav/pcint2.wav) | [pcint2.wav](pc1251/wav/pcint2.wav) | [pcint2.wav](pc1245x/wav/pcint2.wav) |

PC-1250版は、PC-1245版の画面を横120ドット(1行24文字)に広げたものです。使える命令はPC-1245版と同じです。

.hexと.dmpは、番地と16進のコードを1行に並べたテキストファイルです。先頭の番地の後ろに、そこから続くコードを空白で区切って書いてあります。

```text
C100 8C        ; LP 0C
C101 DB        ; EXAM
C102 24        ; IXL
```

- .hexは、sc61boxで読み込むための形式です。`;`の後ろに対応する命令を、`#`で始まる行に題名と機種を書いてあります。
- .dmpは、ポケコンのエミュレータPokecomGO+のダンプ(PGP Memory Dump)の形式です。sc61boxでも読み込めます。
- .hexと.dmpの番地とコードは同じ内容です。違いは、注記の有無と1行のバイト数だけです。
- 拡張子が同じIntel HEX(`:`で始まる行が並ぶ形式)とは別のもので、Intel HEX用のソフトでは読み込めません。
- .binは、コードだけを並べたバイナリです。番地の情報がないので、読み込むときに表の先頭の番地を指定します。

![機能、サイズ、プログラムを書ける量を、オリジナル版と各版で比べた図](images/tradeoff.png)

### 増設RAM版

増設RAM版は、RAMを16KB増設して18KBにしたPC-1245のための版です。`MEM`を実行して17870と表示されれば使えます。

- PC-1251/1255版と同じ命令が使えます。`PRINT`の10進3桁の表示、`CHR$`、`;`、5段の`GOSUB`、`COM$`は、PC-1245版にはない機能です。
- 式や命令の速さもPC-1251/1255版と同じです。
- 画面はPC-1245の横80ドット(1行16文字)に合わせてあります。1ドットのスクロールは約8msです。

**増設していないPC-1245では使わないでください。** プログラムとpcint2の番地が重なり、暴走します。

sc61boxで動かすときは、機種に「PC-1245(RAM 18KB)」を選びます(デスクトップ版は`--model 1245x`を付けて起動します)。[サンプルプログラム](#サンプルプログラム)の表の「実行」のリンクでは、この機種が自動で選ばれます。

## 使い方

### ファイルの入手

[ZIPファイル](https://github.com/woriguchi/pcint2/archive/refs/heads/main.zip)をダウンロードして展開します。機種ごとのフォルダに、pcint2本体とサンプルプログラムがあります。

| 機種 | フォルダ |
|---|---|
| PC-1245 | `pc1245` |
| PC-1250 | `pc1250` |
| PC-1251・1255 | `pc1251` |
| PC-1245(増設RAM版) | `pc1245x` |

### sc61box

[sc61box](https://github.com/woriguchi/sc61box)は、SHARPのポケコンのエミュレータです。[ブラウザ版](https://sc61box.github.io/)とデスクトップ版(0.7.15以降)で動きます。

1. 機種に合ったフォルダのサンプルプログラム(.bas)を開きます。デスクトップ版では、同じフォルダのpcint2.hexも読み込まれます。ブラウザ版では、.basとpcint2.hexを一緒に選びます。
2. RUNモードで`DEF`、`A`の順に押すと始まります。

### カセット音声

RUNモードで、pcint2、ゲームの順に読み込みます。

1. `CLOAD M`を実行し、機種に合ったフォルダの`wav/pcint2.wav`を再生します。ファイル名はどの版も同じなので、フォルダを確かめてください。
2. `CLOAD`を実行し、ゲームのwavを再生します。
3. `DEF`、`A`の順に押します。

### 自作のゲーム

pcint2.hexだけを読み込み、PROモードでゲームのプログラムを行番号付きで入力します。RUNモードで`CALL &C300`を実行すると始まります。書き方は[プログラミングマニュアル](manual.md)にあります。

### ソースのアセンブル

sc61boxのリポジトリにあるアセンブラを使います。sc61boxのフォルダで実行します。

```sh
uv run python tools/asm61860.py <このリポジトリ>/pc1251/pcint2.asm pcint2.hex
```

## ライセンス

[MIT License](LICENSE)

## English

PC-Interpreter 2 is a fast machine-code interpreter for a BASIC-like game language on the SHARP PC-1245, PC-1250, PC-1251 and PC-1255 pocket computers. It is based on "PC-インタープリタ" by Fan_PC-1251 (PiO magazine, August 1986). Numbers are hexadecimal; `A=10` means 16. 0 to 9 can be written with one digit (`A=5`), and negative numbers are accepted (`D=-1`). It runs assignments and arithmetic about 2 to 3 times as fast as the original, and adds dot scrolling, overlay drawing with hit detection, simultaneous key reading, subroutines and a 6-digit score counter.

The `pc1245x` folder has a version for a PC-1245 whose RAM has been expanded to 18 KB (`MEM` shows 17870). It has all the features and speed of the PC-1251/1255 version on the 16-character display, with room for 16,621 bytes of program. Do not use it on an unexpanded PC-1245: the program would overlap the interpreter and crash.

The 実行 (Run) links in the table above start each game in the browser. The arrow keys work as 8, 2, 4 and 6 in these games; press Command+K on a Mac or Ctrl+K on Windows to switch them back. To play in [sc61box](https://github.com/woriguchi/sc61box), open a `.bas` file together with `pcint2.hex` from the same folder and press `DEF` `A`. To run a program of your own, load `pcint2.hex`, enter the program in PRO mode and execute `CALL &C300` in RUN mode. Assembly source, plain-text hex dumps (address and bytes; not Intel HEX), binaries and cassette audio (load with `CLOAD M`, then `CLOAD` the game and press `DEF` `A`) are included. The [manual](manual.md) is in Japanese. Released under the [MIT License](LICENSE).
