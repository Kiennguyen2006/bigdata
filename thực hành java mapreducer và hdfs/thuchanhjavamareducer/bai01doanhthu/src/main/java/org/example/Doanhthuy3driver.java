package org.example;

import java.io.IOException;
import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;
import org.example.Doanhthumapper;
import org.example.Doanhthureducer;

public class   Doanhthuy3driver {

    public static void main(String[] args) throws Exception {
        // 1. Khởi tạo cấu hình Hadoop
        Configuration conf = new Configuration();

        // 2. Khởi tạo Job
        Job job = Job.getInstance(conf, "doanhthuy3driver");

        // 3. Khai báo class Driver
        job.setJarByClass(Doanhthuy3driver.class);

        // 4. Khai báo Mapper và Reducer
        job.setMapperClass(Doanhthuy3mapper.class);
        job.setReducerClass(Doanhthuy3reducer.class);

        // 5. Khai báo kiểu dữ liệu đầu ra của Mapper
        job.setMapOutputKeyClass(IntWritable.class);
        job.setMapOutputValueClass(DoubleWritable.class);

        // 6. Khai báo kiểu dữ liệu đầu ra của Reducer
        job.setOutputKeyClass(IntWritable.class);
        job.setOutputValueClass(DoubleWritable.class);

        // 7. Khai báo đường dẫn đầu vào và đầu ra
        FileInputFormat.addInputPath(job, new Path(args[0]));
        FileOutputFormat.setOutputPath(job, new Path(args[1]));

        // 8. Khởi chạy chương trình
        System.exit(job.waitForCompletion(true) ? 0 : 1);
    }
}
