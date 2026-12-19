package org.example;
import java.io.Console;
import java.io.IOException;

import com.sun.tools.jconsole.JConsolePlugin;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;
import org.apache.hadoop.io.Text;

public class Doanhthumapper
        extends Mapper<LongWritable, Text, Text, DoubleWritable> {
    @Override
    protected void map(
            LongWritable key,
            Text value,
            Context context
    ) throws IOException, InterruptedException {

        String dong = value.toString();
        if (key.get() == 0) {
            return;
        }
        String[] cotTheoPhay = dong.split(",");
        String mad= cotTheoPhay[4];
        String mag= cotTheoPhay[0];
        String makv = cotTheoPhay[9].trim();
        Double sotien = Double.parseDouble(cotTheoPhay[7].trim());
        Text khuvuc=new Text(makv);
        DoubleWritable thanhtien=new DoubleWritable(sotien);
        context.write(new Text(khuvuc),thanhtien);
    }
}