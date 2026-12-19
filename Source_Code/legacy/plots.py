import fonts
import csv,os
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor
os.chdir(Path(__file__).resolve().parent)
navy='#183D61';teal='#00786D';amber='#AD471B'
def text(x,y,s,sz=8,col=navy,b=False):
 c.setFillColor(HexColor(col));c.setFont('ChartBold' if b else 'ChartRegular',sz);c.drawString(x,y,s)
def line(x,y,a,b,col,w=1):
 c.setStrokeColor(HexColor(col));c.setLineWidth(w);c.line(x,y,a,b)
c=Canvas('../Paper_Source/budget.pdf',initialFontName='ChartRegular',pagesize=(250,135))
d=list(csv.DictReader(open('results/prefix.csv')))
for y in [30,50,70,90]:
 text(4,y+2,str(y));line(21,y+5,240,y+5,'#DAE3EA',.5)
for i in range(8):text(23+30*i,19,str(i+1))
text(88,4,'Additional inputs',9);text(2,121,'Detected responses',9,navy,True)
for k,col,label,tx in [('target',teal,'Targeted',111),('random_mean',amber,'Random mean',179)]:
 text(tx,121,label,8,col,True)
 pts=[(25+30*i,5+float(r[k])) for i,r in enumerate(d)]
 for (x,y),(a,b) in zip(pts,pts[1:]):line(x,y,a,b,col,1.6)
 for x,y in pts:
  c.setFillColor(HexColor(col))
  if k=='target':c.circle(x,y,2.5,stroke=0,fill=1)
  else:c.rect(x-2.2,y-2.2,4.4,4.4,stroke=0,fill=1)
c.save()
c=Canvas('../Paper_Source/difference.pdf',initialFontName='ChartRegular',pagesize=(250,132))
text(0,121,'Random detects more',8,amber,True);text(151,121,'Targeted detects more',8,teal,True)
x=lambda v:113+v*22
for i in [-2,-1,0,1,2,3,4]:
 text(x(i)-3,16,str(i));line(x(i),28,x(i),111,navy if not i else '#DDE5EB',.7)
for y,(title,l,m,u) in zip([85,51],[('API',-.59186,1.22001,3.13793),('Chat',0,0,0)]):
 text(0,y-3,title,9,navy,True);line(x(l),y,x(u),y,navy,1.5)
 for j in [l,u]:line(x(j),y-4,x(j),y+4,navy,1.4)
 c.setFillColor(HexColor(teal));c.circle(x(m),y,3.4,stroke=0,fill=1)
 text(x(m)-7,y+8,'%.2f'%m,8,navy,True)
text(27,2,'Targeted minus random (percentage points)',9)
c.save()
