BỘ DỮ LIỆU THỰC HÀNH HDFS - BÁN HÀNG (DỮ LIỆU GIẢ LẬP)
=========================================================
Toàn bộ dữ liệu là dữ liệu tổng hợp, không chứa thông tin khách hàng thật.
Các tệp CSV dùng UTF-8 with BOM, dấu phân cách dấu phẩy.

Cấu trúc HDFS gợi ý:
  /sales_warehouse/
    raw/customers/customers.csv
    raw/products/products.csv
    raw/transactions/transactions.csv
    raw/system_logs/system_logs.csv
    prepared/                 (dữ liệu đã làm sạch/chuẩn hóa)
    results/                  (kết quả phân tích)

Nhóm dữ liệu:
- customers: 180.000 khách hàng giả lập
- products: 12.000 sản phẩm giả lập
- transactions: 650.000 giao dịch giả lập
- system_logs: 650.000 dòng nhật ký giả lập

Gợi ý lệnh HDFS:
  hdfs dfs -mkdir -p /sales_warehouse/raw/{customers,products,transactions,system_logs}
  hdfs dfs -mkdir -p /sales_warehouse/{prepared,results}
  hdfs dfs -put customers.csv /sales_warehouse/raw/customers/
  hdfs dfs -put products.csv /sales_warehouse/raw/products/
  hdfs dfs -put transactions.csv /sales_warehouse/raw/transactions/
  hdfs dfs -put system_logs.csv /sales_warehouse/raw/system_logs/
  hdfs dfs -ls -R /sales_warehouse
  hdfs dfs -du -h /sales_warehouse
  hdfs dfs -count -q /sales_warehouse
  hdfs dfs -chmod -R 750 /sales_warehouse
  hdfs dfs -get /sales_warehouse/raw/transactions/transactions.csv ./downloaded/

Kiểm tra giao diện web:
- Mở NameNode Web UI, thường là http://localhost:9870
- Chọn Utilities / Browse the file system (tùy phiên bản Hadoop)
- Duyệt đến /sales_warehouse để kiểm tra thư mục và tệp.

Lưu ý:
- Dữ liệu gốc trong raw nên giữ nguyên, không chỉnh sửa trực tiếp.
- prepared chứa dữ liệu đã làm sạch, chuẩn hóa kiểu dữ liệu, xử lý thiếu/trùng.
- results chứa bảng tổng hợp/đầu ra phục vụ phân tích.
- Với quyền truy cập thực tế, nên đặt owner/group phù hợp trước khi chmod.
