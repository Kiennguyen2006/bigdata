
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.output.MultipleOutputs;

public class Doanhthuy2reducer
        extends Reducer<Text, DoubleWritable, Text, DoubleWritable> {
    private MultipleOutputs<Text, Text> mos;
    @Override
    protected void setup(Context context) throws IOException, InterruptedException {
        mos = new MultipleOutputs(context);
        // Ghi tiêu đề chữ vào file part-r-00000
        mos.write(new Text("=== Y 1: TONG DOANH THU Theo KV CHỈ HOÀN THÀNH ==="), new Text(""), "part");
        mos.write(new Text("KV"), new Text("Tong_Doanh_Thu"), "part");
    }
    @Override
    protected void reduce(
            Text key,
            Iterable<DoubleWritable> values,
            Context context
    ) throws IOException, InterruptedException {
        double sum=0.0;
        for (DoubleWritable value : values) {
            sum+=value.get();
        }
        Text madm=new Text(key);
        DoubleWritable soluong=new DoubleWritable(sum);
        context.write(new Text(madm),soluong);
    }
}
