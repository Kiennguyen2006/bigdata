package org.example;

import java.io.IOException;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;

public class Doanhthuy4mapper
        extends Mapper<LongWritable, Text, Text, DoubleWritable> {

    @Override
    protected void map(
            LongWritable key,
            Text value,
            Context context
    ) throws IOException, InterruptedException {

        String dong = value.toString();

        // Bỏ dòng tiêu đề
        if (dong.startsWith("MaGD,")) {
            return;
        }

        String[] cotTheoPhay = dong.split(",");

        // Kiểm tra đủ số cột
        if (cotTheoPhay.length < 10) {
            return;
        }

        // Lấy mã sản phẩm ở cột thứ 4
        String masp = cotTheoPhay[3].trim();

        // Lấy thành tiền ở cột thứ 8
        double gia = Double.parseDouble(cotTheoPhay[7].trim());

        DoubleWritable thanhtien = new DoubleWritable(gia);

        context.write(new Text(masp), thanhtien);
    }
}