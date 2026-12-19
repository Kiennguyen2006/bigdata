package org.example;
import java.io.Console;
import java.io.IOException;
import java.time.Month;
import java.util.Date;

import com.sun.tools.jconsole.JConsolePlugin;
import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;
import org.apache.hadoop.io.Text;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class Doanhthuy3mapper
        extends Mapper<LongWritable, Text, IntWritable, DoubleWritable> {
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
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        LocalDate a = LocalDate.parse(cotTheoPhay[1].trim(), formatter);
        int thang = a.getMonthValue();
        double gia = Double.parseDouble(cotTheoPhay[7].trim());
        IntWritable thangs=new IntWritable(thang);
        DoubleWritable gias=new DoubleWritable(gia);
        context.write(new IntWritable(thang),gias);
    }
}