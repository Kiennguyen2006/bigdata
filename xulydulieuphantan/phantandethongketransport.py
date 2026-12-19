import time
from pyspark.sql import SparkSession
from pyspark.sql import functions as F
from pyspark.sql.window import Window

MONGO_URI = "mongodb://localhost:27017/"

DB_GOC = "transport"                 
BANG_GOC = "Giaothong"             

DB_DICH = "transport"                
THOI_GIAN_NGHI = 3                   
spark = (
    SparkSession.builder
    .appName("ThongKe_GiaoThong_Transpost")
    .config(
        "spark.jars.packages",
        "org.mongodb.spark:mongo-spark-connector_2.13:10.5.0"
    )
    .getOrCreate()
)
spark.sparkContext.setLogLevel("ERROR")
def doc_du_lieu():
    """Đọc dữ liệu gốc từ MongoDB."""
    return (
        spark.read.format("mongodb")
        .option("connection.uri", MONGO_URI)
        .option("database", DB_GOC)
        .option("collection", BANG_GOC)
        .load()
    )


def chuan_hoa_du_lieu(df):
    """Làm sạch các cột quan trọng để tránh lỗi null, ép kiểu hoặc tách chuỗi."""
    return (
        df
        .withColumn("ChiPhi", F.coalesce(F.col("ChiPhi").cast("long"), F.lit(0)))
        .withColumn("TrangThai", F.coalesce(F.trim(F.col("TrangThai").cast("string")), F.lit("Chưa xác định")))
        .withColumn("TuyenDuong", F.coalesce(F.trim(F.col("TuyenDuong").cast("string")), F.lit("Chưa xác định")))
        .withColumn("LoaiPhuongTien", F.coalesce(F.trim(F.col("LoaiPhuongTien").cast("string")), F.lit("Khác")))
        .withColumn("TaiXe", F.coalesce(F.trim(F.col("TaiXe").cast("string")), F.lit("Chưa phân công")))
        .withColumn("BienSoXe", F.coalesce(F.trim(F.col("BienSoXe").cast("string")), F.lit("Không rõ")))
    )


def xu_ly_du_lieu(df):
    """Tính toán và trả về dictionary chứa cả 6 bảng thống kê."""
    tong_chuyen = df.count()
    mau_so = tong_chuyen if tong_chuyen > 0 else 1  # Tránh chia cho 0 khi bảng trống
    df_tong_quan = df.agg(
        F.count("*").alias("TongSoChuyen"),
        F.coalesce(F.sum("ChiPhi"), F.lit(0)).alias("TongChiPhi"),
        F.coalesce(
            F.sum(F.when(F.col("TrangThai") == "Hoàn thành", F.col("ChiPhi")).otherwise(0)),
            F.lit(0)
        ).alias("DoanhThuHoanThanh"),
        F.coalesce(F.round(F.avg("ChiPhi"), 0), F.lit(0)).alias("ChiPhiTrungBinh"),
        F.round(
            F.count(F.when(F.col("TrangThai") == "Hoàn thành", 1)) / F.lit(mau_so) * 100,
            2
        ).alias("TyLeHoanThanh")
    )

    df_trang_thai = (
        df.groupBy("TrangThai")
        .agg(
            F.count("*").alias("SoLuongChuyen"),
            F.coalesce(F.sum("ChiPhi"), F.lit(0)).alias("TongChiPhi"),
            F.round(F.count("*") / F.lit(mau_so) * 100, 2).alias("TyLePhanTram")
        )
        .orderBy(F.desc("SoLuongChuyen"))
    )
    parts_tuyen = F.split(F.col("TuyenDuong"), "-")
    df_tuyen_duong = (
        df.groupBy("TuyenDuong")
        .agg(
            F.count("*").alias("SoChuyen"),
            F.count(F.when(F.col("TrangThai") == "Hoàn thành", 1)).alias("SoChuyenHoanThanh"),
            F.coalesce(F.sum("ChiPhi"), F.lit(0)).alias("TongDoanhThu"),
            F.coalesce(F.round(F.avg("ChiPhi"), 0), F.lit(0)).alias("ChiPhiTrungBinh")
        )
        .withColumn(
            "DiemDi",
            F.coalesce(F.trim(F.try_element_at(parts_tuyen, F.lit(1))), F.col("TuyenDuong"))
        )
        .withColumn(
            "DiemDen",
            F.coalesce(F.trim(F.try_element_at(parts_tuyen, F.lit(2))), F.lit("Chưa xác định"))
        )
        .select(
            "TuyenDuong",
            "DiemDi",
            "DiemDen",
            "SoChuyen",
            "SoChuyenHoanThanh",
            "TongDoanhThu",
            "ChiPhiTrungBinh"
        )
        .orderBy(F.desc("TongDoanhThu"))
    )
    df_loai_phuong_tien = (
        df.groupBy("LoaiPhuongTien")
        .agg(
            F.count("*").alias("SoLuotVanChuyen"),
            F.coalesce(F.sum("ChiPhi"), F.lit(0)).alias("TongDoanhThu"),
            F.coalesce(F.min("ChiPhi"), F.lit(0)).alias("ChiPhiThapNhat"),
            F.coalesce(F.max("ChiPhi"), F.lit(0)).alias("ChiPhiCaoNhat"),
            F.coalesce(F.round(F.avg("ChiPhi"), 0), F.lit(0)).alias("ChiPhiTrungBinh")
        )
        .orderBy(F.desc("TongDoanhThu"))
    )
    w_taixe = Window.partitionBy("TaiXe").orderBy(F.desc("SoChuyenTuyen"), F.asc("TuyenDuong"))
    df_tuyen_top = (
        df.groupBy("TaiXe", "TuyenDuong")
        .agg(F.count("*").alias("SoChuyenTuyen"))
        .withColumn("rn", F.row_number().over(w_taixe))
        .filter(F.col("rn") == 1)
        .select("TaiXe", F.col("TuyenDuong").alias("TuyenChayNhieuNhat"))
    )

    df_tai_xe = (
        df.groupBy("TaiXe")
        .agg(
            F.count("*").alias("TongSoChuyen"),
            F.count(F.when(F.col("TrangThai") == "Hoàn thành", 1)).alias("SoChuyenHoanThanh"),
            F.coalesce(F.sum("ChiPhi"), F.lit(0)).alias("TongDoanhThu")
        )
        .join(df_tuyen_top, on="TaiXe", how="left")
        .orderBy(F.desc("TongDoanhThu"))
    )
    df_phuong_tien = (
        df.groupBy("BienSoXe")
        .agg(
            F.first("LoaiPhuongTien", ignorenulls=True).alias("LoaiPhuongTien"),
            F.first("TaiXe", ignorenulls=True).alias("TaiXeChinh"),
            F.count("*").alias("SoChuyenDaChay"),
            F.coalesce(F.sum("ChiPhi"), F.lit(0)).alias("TongDoanhThuXe")
        )
        .withColumn(
            "MaTinh",
            F.when(F.length(F.col("BienSoXe")) >= 2, F.substring(F.col("BienSoXe"), 1, 2))
            .otherwise(F.lit("--"))
        )
        .select(
            "BienSoXe",
            "MaTinh",
            "LoaiPhuongTien",
            "TaiXeChinh",
            "SoChuyenDaChay",
            "TongDoanhThuXe"
        )
        .orderBy(F.desc("TongDoanhThuXe"))
    )

    return {
        "tongquan": df_tong_quan,
        "trangthai": df_trang_thai,
        "tuyenduong": df_tuyen_duong,
        "loaiphuongtien": df_loai_phuong_tien,
        "taixe": df_tai_xe,
        "phuongtien": df_phuong_tien
    }


def ghi_mongodb(df, ten_bang_dich):
    """Ghi đè kết quả vào đúng bảng thống kê tương ứng trong MongoDB."""
    (
        df.write.format("mongodb")
        .mode("overwrite")
        .option("connection.uri", MONGO_URI)
        .option("database", DB_DICH)
        .option("collection", ten_bang_dich)
        .save()
    )

print(f"Dang ket noi dong bo toi: {MONGO_URI}")

try:
    while True:
        du_lieu_raw = None
        try:
            du_lieu_raw = chuan_hoa_du_lieu(doc_du_lieu()).cache()
            cac_bang_ket_qua = xu_ly_du_lieu(du_lieu_raw)

            for ten_bang, df_kq in cac_bang_ket_qua.items():
                ghi_mongodb(df_kq, ten_bang)

            print(f"[{time.strftime('%H:%M:%S')}] Da cap nhat xong 6 bang thong ke!")
        except Exception as e:
            print(f"[{time.strftime('%H:%M:%S')}] Loi tam thoi khi dong bo: {e}")
        finally:
            if du_lieu_raw is not None:
                du_lieu_raw.unpersist()
        time.sleep(THOI_GIAN_NGHI)

except KeyboardInterrupt:
    print("\nDang dung chuong trinh...")

finally:
    spark.stop()