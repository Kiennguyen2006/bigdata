
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.mapreduce.Mapper;

public class bai2y2mapper
        extends Mapper<LongWritable, Text, Text, IntWritable> {

    @Override
    protected void map(
            LongWritable key,
            Text value,
            Context context
    ) throws IOException, InterruptedException {

        String dong = value.toString();

        // Bỏ qua dòng tiêu đề
        if (key.get() == 0) {
            return;
        }

        String[] cotTheoPhay = dong.split(",", -1);

        if (cotTheoPhay.length < 6) {
            return;
        }

        String[] tachNgay = cotTheoPhay[0].split(" ");

        if (tachNgay.length == 0) {
            return;
        }

        // Lấy ngày đầy đủ
        String ngay = tachNgay[0];

        try {
            int mahttp = Integer.parseInt(cotTheoPhay[5]);

            context.write(
                    new Text(ngay),
                    new IntWritable(mahttp)
            );

        } catch (NumberFormatException e) {
            // Bỏ qua dòng có mã HTTP không hợp lệ
        }
    }
}
