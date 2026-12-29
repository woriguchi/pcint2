# title: CAVE LINE 45(PC-インタープリタ2、横スクロール)
# model: 1245
# norom: basic
# hex: pcint2.hex
# pad: dpup=8 dpdown=2 start=ENTER back=BRK
# arrows: 8246
# run: RUN 900
# help: ↑(8)で上、↓(2)で下。1押しで1段。3点の機体を壁に当てずに進む。最後に距離を4桁で表示。キーを押すとBASICへ。
1 CLEAR COS I10 I)78,71,63,47,0F T12 P8
2 GRAD 9,P,P,P
3 FOR 5 K KEY 84 AND 6 LEFT$ T) GRAD 8,P,P,P
4 IF K<>M IF K=2 IF P>1 PP/2
5 IF K<>M IF K=4 IF P<40 PP*2
6 MK W0 GRAD 9,P,P,P IF W>0 GOTO 20
7 DMS 1 NEXT R RND 2
8 IF R=0 IF T>10 TT-1
9 IF R=1 IF T<14 TT+1
10 GOTO 3
20 BEEP 30,18 WAIT 70 COS PRINT "GAME OVER" CALL 0B PRINT &Y CALL 0D PRINT &Z STOP END
900 "A" CALL &C300
