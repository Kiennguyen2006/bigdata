
package org.example;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.AbstractMap;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.FSDataOutputStream;
import org.apache.hadoop.fs.FileStatus;
import org.apache.hadoop.fs.FileSystem;
import org.apache.hadoop.fs.Path;

import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;

import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.Mapper;
import org.apache.hadoop.mapreduce.Reducer;

import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class TongHopDriver {

    // ĐƯỜNG DẪN HDFS
    private static final String INPUT =
            "/thuchanhjavamapreducer/bai01/giaodich.csv";

    private static final String BASE =
            "/thuchanhjavamapreducer/bai01";

    private static final String OUTPUT =
            BASE + "/bai_1_ket_qua_cua_4_y";

    private static final String TEMP1 = BASE + "/tmp_y1";
    private static final String TEMP2 = BASE + "/tmp_y2";
    private static final String TEMP3 = BASE + "/tmp_y3";
    private static final String TEMP4 = BASE + "/tmp_y4";

    // =====================================================
    // HÀM ĐỌC VÀ KIỂM TRA DÒNG CSV
    // =====================================================

    private static String[] tachDong(String line) {
        line = line.replace("\uFEFF", "");

        String[] data = line.split(",", -1);

        if (data.length != 10) {
            return null;
        }

        // Bỏ qua dòng tiêu đề
        if (data[0].trim().equalsIgnoreCase("MaGD")) {
            return null;
        }

        return data;
    }

    // =====================================================
    // Ý 1: ĐẾM GIAO DỊCH THEO DANH MỤC
    // =====================================================

    public static class DanhMucMapper
            extends Mapper<LongWritable, Text, Text, LongWritable> {

        private final Text outputKey = new Text();
        private final LongWritable outputValue = new LongWritable(1);

        @Override
        protected void map(LongWritable key, Text value, Context context)
                throws java.io.IOException, InterruptedException {

            String[] data = tachDong(value.toString());

            if (data == null) return;

            String danhMuc = data[4].trim();

            if (!danhMuc.isEmpty()) {
                outputKey.set(danhMuc);
                context.write(outputKey, outputValue);
            }
        }
    }

    // =====================================================
    // Ý 2: DOANH THU THEO KHU VỰC - CHỈ HOANTHANH
    // =====================================================

    public static class KhuVucMapper
            extends Mapper<LongWritable, Text, Text, LongWritable> {

        private final Text outputKey = new Text();

        @Override
        protected void map(LongWritable key, Text value, Context context)
                throws java.io.IOException, InterruptedException {

            String[] data = tachDong(value.toString());

            if (data == null) return;

            String trangThai = data[8].trim();

            if (!trangThai.equalsIgnoreCase("HoanThanh")) {
                return;
            }

            try {
                String khuVuc = data[9].trim();
                long thanhTien = Long.parseLong(data[7].trim());

                if (!khuVuc.isEmpty()) {
                    outputKey.set(khuVuc);
                    context.write(outputKey, new LongWritable(thanhTien));
                }

            } catch (NumberFormatException e) {
                // Bỏ qua dòng có doanh thu không hợp lệ
            }
        }
    }

    // =====================================================
    // Ý 3: DOANH THU THEO THÁNG
    // =====================================================

    public static class ThangMapper
            extends Mapper<LongWritable, Text, Text, LongWritable> {

        private final Text outputKey = new Text();

        @Override
        protected void map(LongWritable key, Text value, Context context)
                throws java.io.IOException, InterruptedException {

            String[] data = tachDong(value.toString());

            if (data == null) return;

            try {
                String ngayGD = data[1].trim();

                // Ngày có dạng yyyy-MM-dd
                if (ngayGD.length() < 7) return;

                String thang = ngayGD.substring(0, 7);
                long thanhTien = Long.parseLong(data[7].trim());

                outputKey.set(thang);
                context.write(outputKey, new LongWritable(thanhTien));

            } catch (NumberFormatException e) {
                // Bỏ qua dòng không hợp lệ
            }
        }
    }

    // =====================================================
    // Ý 4: TOP 10 SẢN PHẨM THEO DOANH THU
    // =====================================================

    public static class Top10Mapper
            extends Mapper<LongWritable, Text, Text, LongWritable> {

        private final Text outputKey = new Text();

        @Override
        protected void map(LongWritable key, Text value, Context context)
                throws java.io.IOException, InterruptedException {

            String[] data = tachDong(value.toString());

            if (data == null) return;

            try {
                String maSP = data[3].trim();
                long thanhTien = Long.parseLong(data[7].trim());

                if (!maSP.isEmpty()) {
                    outputKey.set(maSP);
                    context.write(outputKey, new LongWritable(thanhTien));
                }

            } catch (NumberFormatException e) {
                // Bỏ qua dòng không hợp lệ
            }
        }
    }

    // =====================================================
    // REDUCER CHUNG: CỘNG TỔNG GIÁ TRỊ THEO KEY
    // DÙNG CHO Ý 1, Ý 2 VÀ Ý 3
    // =====================================================

    public static class SumReducer
            extends Reducer<Text, LongWritable, Text, LongWritable> {

        @Override
        protected void reduce(Text key, Iterable<LongWritable> values,
                              Context context)
                throws java.io.IOException, InterruptedException {

            long tong = 0;

            for (LongWritable value : values) {
                tong += value.get();
            }

            context.write(key, new LongWritable(tong));
        }
    }

    // =====================================================
    // REDUCER TOP 10
    // =====================================================

    public static class Top10Reducer
            extends Reducer<Text, LongWritable, Text, LongWritable> {

        private final List<Map.Entry<String, Long>> danhSach =
                new ArrayList<>();

        @Override
        protected void reduce(Text key, Iterable<LongWritable> values,
                              Context context) {

            long tong = 0;

            for (LongWritable value : values) {
                tong += value.get();
            }

            danhSach.add(
                    new AbstractMap.SimpleEntry<>(key.toString(), tong)
            );
        }

        @Override
        protected void cleanup(Context context)
                throws java.io.IOException, InterruptedException {

            danhSach.sort(
                    Comparator.<Map.Entry<String, Long>>
                                    comparingLong(Map.Entry::getValue)
                            .reversed()
                            .thenComparing(Map.Entry::getKey)
            );

            int gioiHan = Math.min(10, danhSach.size());

            for (int i = 0; i < gioiHan; i++) {
                Map.Entry<String, Long> item = danhSach.get(i);

                context.write(
                        new Text(item.getKey()),
                        new LongWritable(item.getValue())
                );
            }
        }
    }

    // =====================================================
    // CHẠY MỘT JOB MAPREDUCE
    // =====================================================

    private static boolean chayJob(
            Configuration conf,
            String tenJob,
            Class<? extends Mapper> mapperClass,
            Class<? extends Reducer> reducerClass,
            String input,
            String output) throws Exception {

        Job job = Job.getInstance(conf, tenJob);

        job.setJarByClass(TongHopDriver.class);

        job.setMapperClass(mapperClass);
        job.setReducerClass(reducerClass);

        job.setMapOutputKeyClass(Text.class);
        job.setMapOutputValueClass(LongWritable.class);

        job.setOutputKeyClass(Text.class);
        job.setOutputValueClass(LongWritable.class);

        // Dùng 1 Reducer để Top 10 được tính trên toàn bộ dữ liệu
        job.setNumReduceTasks(1);

        FileInputFormat.addInputPath(job, new Path(input));
        FileOutputFormat.setOutputPath(job, new Path(output));

        return job.waitForCompletion(true);
    }

    // =====================================================
    // ĐỌC KẾT QUẢ PART-R-00000
    // =====================================================

    private static List<String[]> docKetQua(
            FileSystem fs, String folder) throws Exception {

        List<String[]> danhSach = new ArrayList<>();

        Path file = new Path(folder + "/part-r-00000");

        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(fs.open(file), StandardCharsets.UTF_8))) {

            String line;

            while ((line = reader.readLine()) != null) {
                String[] parts = line.split("\\t", -1);

                if (parts.length >= 2) {
                    danhSach.add(parts);
                }
            }
        }

        return danhSach;
    }

    // =====================================================
    // GHÉP 4 KẾT QUẢ THÀNH 8 CỘT
    // =====================================================

    private static void tongHop(
            Configuration conf,
            String out1,
            String out2,
            String out3,
            String out4) throws Exception {

        FileSystem fs = FileSystem.get(conf);

        List<String[]> ds1 = docKetQua(fs, out1);
        List<String[]> ds2 = docKetQua(fs, out2);
        List<String[]> ds3 = docKetQua(fs, out3);
        List<String[]> ds4 = docKetQua(fs, out4);

        int soDong = Math.max(
                Math.max(ds1.size(), ds2.size()),
                Math.max(ds3.size(), ds4.size())
        );

        Path outputDir = new Path(OUTPUT);

        // Chỉ xóa kết quả cũ khi cả 4 Job đã chạy thành công
        if (fs.exists(outputDir)) {
            fs.delete(outputDir, true);
        }

        fs.mkdirs(outputDir);

        Path outputFile = new Path(outputDir, "part-r-00000");

        try (FSDataOutputStream stream = fs.create(outputFile);
             BufferedWriter writer = new BufferedWriter(
                     new OutputStreamWriter(stream, StandardCharsets.UTF_8))) {

            writer.write(
                    "DanhMuc\tSoGiaoDich\tKhuVuc\tDoanhThuKhuVuc"
                            + "\tThang\tDoanhThuThang\tMaSP\tDoanhThuSanPham"
            );
            writer.newLine();

            for (int i = 0; i < soDong; i++) {

                String[] a = i < ds1.size() ? ds1.get(i) : null;
                String[] b = i < ds2.size() ? ds2.get(i) : null;
                String[] c = i < ds3.size() ? ds3.get(i) : null;
                String[] d = i < ds4.size() ? ds4.get(i) : null;

                String[] row = {
                        a == null ? "" : a[0],
                        a == null ? "" : a[1],

                        b == null ? "" : b[0],
                        b == null ? "" : b[1],

                        c == null ? "" : c[0],
                        c == null ? "" : c[1],

                        d == null ? "" : d[0],
                        d == null ? "" : d[1]
                };

                writer.write(String.join("\t", row));
                writer.newLine();
            }
        }

        // Tạo file _SUCCESS để đánh dấu hoàn thành
        Path successFile = new Path(outputDir, "_SUCCESS");

        try (FSDataOutputStream ignored = fs.create(successFile)) {
            // Không cần ghi nội dung
        }

        System.out.println("DA TONG HOP THANH CONG 4 Y!");
        System.out.println("KET QUA: " + OUTPUT);

        // Xóa các thư mục trung gian
        fs.delete(new Path(TEMP1), true);
        fs.delete(new Path(TEMP2), true);
        fs.delete(new Path(TEMP3), true);
        fs.delete(new Path(TEMP4), true);

        fs.close();
    }

    // =====================================================
    // DRIVER CHÍNH
    // =====================================================

    public static void main(String[] args) throws Exception {

        Configuration conf = new Configuration();
        FileSystem fs = FileSystem.get(conf);

        fs.delete(new Path(TEMP1), true);
        fs.delete(new Path(TEMP2), true);
        fs.delete(new Path(TEMP3), true);
        fs.delete(new Path(TEMP4), true);

        fs.close();
        System.out.println("===== BAT DAU XU LY 4 Y =====");

        // Job 1
        System.out.println("JOB 1: DEM GIAO DICH THEO DANH MUC");

        if (!chayJob(conf, "Dem giao dich theo danh muc",
                DanhMucMapper.class, SumReducer.class,
                INPUT, TEMP1)) {
            throw new Exception("JOB 1 THAT BAI");
        }

        // Job 2
        System.out.println("JOB 2: DOANH THU THEO KHU VUC");

        if (!chayJob(conf, "Doanh thu theo khu vuc",
                KhuVucMapper.class, SumReducer.class,
                INPUT, TEMP2)) {
            throw new Exception("JOB 2 THAT BAI");
        }

        // Job 3
        System.out.println("JOB 3: DOANH THU THEO THANG");

        if (!chayJob(conf, "Doanh thu theo thang",
                ThangMapper.class, SumReducer.class,
                INPUT, TEMP3)) {
            throw new Exception("JOB 3 THAT BAI");
        }

        // Job 4
        System.out.println("JOB 4: TOP 10 SAN PHAM");

        if (!chayJob(conf, "Top 10 san pham",
                Top10Mapper.class, Top10Reducer.class,
                INPUT, TEMP4)) {
            throw new Exception("JOB 4 THAT BAI");
        }

        // Ghép 4 kết quả
        System.out.println("DANG TONG HOP 8 COT...");

        tongHop(conf, TEMP1, TEMP2, TEMP3, TEMP4);
    }
}
