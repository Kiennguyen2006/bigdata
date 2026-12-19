package org.example;

import java.io.IOException;

import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.io.IntWritable;

import org.apache.hadoop.mapreduce.Mapper;

public class test2mapper
        extends Mapper<LongWritable, Text, Text, IntWritable> {

    @Override
    protected void map(
            LongWritable key,
            Text value,
            Context context
    ) throws IOException, InterruptedException {

        String dong = value.toString();
        String[] cotTheoPhay = dong.split(",", -1);

        for (int i = 0; i < cotTheoPhay.length; i++) {

            String a = cotTheoPhay[i].trim();

            if (a.isEmpty()) {
                continue;
            }

            context.write(new Text(a), new IntWritable(1));
        }
    }
}