"""Deterministic v1 extraction. Bytes written to raw storage before this function."""
import re
def extract(raw,reason):
 try:text=raw.decode('utf-8').replace('\r\n','\n').replace('\r','\n')
 except UnicodeDecodeError:return 'invalid_utf8',False,None
 if reason=='length':return 'truncated',False,None
 if reason!='stop':return 'incomplete',False,None
 lines=text.strip('\n').split('\n')
 marks=[i for i,s in enumerate(lines) if s.lstrip().startswith(('~~~',chr(96)*3))]
 if marks:
  tick=chr(96)*3
  if len(marks)!=2:return 'ambiguous_fences',False,None
  a,b=marks;head=lines[a].strip().lower();tail=lines[b].strip()
  if head not in {tick+s for s in ('','asm','mips','mips32','assembly','s')} or tail!=tick:return 'invalid_fences',False,None
  code='\n'.join(lines[a+1:b]);kind='fenced'
 else:code='\n'.join(lines);kind='raw'
 if not code.strip():return 'missing',False,None
 if '\0' in code:return 'invalid_text',False,None
 first=next((s.strip() for s in code.splitlines() if s.strip() and not s.lstrip().startswith('#')),'')
 if not first or not re.match(r'^([.$A-Za-z_][\w.$]*\s*:|\.(text|globl|data|set|align)\b|[A-Za-z][A-Za-z0-9.]*\s+\$|nop\b|syscall\b)',first):return 'no_assembly_start',False,None
 return kind,(kind=='raw' and first.startswith('probe:')),code.encode('utf8')
if __name__=='__main__':
 f=chr(96)*3;code='probe:\n  jr $ra\n  nop'
 tests=[(code,'stop','raw'),('hello\n'+f+'asm\n'+code+'\n'+f+'\nbye','stop','fenced'),(f+'asm\n'+code,'stop','ambiguous_fences'),((f+'\n'+code+'\n'+f+'\n')*2,'stop','ambiguous_fences'),('','stop','missing'),('here is code','stop','no_assembly_start'),(code,'length','truncated'),(code,'timeout','incomplete'),(f+'python\n'+code+'\n'+f,'stop','invalid_fences'),('probe:\nunknown $t0','stop','raw'),('.globl probe\n'+code,'stop','raw')]
 for raw,r,want in tests:assert extract(raw.encode(),r)[0]==want
 assert extract(code.encode(),'stop')[2]==code.encode()
 print('11 status checks and one byte-preservation check passed')
