
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.output.MultipleOutputs;

public class bai2y1reducer
        extends Reducer<Text, Text, Text, IntWritable> {

    private MultipleOutputs<Text, IntWritable> mos;

    @Override
    protected void setup(Context context)
            throws IOException, InterruptedException {

        mos = new MultipleOutputs<>(context);

        mos.write(
                new Text("=== Y 1: LUOT TRUY CAP THEO URL ==="),
                new IntWritable(0),
                "y1_header"
        );

        mos.write(
                new Text("URL"),
                new IntWritable(0),
                "y1_header"
        );
    }

    @Override
    protected void reduce(
            Text key,
            Iterable<Text> values,
            Context context
    ) throws IOException, InterruptedException {

        int sum = 0;

        for (Text value : values) {
            sum++;
        }

        mos.write(key, new IntWritable(sum), "y1_header");
    }

    @Override
    protected void cleanup(Context context)
            throws IOException, InterruptedException {

        mos.close();
    }
}
