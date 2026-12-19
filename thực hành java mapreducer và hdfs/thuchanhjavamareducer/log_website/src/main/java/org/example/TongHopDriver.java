
package org.example;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class TongHopDriver {

    public static void main(String[] args) throws Exception {

        if (args.length != 2) {
            System.err.println(
                    "Cach dung: TongHopDriver <input> <output>"
            );
            System.exit(1);
        }

        Configuration conf = new Configuration();

        Path input = new Path(args[0]);
        Path output = new Path(args[1]);

        Path temp1 = new Path(args[1] + "_temp1");
        Path temp2 = new Path(args[1] + "_temp2");
        Path temp3 = new Path(args[1] + "_temp3");
        Path temp4 = new Path(args[1] + "_temp4");

        // =========================
        // JOB 1
        // =========================

        Job job1 = Job.getInstance(conf, "Bai 2 Y 1");

        job1.setJarByClass(TongHopDriver.class);
        job1.setMapperClass(bai2y1mapper.class);
        job1.setReducerClass(bai2y1reducer.class);

        job1.setMapOutputKeyClass(Text.class);
        job1.setMapOutputValueClass(Text.class);

        job1.setOutputKeyClass(Text.class);
        job1.setOutputValueClass(IntWritable.class);

        FileInputFormat.addInputPath(job1, input);
        FileOutputFormat.setOutputPath(job1, temp1);

        if (!job1.waitForCompletion(true)) {
            System.exit(1);
        }

        // =========================
        // JOB 2
        // =========================

        Job job2 = Job.getInstance(conf, "Bai 2 Y 2");

        job2.setJarByClass(TongHopDriver.class);
        job2.setMapperClass(bai2y2mapper.class);
        job2.setReducerClass(bai2y2reducer.class);

        // Mapper Y2: Text, IntWritable
        job2.setMapOutputKeyClass(Text.class);
        job2.setMapOutputValueClass(IntWritable.class);

        // Reducer Y2: Text, IntWritable
        job2.setOutputKeyClass(Text.class);
        job2.setOutputValueClass(IntWritable.class);

        FileInputFormat.addInputPath(job2, input);
        FileOutputFormat.setOutputPath(job2, temp2);

        if (!job2.waitForCompletion(true)) {
            System.exit(1);
        }

        // =========================
        // JOB 3
        // =========================

        Job job3 = Job.getInstance(conf, "Bai 2 Y 3");

        job3.setJarByClass(TongHopDriver.class);
        job3.setMapperClass(bai2y3mapper.class);
        job3.setReducerClass(bai2y3reducer.class);

        job3.setMapOutputKeyClass(Text.class);
        job3.setMapOutputValueClass(IntWritable.class);

        job3.setOutputKeyClass(Text.class);
        job3.setOutputValueClass(DoubleWritable.class);

        FileInputFormat.addInputPath(job3, input);
        FileOutputFormat.setOutputPath(job3, temp3);

        if (!job3.waitForCompletion(true)) {
            System.exit(1);
        }

        // =========================
        // JOB 4
        // =========================

        Job job4 = Job.getInstance(conf, "Bai 2 Y 4");

        job4.setJarByClass(TongHopDriver.class);
        job4.setMapperClass(bai2y4mapper.class);
        job4.setReducerClass(bai2y4reducer.class);

        job4.setNumReduceTasks(1);

        job4.setMapOutputKeyClass(Text.class);
        job4.setMapOutputValueClass(IntWritable.class);

        job4.setOutputKeyClass(Text.class);
        job4.setOutputValueClass(IntWritable.class);

        FileInputFormat.addInputPath(job4, input);
        FileOutputFormat.setOutputPath(job4, temp4);

        if (!job4.waitForCompletion(true)) {
            System.exit(1);
        }

        // =========================
        // HOAN THANH
        // =========================

        System.out.println("Da hoan thanh ca 4 Job!");

        System.out.println("Ket qua Job 1: " + temp1);
        System.out.println("Ket qua Job 2: " + temp2);
        System.out.println("Ket qua Job 3: " + temp3);
        System.out.println("Ket qua Job 4: " + temp4);

        System.out.println(
                "Cac ket qua tam duoc luu tai: " + output
        );
    }
}
