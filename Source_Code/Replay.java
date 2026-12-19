import mars.*;
import mars.mips.hardware.RegisterFile;
import java.io.*;
import java.util.*;
import java.lang.reflect.Field;
import java.nio.file.*;
class Replay {
 public static void main(String[] args) throws Exception {
  Globals.initialize(false);
  Field reader=mars.util.SystemIO.class.getDeclaredField("inputReader"); reader.setAccessible(true);
  PrintStream log=System.out;
  for(String job:Files.readAllLines(Path.of(args[0]))){
   String[] pair=job.split(" "); String id=pair[0]; String name=new File("work/"+id+".s").getAbsolutePath();
   MIPSprogram prog=new MIPSprogram();
   try{
    ArrayList<String> files=new ArrayList<>();files.add(name);
    prog.assemble(prog.prepareFilesForAssembly(files,name,null),true,false);
   }catch(ProcessingException e){log.println(id+"\tA\t"+e.errors().generateErrorReport().replaceAll("\\s+"," ").replace(name,"subject"));continue;}
   ArrayList<Field> fields=new ArrayList<>();
   for(String key:new String[]{"dataBlockTable","stackBlockTable","kernelDataBlockTable","memoryMapBlockTable"}){
    Field f=Globals.memory.getClass().getDeclaredField(key); f.setAccessible(true);
    int[][] table=(int[][])f.get(Globals.memory);
    for(int[] block:table)if(block!=null)for(int x:block)if(x!=0)throw new Exception("Nonzero initial data");
    fields.add(f);
   }
   StringJoiner results=new StringJoiner(",");
   for(String input:Files.readAllLines(Path.of("work/"+pair[1]+".in"))){
    for(Field f:fields)Arrays.fill((int[][])f.get(Globals.memory),null);
    RegisterFile.resetRegisters();RegisterFile.initializeProgramCounter(true);
    reader.set(null,null);System.setIn(new ByteArrayInputStream((input.replace(" ","\n")+"\n").getBytes()));
    ByteArrayOutputStream out=new ByteArrayOutputStream();System.setOut(new PrintStream(out));
    try{
     boolean done=prog.simulate(8192); String result=out.toString().trim();
     results.add(!done?"L":result.matches("-?[0-9]+ [0-7]")?result:"T");
    }catch(ProcessingException e){results.add("X");}
   }
   log.println(id+"\tOK\t"+results);
  }
  System.exit(0);
 }
}
