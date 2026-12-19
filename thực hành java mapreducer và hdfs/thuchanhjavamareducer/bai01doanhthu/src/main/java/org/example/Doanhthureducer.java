
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.output.MultipleOutputs;

public class Doanhthureducer
        extends Reducer<Text, IntWritable, Text, IntWritable> {
    private MultipleOutputs<Text, Text> mos;
    @Override
    protected void setup(Context context) throws IOException, InterruptedException {
        mos = new MultipleOutputs(context);
        // Ghi tiêu đề chữ vào file part-r-00000
        mos.write(new Text("=== Y 1: TONG GIAO DICH THEO DANH MUC ==="), new Text(""), "part");
        mos.write(new Text("DM"), new Text("GIAODICH"), "part");
    }
    @Override
    protected void reduce(
            Text key,
            Iterable<IntWritable> values,
            Context context
    ) throws IOException, InterruptedException {
        int sum=0;
        for (IntWritable value : values) {
                sum=sum+value.get();
        }
        Text madm=new Text(key);
        IntWritable soluong=new IntWritable(sum);
        context.write(new Text(madm),soluong);
    }
}
