package org.example;

import java.io.IOException;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;

public class testmapper extends Mapper<LongWritable, Text, Text, IntWritable> {

    private final IntWritable mot = new IntWritable(1);

    @Override
    protected void map(LongWritable key, Text value, Context context)
            throws IOException, InterruptedException {

        String dong = value.toString().trim();

        if (dong.isEmpty()) {
            return;
        }
        String[] cacTu = dong.split("\\s+");

        for (String tu : cacTu) {
            context.write(new Text(tu), mot);
        }
    }
}