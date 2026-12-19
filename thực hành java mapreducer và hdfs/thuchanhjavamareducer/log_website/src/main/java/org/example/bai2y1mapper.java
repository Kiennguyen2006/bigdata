
package org.example;

import java.io.IOException;

// Thu vien kieu du lieu Hadoop
import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.io.IntWritable;

// Thu vien MapReduce
import org.apache.hadoop.mapreduce.Mapper;

public class bai2y1mapper
        extends Mapper<LongWritable, Text, Text, Text> {

    @Override
    protected void map(
            LongWritable key,
            Text value,
            Context context
    ) throws IOException, InterruptedException {

        // 1. Lấy từng dòng dữ liệu
        String dong = value.toString();

        // 2. Bỏ qua dòng tiêu đề
        if (key.get() == 0) {
            return;
        }

        // 3. Tách dữ liệu theo dấu phẩy
        String[] cotTheoPhay = dong.split(",", -1);
        String a=String.valueOf(cotTheoPhay[3]);
        Text url=new Text(a);
        String k=String.valueOf(cotTheoPhay[1]);
        Text maphien = new Text(k);
        context.write(url,maphien);
    }
}
