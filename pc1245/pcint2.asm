FAST  EQU 1            ; 1ならNEXTも直接判定。0なら表に戻して1バイト節約
COLS  EQU 80           ; 液晶の列数。120にするとPC-1250用になる
      IF COLS - 120
      IF FAST
# title: PC-インタープリタ2 PC-1245 974 B
      ELSE
# title: PC-インタープリタ2 PC-1245 プログラム513バイト版 973 B
      ENDIF
# model: 1245
# PiO 1986年8月号「PC-インタープリタ」(Fan_PC-1251氏作)をもとにしたpcint2の1245版。
      ELSE
# title: PC-インタープリタ2 PC-1250 974 B
# model: 1250
# PiO 1986年8月号「PC-インタープリタ」(Fan_PC-1251氏作)をもとにしたpcint2の1250版。
      ENDIF
; CALL &C300 で開始。C303は内部用。
; 00)〜85) はC600〜C685、86)〜9F) は変数A〜Z。
ACC   EQU &0E          ; 式の値。0C・0Dを分岐先に空けておく
REL   EQU &0F          ; IFの比較記号。左辺だけをスタックに積む
TMP   EQU &0A          ; M。項の作業用。INKEY$も使う
IDX   EQU &0B          ; N。配列の連続代入で次の添字を持つ
PCOL  EQU 0            ; I。液晶に次に書く列
VARS  EQU &20          ; 変数A〜Z
VW    EQU VARS+22      ; 変数W
VZ    EQU VARS+25      ; 変数Z
CUR   EQU &3A          ; カーソルの列。ビット7はGRADの印
FTOP  EQU &3B          ; FORの戻る位置(2バイト)
FCNT  EQU &3D          ; FORの残り回数
GSP   EQU &3E          ; GOSUBの段の数×2
GSTK  EQU &3F          ; GOSUB の戻り番地 2バイト×3段
      ORG &C203-FAST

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

; CLEAR　外のRAMを0で埋め、変数と入れ替える
HCLE: LIDP &C600
      DB   &56
      LII  &9F
      FILD

; 変数26個を外部RAMと交換。EXWDの後でPはCURを指す。単独で呼び出さない
CLOSE: LIDP &C686
      LP   VARS
      LII  &19
      EXWD
      RTN

; XをYに退避。一度キーを離し、次に押すまで待つ。
HSTO: CAL  &1177
STO0: CAL  &1F44
      JRC  STO0
STO1: CAL  &1F44
      JRNC STO1
      JR   X1CR

; FORは1段。J=1でXの2バイトをFTOPへ転送する。ROMのRTNから直接呼び元に戻る。
HFOR: LDM
      LP   FCNT
      EXAM
      LP   FTOP
      JP   &1178

; 命令を預け、先頭の式を評価する。Xを1字戻し、命令そのものを2番目の表で引く。
WITH: PUSH
      CALL EVAL
      POP
      DX
      PTC  9,HLET
      DTC
      DB   &D7,hi(HGOT),lo(HGOT)
      DB   &D8,hi(HGSB),lo(HGSB)
      DB   &D1,hi(HFOR),lo(HFOR)
      DB   &C9,hi(HCAL),lo(HCAL)
      DB   &DB,hi(HBEE),lo(HBEE)
      DB   &AD,hi(HDMS),lo(HDMS)
      DB   &95,hi(HWAI),lo(HWAI)
      DB   &8C,hi(HLEF),lo(HLEF)
      DB   &8D,hi(HRIG),lo(HRIG)
      DB   hi(ERR1),lo(ERR1)

; 添字をNに保存して右辺を計算する
HLTI: POP
      STP
      LDM
      LP   IDX
      EXAM
      IXL
      CALL ASG

; 値を退避して次の添字を準備。MAPの桁借りで外部への書き込みと内部変数への代入を分ける
LI2:  PUSH
      LP   IDX
      LDM
      INCN
      CALL MAP
      POP
      JRC  LIEXT
      EXAM
      DB   &02             ; LIAで次のSTDを読み飛ばす
LIEXT: STD
LIDONE:
      DX
      IXL
      CPIA &1B
      JRNZ NEXTD
      CALL EVAL
      JR   LI2

; PRINT 文字列または2桁の16進数。& は項を読む処理で飛ばせる
HPRI: LP   CUR
      LDM
      LP   PCOL
      EXAM
PR1:  IXL
      CPIA &12
      JRZ  PRS
PRH:  CALL EVALD
      DX
      SWP
      CALL PRH2
      LP   ACC
      LDM

; 上位・下位で共用。0〜9は40hから、A〜Fはさらに7を足してPUTCHへ。
PRH2: ANIA &0F
      ADIA &40
      CPIA &4A
      JRC  PUTCH
      ADIA 7

; XをYに退避し、ROMの字体を5列描画。X1CRで復帰する。
PUTCH: CAL &1177
      CAL  &1FBC
      LIA  4
      PUSH
PC1:  IXL
      CALL PUT
      LOOP PC1

; YからXへ戻して、ROMのRTNを利用する。STOPからもここへ来る。
X1CR: JP   &1172

; コロンを飛ばす。00は行末、注釈の引用符12hは11hとして表に渡す。
LOWN: CPIA &1D
      JRZ  NEXT
      DECA
      JRC  NEOL

; IF、GRADの後、FASTならNEXTを先に調べ、続いてDEGを判定する。
TOK:
      PTC  11-FAST,XQ1
      CPIA &D0
      JRZ  HIF
      CPIA &C0
      JRZ  HGRA
      IF FAST
      CPIA &D5
      JRZ  HNEX
      ENDIF
      CPIA &AC
      JRZ  HDEG
      IF FAST
      DTC
      ELSE
      DTC
      DB   &D5,hi(HNEX),lo(HNEX)
      ENDIF
      DB   &86,hi(SKN),lo(SKN)
      DB   &DE,hi(HRET),lo(HRET)
      DB   &11,hi(SKN),lo(SKN)
      DB   &C1,hi(HPRI),lo(HPRI)
      DB   &A1,hi(HCOS),lo(HCOS)
      DB   &D2,hi(HLET),lo(HLET)
      DB   &C5,hi(HCLE),lo(HCLE)
      DB   &D6,hi(HSTO),lo(HSTO)
      DB   &D4,hi(HEND),lo(HEND)
      DB   &87,hi(HSQR),lo(HSQR)
      DB   hi(WITH),lo(WITH)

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

; INKEY$。XはYに退避。キー読み出しが使うK〜Mに分岐先、ACC、描画位置を置かない。
FINK: CAL  &1177
      CAL  &1F44
      CAL  &1172
      IX
      RTN
      ORG &C300

; 変数を交換し、CUR〜GSPを0にする。先頭行の番地を全枠に入れ、プログラムの直前へ戻る。
MAIN: CAL  &11E0
      CALL CLOSE
      DB   &56
      LII  4
      FILM
      CAL  &118F
      IX
      CAL  &1200
      CAL  &1195
      CAL  &118F

; 終端FFなら終了。行番号を飛ばす。
NEOL: IXL
      INCA
      JRZ  HEND
      IX

; 次の文へ。命令の処理がRTNで戻る所
XQ1:  TEST 8
      JRNZ BRK
NEXT: IXL

; 先読みした命令・英字は直接処理。コロン、行末、注釈はLOWNへ。
NEXTD: CPIA &6B
      JRNC TOK
      CPIA &51
      JRC  LOWN

; 左辺を内部RAMの番地に変換し、直後の ) で配列代入に切り替える
LETV: SBIA &51-VARS
      PUSH
      IXL
      CPIA &31
      JRZ  HLTI
      CALL ASG
      EXAB
      POP
      STP
      EXAB
      EXAM
      LDD
      JR   NEXTD

; END
HEND: CALL CLOSE
      JR   EXIT
HGRA: LP   CUR
      ORIM &80

; 描画先の列をIに置く。引数の式を評価している間も保持する。
HDEG: CALL EVAL
      LP   PCOL
      EXAM
      JR   DG0
PRS:  IXL
      CPIA &12
      JRZ  HLET
      CPIA 0
      JRZ  DXR
      CALL PUTCH
      JR   PRS

; BEEP 高さ,長さ。IXでカンマへ進む。Iに高さを置き、長さを評価する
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

; 1列ずつ式を評価して送る。DXとIXLで次のカンマを確認する。
DGR:  CALL EVAL
      CALL PUT
DG0:  DX
      IXL
DG1:  CPIA &1B
      JRZ  DGR
DGX:  LP   CUR
      ANIM &7F
      DX
      RTN

; SQR　79列目から0列目まで。LOOPのカウンタがそのまま列番号になる。
; 最初に右側を処理するので、C2DのLP 3でPはBを指す。左側ではそのPを保つ。
; 1列分の8ビットをFFhから引き、同じ番地に戻す。W、カーソル、Xは不変。
      IF COLS - 120
HSQR: LIA  79
      ELSE
HSQR: LIA  119
      ENDIF
      PUSH
SQ1:  POP
      PUSH
      CALL C2D
      LDD
      LIB  &FF
      SBM
      MVDM
      LOOP SQ1
      RTN

; NEXT
HNEX: LP   FCNT
      LDM
      DECA
      JRC  HLET
      EXAM
      LIQ  FTOP
      JR   XQ

; 左辺だけを積み、比較記号をRELに保存。右辺を計算し、POPした左辺とACCを比べる。
HIF:  CALL EVAL
      PUSH
      LDD
      CPIA &32
      JRC  ERR1
      LP   REL
      EXAM
      CALL EVAL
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

; 偽のIF、NOT、注釈を次のNOTか行末まで飛ばす。
SKN:  IXL
      DECA
      JRC  DXR
      CPIA &85
      JRNZ SKN
      RTN
AIN:  CPIA &A0
      JRNC ERR1
      SBIA &86-VARS
      STP
      RTN

; 項をAに読む。XとDPは次の1文字を指して戻る。40hと11hを順に引いて数字と英字を変換する
OPND: IXL
OPD:  SBIA &40
      CPIA 10
      JRC  NUM
      SBIA &11
      CPIA 6
      JRC  AF
      CPIA &1A
      JRC  VAR

; ここでは元の文字から51hを引いた値。AEとAFは連続するので、DECA後はAFを基準に判定する
OP5:  CPIA &99-&51
      JRZ  FKEY
      CPIA &8A-&51
      JRZ  FINK
      SBIA &AE-&51
      JRZ  FRND
      DECA
      JRZ  FPEE
      CPIA &1F+256-&AF
      JRZ  OPND
      CPIA &4B+256-&AF
      JRZ  FE
      CPIA &12+256-&AF
      JRNZ ERR1

; "c　文字コード
FCHR: IXL
      IX
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす

; [E]　定数01
FE:   LIA  1
      IX
      RTN

; 変数X・Y・Zを6桁の10進数として、2桁分を加算する。
HDMS: LDM
      LP   VZ
      LII  2
      ADN
      RTN

; BRKで止める。止めた行の番号を1Eh・1Fhに書いてBASICへ戻る
BRK:  CALL CLOSE

; E0h以上のバイトは行の頭だけにある。後ろへ探す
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

; 機械語を呼び出したときのスタック位置に戻す。
EXIT: LIA  &58
      STR
      RTN

; 00〜85はC=1、DP=C600+添字、P=TMP。86〜9FはC=0でPが変数を指す。A0以上はエラー1
MAP:  CPIA &86
      JRNC AIN

; AX1の下位1バイトを設定し、外部の値をTMPに読む。MAPの桁借りを保つ
AEX:  LIDP AX1+2
      STD
AX1:  LIDP &C600
      LP   TMP
      MVMD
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
HLET: RTN

; 2文字目が16進数字でなければ1文字目に戻る。A〜Fは変数、1桁の数字はエラー1
QV:   DXL
      SBIA &51
      JRC  ERR1

; 0〜25を内部RAMのA〜Zの位置に変換する
VAR:  ADIA VARS
      STP
      JR   VREAD

; 左右が等しい場合。32,33,34,82,83,84に1Chを足すと4E,4F,50,9E,9F,A0。
; ビット4は =, >=, <= のときだけ1。4回のSLでCへ送る。
IFE:  ADIA &1C
      SL
      SL
      SL

; 不一致の = と <> はここから入り、元のビット7をCに送る。
HIGH: SL
      JRNC SKN

; 成り立つ。THENがあれば飛ばす
IFT:  LDD
      CPIA &92
      JRNZ DXR
      RTN

; 関数PEEK n　液晶の列
FPEE: CALL OPND
      CALL C2D
      LDD
      DX
      IX
      RTN

; 1C・1Dに分岐元が残っているのでXへ戻してエラー4。
GOE:  CAL  &1ACF
      JR   ERR4

; WAIT n　4ms×n。待つあいだもBRKを見る
HWAI: LDM
      PUSH
      DB   &10             ; LIDPのコード。次の2バイトを読み飛ばす
WA1:  CAL  &110F
WA2:  TEST 8
      JRNZ BRK
      LOOP WA1
      RTN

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
      CALL CLOSE
      CALL FIXC
      LIP  &58
      ADIM 1
      SC
      JR   EXIT

; 列3Bまではそのまま。3CからはB7から引いて右側の逆順の番地に直す
C2D:  CPIA &3C
      JRC  C2R
      LIB  &B7
      LP   3
      SBM
      EXAB

; C2Sの下位1バイトだけを差し替える。書く先はpcint2の中で、上位F8は固定
C2R:  LIDP C2S+2
      STD
C2S:  LIDP &F800
      RTN

; A〜Fを10〜15に直して数字と合流する
AF:   ADIA 10

; 上位桁をTMPに移す。2文字目から40hを引き、0〜9ならLOWへ。
; それ以外はさらに11hを引いてA〜Fを調べる。負の値は8ビットで折り返す。
NUM:  SWP
      LP   TMP
      EXAM
      IXL
      SBIA &40
      CPIA 10
      JRC  LOW
      SBIA &11
      CPIA 6
      JRNC QV
      ADIA 10

; 下位桁を加え、変数と同じ後続判定に進む。
LOW:  ADM

; 後続が ) なら添字としてもう1回読む。演算子の判定はEV2で行う。
VREAD: IXL
      CPIA &31
      LDM
      JRZ  AX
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
      DECP
      ADIM &71
      LDM
      INCP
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

; 右辺の配列。MAPが選んだ位置をVREADで読む。
AX:   CALL MAP
      JR   VREAD
EDIV: CALL OPND
      CPIA 0
      JRZ  ERR2
      LIB  &FF
      LP   ACC
DV:   INCB
      SBM
      JRNC DV
      EXAB
      EXAM
      JR   EV2

; 1ドット左へ。右端のF868から20列、続けて60列。回数は組数から1を引き、後半から積む
      IF COLS - 120
HLEF: LIA  29
      PUSH
      LIA  9
      PUSH
      LIA  &68
      ELSE
HLEF: LIA  29
      PUSH
      LIA  29
      PUSH
      LIA  &40
      ENDIF
      JR   HSCR

; 外れた行の終わりを探す。直後のGO3で次の行の番号を調べる。
GO2:  IXL
      DECA
      JRNC GO2
GO3:  IXL
      INCA
      JRZ  GOE
      IXL
      CPMA
      JRNZ GO2

; 検索と記録の命中で共用。行頭を1200hで1枠目に写し、IXで行番号の下2桁に戻る。
HIT:  DX
      CAL  &1200
      IX
      RTN

; 乗算。右項をB、左項をAに置く。SBMでACCから左項自身を引き、積と桁借りを同時に0にする。
EMUL: CALL OPND
      LP   ACC
      EXAB
      LDM
      SBM

; 左項の最下位ビットが1なら右項を加算後、RCで桁上がりを消す。0ならすでにC=0。
ML:   SR
      EXAB
      JRNC ML1
      ADM
      RC

; 右項を倍にする。左項が残っていれば続ける。CPIA 0で次のSRのCも0になる。
ML1:  SL
      EXAB
      CPIA 0
      JRNZ ML
      JR   EV2

; COS　60列と20列を消し、最後にAの00hをCURへ移す
HCOS: LIDP &F800
      DB   &56
      LII  &3B
      FILD
      LIDL &40
      FILD
      LP   CUR
      EXAM
      RTN

; GOSUBは3段。4段目はエラー5。ROMの1178hでXを保存し、そのままGOTOへ進む。
HGSB: LP  GSP
      LDM
      CPIA 6
      JRZ  ERR5
      ADIM 2
      ADIA GSTK
      STP
      CAL  &1178
HGOT:

; 1ACFhでXと1C・1Dを交換。1枠目の行頭からIXLで下2桁を読み、ACCと比較。
; 外れたらDXで行頭に戻し、1195hでXと0C・0Dを交換。古い1枠目が2枠目に移る。
GO1:  CAL  &1ACF
      LP   ACC
      IXL
      CPMA
      JRZ  HIT
      DX
      CAL  &1195
      LP   ACC
      IXL
      CPMA
      JRZ  HIT
      CAL  &118F
      LP   ACC
      JR   GO3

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

; 35hを引いた続き。ANDとORは合計81hを引くと0と4になる。
EV3:  SBIA 2
      JRC  EVP
      JRZ  EMUL
      DECA
      JRZ  EDIV
      SBIA &49
      TSIA &FB
      JRNZ EVX
EVA:  SR
      SR
EVP:  ADIA &46
      LIDP EVO
      STD
      CALL OPND
      LP   ACC
EVO:  ADM
      JR   EV2

; 1ドット右へ。左端のF800から60列、続けて20列
      IF COLS - 120
HRIG: LIA  9
      ELSE
HRIG: LIA  29
      ENDIF
      PUSH
      LIA  29
      PUSH
      CLRA

; Yを先頭の1つ手前に置く。最初にAが持つのは端から入るドットパターン
HSCR: LIB  &F8
      CAL  &11F5
      LP   ACC
      LDM

; 1列目の旧値をACCに取り、Aを書く。2列目の旧値をAに取り、ACCを書く。次もAから始められる
LF1:  IY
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

; 後半は逆順。同じAを持ち越すので60列と20列の境目も1ドットつながる
LF2:  DY
      MVMD
      STD
      DY
      LDD
      MVDM
      LOOP LF2
      RTN

; 変数と配列の代入で等号を省いたときは、先読みした右辺の先頭をEVALDに渡す
ASG:  CPIA &34
      JRNZ EVALD

; 式の値をACCに置く。復帰時にXとDPは式の直後を指す
EVAL: IXL
EVALD: CALL OPD
      LP   ACC
      EXAM

; 35hを引いてA0hとのANDが0になるのは元の35〜54hと75〜94h。
; 四則とAND・ORだけをEV3で選ぶ。直結した命令の多くはここで抜ける。
EV2:  LDD
      SBIA &35
      TSIA &A0
      JRZ  EV3
EVX:  LDM
      RTN

; 80列を越えた部分は捨てる。GRADでは液晶を1回だけ読み、重なりをB、ORをTMPに作る。ORから重なりを引くとXORになる
PUT:  LP   TMP
      EXAM
      LP   PCOL
      LDM
      IF COLS - 120
      CPIA 80
      ELSE
      CPIA 120
      ENDIF
      JRNC PUR
      INCI
      CALL C2D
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
PU2:  LP   TMP
      MVDM
PUR:  RTN
