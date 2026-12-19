
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.output.MultipleOutputs;

public class Doanhthuy3reducer
        extends Reducer<IntWritable, DoubleWritable, IntWritable, DoubleWritable> {
    private MultipleOutputs<Text, Text> mos;
    @Override
    protected void setup(Context context) throws IOException, InterruptedException {
        mos = new MultipleOutputs(context);
        // Ghi tiêu đề chữ vào file part-r-00000
        mos.write(new Text("=== Y 1: TONG DOANH THU Theo thang ==="), new Text(""), "part");
        mos.write(new Text("Thang"), new Text("Tong_Doanh_Thu"), "part");
    }
    @Override
    protected void reduce(
            IntWritable key,
            Iterable<DoubleWritable> values,
            Context context
    ) throws IOException, InterruptedException {
        double sum=0.0;
        for (DoubleWritable value : values) {
            sum += value.get();
        }
        DoubleWritable thanhtien=new DoubleWritable(sum);
        context.write(key,thanhtien);
    }
}
