HUONG DAN CHUNG – 15 BAI JAVA HADOOP MAPREDUCE
================================================
1) Giai nen bo bai tap. Moi thu muc BaiXX co DE_BAI.txt va file du lieu.
2) Upload du lieu tu Ubuntu/WSL len HDFS, vi du:
   hdfs dfs -mkdir -p /mapreduce/bai01/input
   hdfs dfs -put /mnt/d/duong_dan/giaodich.csv /mapreduce/bai01/input/
3) Trong IntelliJ IDEA: tao Maven project, them dependency Hadoop phu hop voi Hadoop tren Ubuntu,
   viet Mapper, Reducer, Driver. Driver dung:
   FileInputFormat.addInputPath(job, new Path(args[0]));
   FileOutputFormat.setOutputPath(job, new Path(args[1]));
4) Build JAR trong IntelliJ. Chuyen JAR sang WSL, vi du:
   cp /mnt/d/MapReduce/target/Bai01.jar ~/Bai01.jar
5) Chay tren Ubuntu:
   hadoop jar ~/Bai01.jar ten.package.Driver /mapreduce/bai01/input /mapreduce/bai01/output
   Lenh nay gia dinh Driver lay args[0] lam input, args[1] lam output.
6) Xem ket qua:
   hdfs dfs -ls /mapreduce/bai01/output
   hdfs dfs -cat /mapreduce/bai01/output/part-r-00000
7) Chay lai can xoa output cu:
   hdfs dfs -rm -r /mapreduce/bai01/output

LUU Y:
- Hadoop TextInputFormat mac dinh dua vao Mapper: key LongWritable (offset byte), value Text (mot dong).
- CSV co header: can bo qua header. Moi file CSV co header rieng.
- Du lieu CSV bo nay khong co dau phay nam ben trong truong duoc quote; split(",") phu hop de luyen tap.
  Du an that nen dung CSV parser.
- File CSV dung UTF-8 BOM; neu BOM lam loi header, xu ly ky tu BOM hoac bo qua header.
- Khong can upload JAR len HDFS. Chay JAR tu Ubuntu bang hadoop jar.
- Hadoop/MapReduce tu doc input tu HDFS; khong tu viet code doc tung DataNode.
- Bai 15 gom hai file, thuc hanh MultipleInputs hoac nhieu Job de join.
- Neu WSL chi co mot DataNode, MapReduce van chay nhung chua the kiem thu kha nang du phong nhieu may.
