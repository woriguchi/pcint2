COLS  EQU 120          ; 液晶の列数。80にするとRAMを増設したPC-1245用になる
      IF COLS - 80
# title: PC-インタープリタ2 PC-1251・1255 1245 B
# model: 1251,1255
# PiO 1986年8月号「PC-インタープリタ」(Fan_PC-1251氏作)をもとにしたpcint2の1251・1255版。
      ELSE
# title: PC-インタープリタ2 PC-1245増設RAM版 1254 B
# model: 1245x
# PiO 1986年8月号「PC-インタープリタ」(Fan_PC-1251氏作)をもとにしたpcint2の、RAMを増設したPC-1245用の版。
      ENDIF
; 末尾はC5CF。CALL &C300 で開始。C303は復帰するだけ。
; 配列00)〜85)はC600〜C685。退避した変数A〜ZはC686〜C69F。
; DB &56 はREAD。直後のLIIの命令コード00hをAにも読み込む。

ACC   EQU &0C          ; 式の値
TMP   EQU &0D          ; 作業
IDX   EQU &0B          ; N。連続代入の次の添字。Aと独立に更新する
PCOL  EQU 0            ; Iに次の描画列を置く。KEYとINKEY$はIを保つ
REL   EQU &0F          ; IFの比較記号
IFD   EQU &10          ; PRINTで、頭の0の代わりに出す字
VARS  EQU &20          ; 変数A〜Z
VW    EQU VARS+22      ; 変数W
VZ    EQU VARS+25      ; 変数Z
CUR   EQU &3A          ; カーソルの列。ビット7はGRADの印
FTOP  EQU &18          ; FORの戻り位置。BASICの行番号(1Eh・1Fh)を保つ
FCNT  EQU &3B          ; FORの残り回数
GSP   EQU &3C          ; GOSUBの段の数×2
SLOTS EQU 11           ; 分岐先の記録数。末尾のCACHEと合わせる
GSTK  EQU &3D          ; GOSUBの段(2バイト×5)
      IF COLS - 80
      ORG &C0F3
      ELSE
      ORG &C0EA
      ENDIF

; 分岐先、IFの右辺、WITH用。結果はACC、PはACC、XとDPは次の字。Aの値は返さない。
; 数字2桁のときは直接まとめる。後ろが26h〜45hまたは66h〜85hなら通常の式評価へ。
; 右括弧31h、四則35h〜38h、AND 81hとOR 85hをすべて含み、NOT 86hとTHEN 92hは除く
DEST: IXL
      SBIA &40
      CPIA 10
      JRNC FALL1
      SWP
      LP   ACC
      EXAM
      IXL
      SBIA &40
      CPIA 10
      JRNC FALL2
      ADM
      IXL
      SBIA &26
      TSIA &A0
      JRZ  FALL3
      RTN

; 先頭の式を評価してから命令を選ぶ7命令。POP後もPはACCを指す
WITH: PUSH
      CALL DEST
      POP
      DX
      PTC  7,HLET
      DTC
      DB   &D1,hi(HFOR),lo(HFOR)
      DB   &C9,hi(HCAL),lo(HCAL)
      DB   &DB,hi(HBEE),lo(HBEE)
      DB   &AD,hi(HDMS),lo(HDMS)
      DB   &95,hi(HWAI),lo(HWAI)
      DB   &8C,hi(HLEF),lo(HLEF)
      DB   &8D,hi(HRIG),lo(HRIG)
      DB   hi(ERR1),lo(ERR1)

; FORは1段。J=1。ROMのX2PでXの2バイトをFTOPへ写し、そのまま呼び元へ戻る
HFOR: LDM
      LP   FCNT
      EXAM
      LP   FTOP
      JP   &1178

; 小さい方をACCにそろえる。Aには大きい方が残る。
EMUL: CALL OPND
      LP   ACC
      CPMA
      JRC  MSC
      EXAM

; 大きい方をBへ。小さい方をAに読み、ACCから同じ値を引いて積と桁借りを同時に0にする。
MSC:  EXAB
      LDM
      SBM

; 小さい方を右へ1ビット送る。最下位ビットが1のときだけ加算し、RCで桁上がりを消す
ML:   SR
      EXAB
      JRNC ML1
      ADM
      RC

; 加算を飛ばしたときもCは0。大きい方を倍にし、残りをAへ。0との比較で次のSRのCも0
ML1:  SL
      EXAB
      CPIA 0
      JRNZ ML
      JR   EV2

; 配列代入の等号を省略したときは、右辺の先頭がすでにAにある
ASG:  CPIA &34
      JRNZ EVALD

; 式の値をAに返す。XとDPは式の次の字を指す。左から順に計算する
EVAL: IXL
EVALD: CALL OPD
      LP   ACC
      EXAM

; 先読み済みの位置から1文字読む。35h未満ならここで式を終え、値を返す
EV2:  LDD
      SBIA &35
      JRNC EV3
EVX:  LDM
      RTN

; (ACC)÷A。Bに商、ACCに余り-Aを残す
DIVA: LP   ACC
      LIB  &FF
DV:   INCB
      SBM
      JRNC DV
      RTN

; 等号がないときは右括弧なら配列、ほかはAをそのまま右辺の先頭にする
NOEQ: CPIA &31
      JRZ  HLTI
      JR   LET1

; 配列の添字をNに置く。右辺はASGで等号の有無を調べて評価する
HLTI: POP
      STP
      LDM
      LP   IDX
      EXAM
      IXL
      CALL ASG

; Aに右辺を残したまま、NをLI3の下位バイトに書いてから次へ進める
LI2:  LIDP LI3+2
      LP   IDX
      MVDM
      INCN
LI3:  LIDP &C600
      STD
      DX
      IXL
      CPIA &1B
      JRNZ NEXTD
      CALL EVAL
      JR   LI2

; D0h未満のうちDEGとGRADを先に選ぶ
DRAW: CPIA &AC
      JRZ  HDEG
      CPIA &C0
      JRZ  HGRA
TABLE:
      DTC
      DB   &86,hi(SKN),lo(SKN)
      DB   &11,hi(SKN),lo(SKN)
      DB   &C1,hi(HPRI),lo(HPRI)
      DB   &A1,hi(HCOS),lo(HCOS)
      DB   &87,hi(HSQR),lo(HSQR)
      DB   &D2,hi(HLET),lo(HLET)
      DB   &89,hi(HCOM),lo(HCOM)
      DB   &C5,hi(HCLE),lo(HCLE)
      DB   &D6,hi(HSTO),lo(HSTO)
      DB   &D4,hi(HEND),lo(HEND)
      DB   hi(WITH),lo(WITH)

; NEXT。カウンタが0なら更新せずに戻る。繰り返すときはXをFTOPから復元する。
HNEX: LP   FCNT
      LDM
      DECA
      JRC  HLET
      EXAM
      LIQ  FTOP
      LP   4
      MVB

; NEXTのRTNはLETの読み飛ばしと2番目の命令表の戻り先も兼ねる。
HLET: RTN

; 先読みした分だけXを戻し、最初の字をEVALDへ渡す
FALL3: DX
FALL2: DX
FALL1: LDD
      JR   EVALD

      IF COLS - 80
; RIGHT$ n　液晶を1ドット右へ送り、左端にnを入れる
HRIG: CLRA
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす

; LEFT$ n　液晶を1ドット左へ送り、右端にnを入れる
HLEF: LIA  &40

; 片側60列を各15回×4列で処理する。移動は1命令で1ドット
HSCR: LIB  &F8
      CAL  &11F5
      LIA  14
      PUSH
      PUSH
      LP   ACC
      LDM

      ELSE

; RIGHT$ n　液晶を1ドット右へ送り、左端にnを入れる。回数−1を後半から積む
HRIG: LIA  4
      PUSH
      LIA  14
      PUSH
      CLRA
      JR   HSCR

; LEFT$ n　液晶を1ドット左へ送り、右端の列(F868h)にnを入れる
HLEF: LIA  14
      PUSH
      LIA  4
      PUSH
      LIA  &68

; 60列を15回、20列を5回に分け、1回に4列ずつ処理する
HSCR: LIB  &F8
      CAL  &11F5
      LP   ACC
      LDM
      ENDIF

; 1列目は旧値をACCに読み、Aを書く。2列目は旧値をAに読み、ACCを書く
LF1:  IY
      MVMD
      STD
      IY
      LDD
      MVDM
      IY
      MVMD
      STD
      IY
      LDD
      MVDM
      LOOP LF1
      LP   6
      ADIM &41
      ANIM &7F
      LP   ACC

; もう半分は番地が逆の向きに進む。Yの下位は7Bh→3Ch(LEFT$)、3Bh→7Ch(RIGHT$)
LF2:  DY
      MVMD
      STD
      DY
      LDD
      MVDM
      DY
      MVMD
      STD
      DY
      LDD
      MVDM
      LOOP LF2
      RTN

; 35hを引いた値のビット7・5を検査。元が35h〜54h、75h〜94hなら演算子の候補
LONG: TSIA &A0
      JRNZ EVX

; 演算子を判定。35hと2を引いた後、さらに4Ahを引くとANDは0、ORは4
EV3:  SBIA 2
      JRC  EVP
EV4:  JRZ  EMUL
      SBIA &4A
      TSIA &FB
      JRZ  EVA
      CPIA &38+256-&81
      JRNZ EVX
EDIV: CALL OPND
      CPIA 0
      JPZ  ERR2
      CALL DIVA
      EXAB
      EXAM
      JR   EV2

; 起動時に変数を交換し、カーソル、FORの残り回数、GOSUBの深さをゼロにする
MAIN: CAL  &11E0
      CALL SWAPV
      DB   &56
      LII  2
      FILM
      LIDP CACHE
      LII  SLOTS*2-1
      FILD
      CAL  &118F

; 行末　FFなら終わり。行番号を飛ばす
NEOL: IXL
      INCA
      JRZ  HEND
      IX

; 次の文へ。命令の処理がRTNで戻る所
XQ1:  TEST 8
      JRNZ BRK
NEXT: IXL

; 文頭は命令、英字、それ以外に分ける。変数ならジャンプせず代入処理へ進む
NEXTD: CPIA &6B
      JRNC TOK
      CPIA &51
      JRC  LOWN

; 左辺は変数か配列。先に読んだ右辺の先頭は等号を省いたときに使う
LETV: SBIA &51-VARS
      PUSH
      IXL
      CPIA &34
      JRNZ NOEQ
LEQ:  IXL

; 変数代入もEVALDで評価する。等号がなければNOEQから右辺の先頭を受け取る
LET1: CALL EVALD
      EXAB
      POP
      STP
      EXAB
      EXAM
      LDD
      CPIA &1D
      JRZ  NEXT
      JRNC NEXTD

; 行末00はNEOLへ。引用符は11hになり、表でSKNを選ぶ
LOWN: CPIA &1D
      JRZ  NEXT
      DECA
      JRC  NEOL

; IFとの比較でD0h未満をDRAWに分ける。残りはGOTO、NEXT、GOSUB、RETURNの順に直接判定する。
TOK:  PTC  10,XQ1
      CPIA &D0
      JRZ  HIF
      JRC  DRAW
      CPIA &D7
      JRZ  GOT
      CPIA &D5
      JRZ  HNEX
      CPIA &D8
      JRZ  GSB
      CPIA &DE
      JRZ  HRET
      JR   TABLE

; END
HEND: CALL SWAPV
      JR   EXIT

; GRAD　カーソルのビット7を立てて、DEGと同じ処理へ
HGRA: LP   CUR
      ORIM &80

; DEG 位置,ドットパターン,…
HDEG: CALL EVAL
      LP   PCOL
      EXAM
      LDD
      JR   DG1

; 左辺だけを積み、比較記号はRELに保存。右辺を計算してもRELは残る
HIF:  CALL EVAL
      PUSH
      LDD
      CPIA &32
      JRC  ERR1
      LP   REL
      EXAM
      CALL DEST
      POP
      CPMA
      LP   REL
      LDM
      JRZ  IFE
      TSIA 4
      JRNZ HIGH
      SL
      DECA
      TSIA 2
      JRZ  IFT

; NOT・文字列の文・成り立たないIF　次のNOTか行末の手前まで飛ばす。00と86hは79hとのANDが0になる
SKN:  IXL
      TSIA &79
      JRNZ SKN
      DECA
      JRC  DXR
      CPIA &85
      JRNZ SKN
      RTN

; GOSUBは式の末尾を戻り先にする。GOTOは戻り先を積まない
GSB:  CALL DEST
      DX

; GOSUBの戻る位置を積む(5段)
PUSHG: LP   GSP
      LDM
      CPIA 10
      JRZ  ERR5
      ADIM 2
      ADIA GSTK
      STP
      LIQ  4
      MVB
      JR   GO1

; 等値なら記号に1Chを加え、ビット4を調べる。=、≧、≦だけが1になる
IFE:  ADIA &1C
      SL
      SL
      SL

; 不等値で=、≠のときは直接ここへ。記号のビット7で判定する
HIGH: SL
      JRNC SKN

; 成り立つ。THENがあれば飛ばす
IFT:  LDD
      CPIA &92
      JRNZ DXR
      RTN

; RETURN
HRET: LP   GSP
      SBIM 2
      JRC  ERR1
      LDM
      ADIA GSTK
      STQ

; X←(Q)
XQ:   LP   4
      MVB
      RTN

; 0と4を右に2回シフトして0と1にする。桁借りはどちらも0
EVA:  SR
      SR

; 加減算のFEh、FFhと論理演算の0、1に46hを足し、44h〜47hをEVOに書き込む
EVP:  ADIA &46
      LIDP EVO
      STD
      CALL OPND
      LP   ACC

; 加減算と論理演算の直後。35h未満の区切りはここで戻る
EVO:  ADM
      LDD
      SBIA &35
      JRNC LONG
      LDM
      RTN

; WAIT n　4ms×n。待つあいだもBRKを見る
HWAI: LDM
      PUSH
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす
WA1:  CAL  &110F
WA2:  TEST 8
      JRNZ BRK
      LOOP WA1
      RTN
      ORG &C300
      JP MAIN

; C303には復元の必要がないためRTNだけを残す
CLOSE: RTN

; BRKで止める。止めた行の番号を1Eh・1Fhに書いてBASICへ戻る
BRK:  CALL SWAPV

; 行番号の先頭を後ろへ探す
BRK1: DXL
      CPIA &E0
      JRC  BRK1
      LP   &1E
      MVBD
      IX
      CALL FIXC
      LP   &15
      LIA  &30
      EXAM

; スタックを、CALLに入ったときの位置に戻す
EXIT: LIA  &58
      STR
      RTN

; カンマが続く間は1列ずつ描画。PUTが変更したDPをDX、IXLで戻して次を読む
DGR:  CALL EVAL
      CALL PUT
      DX
      IXL
DG1:  CPIA &1B
      JRZ  DGR
DGX:  LP   CUR
      ANIM &7F
      DX
      RTN

; BEEP 高さ,長さ　FILDの時間で半周期を作る。高さはIに置いたまま長さを評価する
HBEE: IX
      LDM
      LP   0
      EXAM
      CALL EVAL
      PUSH
BE1:  LIDP 0
      LIA  &51
      CAL  &1FB1
      FILD
      LIA  &41
      CAL  &1FB1
      FILD
      LOOP BE1

; Xを1つ戻して終わる(XQ1が次の字へ進める)
DXR:  DX
      RTN

; 行き先の式を評価
GOT:  CALL DEST
      DX

; エラー4に備えてXを保存。行番号の十の位h、一の位lから(2h+l) AND 0Ehを作る。
; 最初の枠の1バイト前をYに置く。命中時はBを使い切る前に戻る
GO1:  LP   &1C
      LIQ  4
      MVB
      LP   ACC
      LDM
      SWP
      RC
      SL
      EXAB
      LDM
      LP   3
      ADM
      LDM
      ANIA &0E
      ADIA lo(CACHE)-1
      LP   6
      EXAM
      INCP
      LIA  &C5
      EXAM
      LIB  SLOTS

; Yを進め、枠の2バイトをXに転送する。MVBD後のDPは枠の上位バイトを指す。
; 最上位ビットが0なら空き。プログラムの番地なら次の1バイトが行番号の下2桁
PROBE: IY
      LP   4
      MVBD
      TSID &80
      JRZ  MISS
      IXL
      LP   ACC
      CPMA
      JRZ  HIT
      DECB
      JRZ  MISS
      IY
      LP   6
      CPIM lo(CACHE)+SLOTS*2-1
      JRC  PROBE
      LIA  lo(CACHE)-1
      EXAM
      JR   PROBE

; エラーの入口。LIDPのコード10hで、次の2バイトを読み飛ばす
ERR5: LIA  5
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす
ERR4: LIA  4
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす
ERR2: LIA  2
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす
ERR1: LIA  1
      LP   &14
      EXAM
      CALL SWAPV
      CALL FIXC
      LIP  &58
      ADIM 1
      SC
      JR   EXIT

; 空き、または一周。Yは登録先を指したまま、Xでプログラムを先頭から探す
MISS: CAL  &118F
      LP   ACC
      JR   GO3
PRS:  IXL
      CPIA &12
      JRZ  PRE0
      CPIA 0
      JRZ  DXR
      CALL PUTCH
      JR   PRS

; COS　左右60列ずつ消し、最後にAの00hをCURへ移す
HCOS: LIDP &F800
      DB   &56
      LII  &3B
      FILD
      LIDL &40
      FILD
      LP   CUR
      EXAM
      RTN

; COM$　変数を外へ出してC5D0hを呼び、変更された変数を読み直す
HCOM: CALL SWAPV
      CAL  &11C7
      CALL &C5D0
      CAL  &11D2
      JR   SWAPV

; DMS n　X・Y・Zを6桁の10進数として、n(2桁)を足す
HDMS: LDM
      LP   VZ
      LII  2
      ADN
      RTN

; STOPのキー走査の前後だけXを退避、復帰する
HSTO: CAL  &1ACF
STO0: CAL  &1F44
      JRC  STO0
STO1: CAL  &1F44
      JRNC STO1
      JR   X1CR

; エラー・BREAKのとき　実行中の位置をBASICの位置(C6B1)と入れ替え、文の戻り番地を直す
FIXC: LIDP &C6B1
      LP   4
      EXBD
      LP   &15
      CPIM &10
      JRZ  FIXR
      LIP  &5A
      SBIM &F5
      INCP
      SBIM 1
FIXR: RTN

; 行がない
GOE:  CAL  &1ACF
      JR   ERR4

; 行末00まで読み飛ばす。GO3で行番号の下2桁とACCを比較
GO2:  IXL
      DECA
      JRNC GO2
GO3:  IXL
      INCA
      JRZ  GOE
      IXL
      CPMA
      JRNZ GO2

; Xを行番号の上位バイトへ戻す。DY、IYでDPをYに合わせ、Xを下位から2バイト格納
FILL: DX
      DY
      IY
      LP   4
      MVDM
      IY
      INCP
      MVDM
      IX
HIT:  RTN

; PRINT CHR$ の引数は1文字分
PRC:  CALL EVAL
      CALL PUTCH
      JR   PRE

; PRINT　式(3桁)、&式(16進法2桁)、CHR$ 式、文字列を「;」でつなぐ
HPRI: LP   CUR
      LDM
      LP   PCOL
      EXAM
PR1:  IXL
      CPIA &12
      JRZ  PRS
      CPIA &1F
      JRZ  PRH
      CPIA &88
      JRZ  PRC
      CPIA 0
      JRZ  PRK
      CPIA &1D
      JRZ  PRK
      CALL EVALD
      LIA  &11
      LP   IFD
      EXAM
      LIA  100
      CALL PRD
      LIA  10
      CALL PRD
      JR   PRLAST

; 上の桁から1桁出す。頭の0は空白にする
PRD:  CALL DIVA
      ADM
      EXAB
      LP   IFD
      ADIA &40
      CPIA &40
      JRNZ PRD1
      LDM
      JR   PUTCH

; 下位4ビットを表示コードに変え、PUTCHに続けて入る
DIG:  ANIA &0F
      ADIA &40
      CPIA &4A
      JRC  PUTCH
      ADIA 7

; Aの字を、カーソルの位置に5列書く
PUTCH: CAL &1ACF
      CAL  &1FBC
      LIA  4
      PUSH
PC1:  IXL
      CALL PUT
      LOOP PC1

; Xを戻して呼び元へ。ROM側のRTNを利用する
X1CR: JP   &1ACF

; 下位桁にならなければ先頭の文字を確認。A〜Fは変数、1桁の数字はエラー
QV:   DXL
      SBIA &51-VARS
      CPIA VARS
      JRC  ERR1
      STP
      IX
VALUE: LDM
      RTN

; PRINT &式 は16進2桁。下位桁は10進表示と共用
PRH:  CALL EVAL
      SWP
      CALL DIG

; 10進と16進の最後の1桁は共通
PRLAST: LP  ACC
      LDM
PRH2: CALL DIG
PRE:  DX
PRE0: IXL
      CPIA &1C
      JRZ  PR1
      DX
      RTN

; CLEAR　外のRAMを0で埋め、変数と入れ替える
HCLE: LIDP &C600
      DB   &56
      LII  &9F
      FILD

; 変数26個とC686h〜C69Fhを交換。終了時のPはCURを指し、MAINのFILMで使える
SWAPV: LIDP &C686
      LP   VARS
      LII  &19
      EXWD
      RTN

; 配列の要素Aを読む(番地の下位を次の命令に書き込む)
AX:   LIDP AX1+2
      STD
AX1:  LIDP &C600
      LDD
      IX
      RTN

; 英字のときは内部RAMの番地。次が記号ならA〜Fでも変数
OPND: IXL

; 文字コードから51hを引くと英字は0〜25だけになる。負側は8ビットで折り返す
OPD:  SBIA &51
      CPIA 26
      JRNC DIGIT
      ADIA VARS
      STP
      IXL
      TSIA &40
      JRNZ AMBIG

; ビット6が0なら16進の下位桁にはならない。右括弧だけ調べる
VTEST: CPIA &31
      LDM
      JRZ  AX
      RTN

; 関数、&、文字定数、[E]
FUNC: CPIA &99-&40
      JRZ  FKEY
      CPIA &8A-&40
      JRZ  FKEYIN
      SBIA &AE-&40
      JRZ  FRND
      DECA
      JRZ  FPEE
SPEC: LDD
      CPIA &1F
      JRZ  OPND
      CPIA &4B
      JRZ  FE
      CPIA &12
      JPNZ ERR1

; 引用符で囲んだ1文字のコードを読む。閉じ引用符を飛ばし、FE末尾のIXで次の文字へ
FCHR: IXL
      IX
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす

; [E]　定数01
FE:   LIA  1
      IX
      RTN

; 「;」で終われば、進んだカーソルを残す
PRK:  LP   PCOL
      LDM
      LP   CUR
      EXAM
      DX
      RTN

; 関数RND n　0〜n-1の乱数。n-1を覆う2^k-1のマスクをかけ、超えたら引き直す
FRND: CALL OPND
      DECA
      LP   TMP
      EXAM
      LDM
      LIB  &FF
      SC
RN1:  EXAB
      SR
      EXAB
      SL
      JRNC RN1
RN2:  LP   &13
      LDM
      SWP
      TEST 2

; 2msの印が立つまで数え、種に足す
RN3:  INCA
      TEST 2
      JRZ  RN3
      ADM
      LP   &12
      ADIM &71
      LDM
      LP   &13
      ADM
      LDM
      LP   3
      EXAB
      ANMA
      EXAB
      LP   TMP
      CPMA
      JRC  RN2
      RTN
PRD1: ANIM 0
      ADIM &40
      JR   PUTCH

; 関数PEEK n　液晶の列
FPEE: CALL OPND

; 液晶の列番号を物理番地に変換。右半分は逆順
C2D:  CPIA &3C
      JRC  C2R
      LIB  &B7
      LP   3
      SBM
      EXAB
C2R:  LIDP C2S+2
      STD
C2S:  LIDP &F800
      LDD
      DX
      IX
      RTN

; ビット6が1で57h未満なら40h〜56h。上位桁がA〜Fのときだけ数値を試す
AMBIG: CPIA &57
      JRNC VALUE
      LDP
      CPIA VARS+6
      JRNC VALUE
      DX
      ADIA 256+10-VARS
      JR   NUM

; 英字以外。11hを加えると元のコードから40hを引いた値になり、0〜9はそのまま上位桁
DIGIT: ADIA &11
      CPIA 10
      JRNC FUNC
NUM:  SWP
      LP   TMP
      EXAM
      IXL
SECOND: SBIA &40
      CPIA 10
      JRC  LOW
      SBIA &11
      CPIA 6
      JRNC QV
      ADIA 10
LOW:  ADM
      IXL

; 2桁の定数でもVTESTと同じ判定をその場で行い、添字の処理だけを共有
NTEST: CPIA &31
      LDM
      JRZ  AX
      RTN

; 関数KEY n　キーの行を1回だけ読む。80h未満はIA、80h以上はIBに出す
FKEY: CALL OPND
      LIP  &5C
      CPIA &80
      JRC  FK1
      INCP
      ANIA 7
FK1:  EXAM
      OUTA
      OUTB
      EXAB
      WAIT 8
      INA
      EXAB
      EXAM
      OUTA
      OUTB
      EXAB
      RTN

; 左60列はそのまま描画。右60列はB7hから列番号を引く。120列目以降は進めない
PUT:  LP   TMP
      EXAM
      LP   PCOL
      LDM
      CPIA &3C
      JRC  PUT1
      IF COLS - 80
      CPIA 120
      ELSE
      CPIA 80
      ENDIF
      JRNC PUR
      LIB  &B7
      LP   3
      SBM
      EXAB

; 有効な列だけIを進める。GRADの衝突はWに累積する
PUT1: INCI
      LIDP PUS+2
      STD
PUS:  LIDP &F800
      LP   CUR
      TSIM &80
      JRZ  PU2
      LP   TMP
      LDM
      EXAB
      LDD
      LP   3
      ANMA
      LP   TMP
      ORMA
      EXAB
      SBM
      LP   VW
      ORMA

; DEGはドットパターン、GRADは(元 OR ドットパターン)−(元 AND ドットパターン)がTMPにある
PU2:  LP   TMP
      MVDM
PUR:  RTN

; CALL n　カーソル(列で持つ)←5n
HCAL: LDM
      LP   CUR
      EXAM
      LDM
      RC
      SL
      SL
      ADM
      RTN

; INKEY$。Xを復帰し、項の直後を指す
FKEYIN: CAL &1ACF
      CAL  &1F44
      CAL  &1ACF
      IX
      RTN

; SQR　液晶の白黒を反転
HSQR: LIB  &F7
      LIA  &FF
      CAL  &11EE
      CALL SQ1
      LP   6
      ADIM 4
SQ1:  LIA  &3B
      PUSH
      LP   3
SQ2:  IY
      LDD
      LIB  &FF
      SBM
      MVDM
      LOOP SQ2
      RTN
      ORG &C5BA

; 1枠2バイト×11。行の先頭番地だけを保持し、行番号はプログラムを参照する。起動時に全枠を消す
CACHE: DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
