
package org.example;

import java.util.*;
import java.io.IOException;

import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;

public class Doanhthuy4reducer
        extends Reducer<Text, DoubleWritable, Text, DoubleWritable> {

    // Lưu mã sản phẩm và tổng doanh thu
    private Map<String, Double> mang = new HashMap<>();

    @Override
    protected void reduce(
            Text key,
            Iterable<DoubleWritable> values,
            Context context
    ) throws IOException, InterruptedException {

        double sum = 0.0;

        // Cộng doanh thu của từng sản phẩm
        for (DoubleWritable value : values) {
            sum += value.get();
        }

        // Lưu sản phẩm và doanh thu vào Map
        mang.put(key.toString(), sum);
    }

    @Override
    protected void cleanup(Context context)
            throws IOException, InterruptedException {

        // Chuyển Map thành danh sách để sắp xếp
        List<Map.Entry<String, Double>> danhSach =
                new ArrayList<>(mang.entrySet());

        // Sắp xếp doanh thu giảm dần
        danhSach.sort(
                (a, b) -> Double.compare(b.getValue(), a.getValue())
        );

        // Lấy tối đa 10 sản phẩm
        int gioiHan = Math.min(10, danhSach.size());

        for (int i = 0; i < gioiHan; i++) {

            Map.Entry<String, Double> phanTu = danhSach.get(i);

            String maSP = phanTu.getKey();
            double tongTien = phanTu.getValue();

            context.write(
                    new Text(maSP),
                    new DoubleWritable(tongTien)
            );
        }
    }
}
