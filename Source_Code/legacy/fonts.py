from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from pathlib import Path
import os
root=Path(os.getenv('LIBERATION_FONTS','/usr/share/fonts/truetype/liberation'))
for weight in ['Regular','Bold']:
 pdfmetrics.registerFont(TTFont('Chart'+weight,str(root/('LiberationSans-'+weight+'.ttf'))))
