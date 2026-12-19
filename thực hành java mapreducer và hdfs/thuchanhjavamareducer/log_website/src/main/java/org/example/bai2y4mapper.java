
package org.example;

import java.io.IOException;

import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.mapreduce.Mapper;

public class bai2y4mapper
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

        String url = cotTheoPhay[3];

        try {
            int maHTTP = Integer.parseInt(cotTheoPhay[5]);

            // Chỉ lấy mã lỗi HTTP
            if (maHTTP >= 400 && maHTTP < 600) {
                context.write(
                        new Text(url),
                        new IntWritable(1)
                );
            }

        } catch (NumberFormatException e) {
            // Bỏ qua mã HTTP không hợp lệ
        }
    }
}
