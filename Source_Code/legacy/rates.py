import fonts
import csv,os
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor
os.chdir(Path(__file__).resolve().parent)
a=list(csv.DictReader(open('results/slots.csv')))
c=Canvas('../Paper_Source/rates.pdf',initialFontName='ChartRegular',pagesize=(250,112))
def text(x,y,s,b=False):
 c.setFont('ChartBold' if b else 'ChartRegular',8)
 c.setFillColor(HexColor('#173550'));c.drawString(x,y,s)
for j,h in enumerate(['Setting','Assembled','Ordinary','+ Targeted','Full bank']):text([0,60,110,155,205][j],104,h,True)
for i,r in enumerate(list(csv.DictReader(open('results/summary.csv')))[:-1]):
 y=90-i*12-(5 if i>=3 else 0)
 k=r['config'];text(0,y,k.replace('_',' ').replace('Qoff','Q8192 off').replace('Q4096','Q4096 on').replace('Q8192','Q8192 on') if k!='Qoff' else 'Q8192 off')
 if i==3:c.line(0,y+10,249,y+10)
 for j,n in enumerate([int(r[t]) for t in ('assembled','ordinary_pass','all11_pass')]+[sum(x['config']==k and x['ordinary']+x['targeted']+x['random']=='P'*267 for x in a)]):
  x=60+j*48;c.setFillColor(HexColor('#E5EBEF'));c.rect(x,y-3,41,2,fill=1,stroke=0)
  c.setFillColor(HexColor('#007568' if i>=3 else '#274962'));c.rect(x,y-3,41*n/300,2,fill=1,stroke=0);text(x,y,f'{n/3:.1f}%')
c.save()
c=Canvas('../Paper_Source/path.pdf',initialFontName='ChartRegular',pagesize=(250,39))
for i,(s,t) in enumerate(zip(['Fetch','Read regs','ALU','Data read','Write reg'],[200,100,200,200,100])):
 x=i*51;c.setFillColor(HexColor('#173550' if i!=3 else '#007568'));c.roundRect(x,12,46,24,2,stroke=0,fill=1)
 c.setFillColorRGB(1,1,1);c.setFont('ChartBold',8);c.drawCentredString(x+23,26,s);c.setFont('ChartRegular',8);c.drawCentredString(x+23,16,str(t)+' ps')
 if i<4:c.line(x+46,24,x+51,24)
 text(x+7,2,str(sum([200,100,200,200,100][:i+1]))+' ps')
c.save()
