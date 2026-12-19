
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;

public class bai2y3reducer
        extends Reducer<Text, IntWritable, Text, DoubleWritable> {

    @Override
    protected void reduce(
            Text key,
            Iterable<IntWritable> values,
            Context context
    ) throws IOException, InterruptedException {

        double sum = 0;

        for (IntWritable value : values) {
            sum += value.get();
        }

        context.write(key, new DoubleWritable(sum));
    }
}
