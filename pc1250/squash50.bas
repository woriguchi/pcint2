# title: SQUASH 50(PC-インタープリタ2、壁打ち)
# model: 1250
# norom: basic
# hex: pcint2.hex
# pad: dpup=8 dpdown=2 start=ENTER back=BRK
# arrows: 8246
# run: RUN 900
# help: ↑・↓(8・2)でラケットを上下。壁から返る玉を打つ。まん中は打ち返した数で、玉が上を通っても消えない
1 CLEAR:COS:I)=1,2,4,8,10,20,40,20,10,8,4,2
2 P=4:U=4:D=2:DEG 6A,7F:GOSUB 20
3 "RACKET
4 K=KEY 84:IF K AND 2>0 THEN IF P>1 THEN P=P/2
5 IF K AND 4>0 THEN IF P<10 THEN P=P*2
6 DEG 0,7*P
7 "BALL
8 GRAD U,Q:U=U+D:F=F+1:IF F=0C THEN F=0
9 Q=F):GRAD U,Q:IF U=68 THEN D=FE:F=RND 0B:BEEP 4,4
10 IF U>2 THEN GOTO 3
11 IF 7*P AND Q>0 THEN D=2:BEEP 8,4:DMS 1:GOSUB 20:GOTO 3
12 SQR:BEEP 40,20:SQR:STOP:GOTO 1
19 "SCORE
20 CALL 0A:PRINT Z:RETURN
900 "A" CALL &C300
