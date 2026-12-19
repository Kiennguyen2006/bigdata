package org.example;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class test2driver {

    public static void main(String[] args) throws Exception {

        // 1. Khởi tạo cấu hình Hadoop
        Configuration conf = new Configuration();

        // 2. Khởi tạo Job
        Job job = Job.getInstance(conf, "BaiTapMapReduce");

        // 3. Khai báo class Driver
        job.setJarByClass(test2driver.class);

        // 4. Khai báo Mapper và Reducer
        job.setMapperClass(test2mapper.class);
        job.setReducerClass(test2reducer.class);

        // 5. Khai báo kiểu dữ liệu đầu ra của Mapper
        job.setMapOutputKeyClass(Text.class);
        job.setMapOutputValueClass(IntWritable.class);

        // 6. Khai báo kiểu dữ liệu đầu ra của Reducer
        job.setOutputKeyClass(Text.class);
        job.setOutputValueClass(IntWritable.class);

        // 7. Kiểm tra tham số
        if (args.length != 2) {
            System.err.println("Cach dung: test2driver <input> <output>");
            System.exit(1);
        }

        // 8. Khai báo đường dẫn đầu vào và đầu ra
        FileInputFormat.addInputPath(job, new Path(args[0]));
        FileOutputFormat.setOutputPath(job, new Path(args[1]));

        // 9. Khởi chạy chương trình
        System.exit(job.waitForCompletion(true) ? 0 : 1);
    }
}