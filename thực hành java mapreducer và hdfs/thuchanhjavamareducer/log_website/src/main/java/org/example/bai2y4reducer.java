
package org.example;

import java.io.IOException;
import java.util.*;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;

public class bai2y4reducer
        extends Reducer<Text, IntWritable, Text, IntWritable> {

    private List<Map.Entry<String, Integer>> danhSach =
            new ArrayList<>();

    @Override
    protected void reduce(
            Text key,
            Iterable<IntWritable> values,
            Context context
    ) throws IOException, InterruptedException {

        int tongLoi = 0;

        for (IntWritable value : values) {
            tongLoi += value.get();
        }

        danhSach.add(
                new AbstractMap.SimpleEntry<>(
                        key.toString(),
                        tongLoi
                )
        );
    }

    @Override
    protected void cleanup(Context context)
            throws IOException, InterruptedException {

        danhSach.sort(
                (a, b) -> Integer.compare(
                        b.getValue(),
                        a.getValue()
                )
        );

        int gioiHan = Math.min(10, danhSach.size());

        for (int i = 0; i < gioiHan; i++) {

            Map.Entry<String, Integer> item = danhSach.get(i);

            context.write(
                    new Text(item.getKey()),
                    new IntWritable(item.getValue())
            );
        }
    }
}
