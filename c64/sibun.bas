10 rem sibun romanum - (c) 2019-2026 andreas strauch - mit license
20 dim f(24),s(24),u(4),n$(7)
30 for i=0 to 7:read n$(i):next
40 data n,i,ii,iii,iv,v,vi,vii
50 poke 53280,11:poke 53281,0:x=rnd(-ti):m=1
100 for i=0 to 24:f(i)=int(rnd(1)*5)+1:s(i)=0:next
110 for i=1 to 4:u(i)=0:next
120 j=0:c=12:w=0:r=int(rnd(1)*4)+1:print chr$(147)
130 gosub 1000
200 get k$:if k$="" then 200
210 if k$=chr$(145) and c>4 then c=c-5
220 if k$=chr$(17) and c<20 then c=c+5
230 if k$=chr$(157) and c-int(c/5)*5>0 then c=c-1
240 if k$=chr$(29) and c-int(c/5)*5<4 then c=c+1
250 if k$=chr$(13) or k$=" " then gosub 2000
260 if k$>="1" and k$<="4" then gosub 3000
270 if k$="r" then m=1-m
280 if k$="n" then 100
290 if k$="q" then print chr$(147);chr$(154):end
300 goto 130
1000 y=0:x=10:gosub 5000:print chr$(158);"s i b u n   r o m a n u m"
1010 for i=0 to 24
1020 y=2+int(i/5)*3:x=7+(i-int(i/5)*5)*5
1030 co$=chr$(155):if f(i)<>7 then 1070
1040 if s(i)=0 then co$=chr$(30)
1050 if s(i)=1 then co$=chr$(149)
1060 if s(i)=2 then co$=chr$(28)
1070 v=f(i):gosub 4000
1080 a$=" ":b$=" ":if i=c then a$=">":b$="<"
1090 gosub 5000:print co$;chr$(18);a$;t$;b$;chr$(146)
1100 y=y+1:gosub 5000:print co$;chr$(18);"     ";chr$(146)
1110 next
1120 y=18:x=7:gosub 5000:print chr$(158);
1130 if w=1 then print "victory! press n.       ":goto 1160
1140 v=r:if j>0 then v=j
1150 gosub 4000:print "next: ";t$;"          "
1160 y=20:gosub 5000:print chr$(5);"jokers: ";
1170 for n=1 to 4:v=n:gosub 4000
1180 if u(n)=1 then t$="   "
1190 if j=n then print chr$(18);
1200 print t$;chr$(146);" ";:next
1210 y=22:x=1:gosub 5000:print chr$(155);"crsr move  return place  1-4 joker"
1220 y=23:gosub 5000:print "r numerals  n new game  q quit"
1230 return
2000 if f(c)=7 or w=1 then return
2010 v=r:if j>0 then v=j
2020 h=c:a=v:gosub 2500
2030 a=int(v/2):if v=3 then a=2
2040 if a=0 then 2090
2050 if c>4 then h=c-5:gosub 2600
2060 if c<20 then h=c+5:gosub 2600
2070 if c-int(c/5)*5>0 then h=c-1:gosub 2600
2080 if c-int(c/5)*5<4 then h=c+1:gosub 2600
2090 if j>0 then u(j)=1
2100 j=0:r=int(rnd(1)*4)+1:w=1
2110 for i=0 to 24:if f(i)<>7 then w=0
2120 next:return
2500 f(h)=f(h)+a:if f(h)>7 then f(h)=0
2510 s(h)=0:return
2600 if f(h)<>7 then 2500
2610 if s(h)<2 then s(h)=s(h)+1:return
2620 f(h)=0:s(h)=0:return
3000 n=val(k$):if u(n)=1 or w=1 then return
3010 if j=n then j=0:return
3020 j=n:return
4000 t$=n$(v):if m=0 then t$=mid$(str$(v),2)
4010 t$=left$(t$+"   ",3):return
5000 poke 781,y:poke 782,x:poke 783,0:sys 65520:return
