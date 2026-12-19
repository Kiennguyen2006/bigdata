import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../Model/thongke_models.dart';

class ThongKeController extends ChangeNotifier {
  final String _uri = "mongodb://localhost:27017/transport";

  bool dangTai = false;
  String? loi;

  TkTongQuanModel? tongQuan;
  List<TkLoaiPhuongTienModel> dsLoaiPhuongTien = [];
  List<TkTrangThaiModel> dsTrangThai = [];
  List<TkTuyenDuongModel> dsTuyenDuong = [];
  List<TkTaiXeModel> dsTaiXe = [];
  List<TkPhuongTienModel> dsPhuongTien = [];

  Future<void> taiToanBoThongKe() async {
    dangTai = true;
    loi = null;
    notifyListeners();

    Db? db;
    try {
      db = await Db.create(_uri);
      await db.open();

      final ketQua = await Future.wait([
        db.collection('tongquan').find().toList(),
        db.collection('loaiphuongtien').find().toList(),
        db.collection('trangthai').find().toList(),
        db.collection('tuyenduong').find().toList(),
        db.collection('taixe').find().toList(),
        db.collection('phuongtien').find().toList(),
      ]);

      tongQuan = ketQua[0].isNotEmpty
          ? TkTongQuanModel.fromMap(ketQua[0].first)
          : null;

      dsLoaiPhuongTien = ketQua[1]
          .map((e) => TkLoaiPhuongTienModel.fromMap(e))
          .toList()
        ..sort((a, b) => b.tongDoanhThu.compareTo(a.tongDoanhThu));

      dsTrangThai = ketQua[2]
          .map((e) => TkTrangThaiModel.fromMap(e))
          .toList()
        ..sort((a, b) => b.soLuongChuyen.compareTo(a.soLuongChuyen));

      dsTuyenDuong = ketQua[3]
          .map((e) => TkTuyenDuongModel.fromMap(e))
          .toList()
        ..sort((a, b) => b.tongDoanhThu.compareTo(a.tongDoanhThu));

      dsTaiXe = ketQua[4]
          .map((e) => TkTaiXeModel.fromMap(e))
          .toList()
        ..sort((a, b) => b.tongDoanhThu.compareTo(a.tongDoanhThu));

      dsPhuongTien = ketQua[5]
          .map((e) => TkPhuongTienModel.fromMap(e))
          .toList()
        ..sort((a, b) => b.tongDoanhThuXe.compareTo(a.tongDoanhThuXe));
    } catch (e) {
      loi = "Lỗi kết nối MongoDB: $e";
    } finally {
      await db?.close();
      dangTai = false;
      notifyListeners();
    }
  }
}