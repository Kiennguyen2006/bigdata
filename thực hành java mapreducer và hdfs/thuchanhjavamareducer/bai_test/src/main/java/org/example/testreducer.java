
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;

public class testreducer
        extends Reducer<Text, IntWritable, Text, IntWritable> {

    @Override
    protected void reduce(
            Text key,
            Iterable<IntWritable> values,
            Context context
    ) throws IOException, InterruptedException {

        int dem = 0;

        for (IntWritable value : values) {
            dem += value.get();
        }

        context.write(key, new IntWritable(dem));
    }
}
