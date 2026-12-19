
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;

public class bai2y2reducer
        extends Reducer<Text, IntWritable, Text, IntWritable> {

    @Override
    protected void reduce(
            Text key,
            Iterable<IntWritable> values,
            Context context
    ) throws IOException, InterruptedException {

        int sum = 0;

        for (IntWritable value : values) {
            int maHTTP = value.get();

            if (maHTTP >= 400 && maHTTP < 600) {
                sum++;
            }
        }

        context.write(key, new IntWritable(sum));
    }
}
