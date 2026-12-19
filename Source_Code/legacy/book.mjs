import {Workbook,SpreadsheetFile} from '@oai/artifact-tool'
import fs from 'node:fs/promises'
const data=JSON.parse(await fs.readFile('workbook.json')),w=Workbook.create()
for(const [name,rows] of Object.entries(data)){
 let sh=w.worksheets.add(name), n=rows.length,m=rows[0].length
 let all=sh.getRangeByIndexes(0,0,n,m);all.values=rows;sh.showGridLines=false
 all.format.font={size:10,color:'#16344B'};all.format.rowHeight=17
 for(let j=0;j<m;j++)sh.getRangeByIndexes(0,j,1,1).format.columnWidth=Math.max(13,Math.min(name==='Guide'?120:48,4+Math.max(...rows.map(r=>String(r[j]??'').length))))
 let header=sh.getRangeByIndexes(0,0,1,m);header.format={fill:'#17344E',font:{bold:true,color:'#FFFFFF',size:10},rowHeight:25}
 sh.getRangeByIndexes(1,0,n-1,1).format.fill='#DCEFEF'
 sh.freezePanes.freezeRows(1)
 if(name==='Overview'){
 sh.getRange('A10:K10').format={fill:'#166560',font:{color:'#FFFFFF',bold:true}}
 sh.getRange('B10:K10').formulas=[Array.from('BCDEFGHIJK',c=>'=SUM('+c+'2:'+c+'9)')]
 sh.getRange('K2:K10').setNumberFormat('0.00')
 for(const [i,t] of ['MIPS32   /   Which tests find wrong results?','Compare GPT batches and API calls separately. Start with Guide and Detection.','Ordinary and All 11 count clean passes. Targeted and Random mean count detections within Paired.','Each row represents ten attempts on 30 tasks. The total row describes coverage across protocols.'].entries()){let r=sh.getRange('A'+(12+i)+':K'+(12+i));r.merge();r.values=[[t]];r.format.font={bold:i===0,color:'#164D64',size:i===0?13:10};r.format.rowHeight=22}
 }
 if(name==='Detection')sh.getRange('E2:J4').setNumberFormat('0.00')
}
w.recalculate();let output=await SpreadsheetFile.exportXlsx(w);await output.save('../MIPS_Results.xlsx')
