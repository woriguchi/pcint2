# title: CAVE LINE 45(PC-インタープリタ2、横スクロール)
# model: 1245
# norom: basic
# hex: pcint2.hex
# pad: dpup=8 dpdown=2 start=ENTER back=BRK
# arrows: 8246
# run: RUN 900
# help: ↑(8)で上、↓(2)で下。1押しで1段。3点の機体を壁に当てずに進む。最後に距離を4桁で表示。キーを押すとBASICへ。
1 CLEAR COS I10 I)78,71,63,47,0F T12 P08
2 GRAD 09,P,P,P
3 FOR 05 K KEY 84 AND 06 LEFT$ T) GRAD 08,P,P,P
4 IF K<>M IF K=02 IF P>01 PP/02
5 IF K<>M IF K=04 IF P<40 PP*02
6 MK W00 GRAD 09,P,P,P IF W>00 GOTO 20
7 DMS 01 NEXT R RND 02
8 IF R=00 IF T>10 TT-01
9 IF R=01 IF T<14 TT+01
10 GOTO 03
20 BEEP 30,18 WAIT 70 COS PRINT "GAME OVER" CALL 0B PRINT &Y CALL 0D PRINT &Z STOP END
900 "A" CALL &C300
