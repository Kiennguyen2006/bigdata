// Hàm đọc số an toàn cho cả int, double, Int64 (Long của MongoDB) và String
int _parseInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ??
      double.tryParse(val.toString())?.toInt() ??
      0;
}

double _parseDouble(dynamic val) {
  if (val == null) return 0.0;
  if (val is double) return val;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? 0.0;
}

// 1. Collection: tongquan
// Fields: TongSoChuyen, TongChiPhi, DoanhThuHoanThanh, ChiPhiTrungBinh, TyLeHoanThanh
class TkTongQuanModel {
  final int tongSoChuyen;
  final int tongChiPhi;
  final int doanhThuHoanThanh;
  final int chiPhiTrungBinh;
  final double tyLeHoanThanh;

  TkTongQuanModel({
    required this.tongSoChuyen,
    required this.tongChiPhi,
    required this.doanhThuHoanThanh,
    required this.chiPhiTrungBinh,
    required this.tyLeHoanThanh,
  });

  factory TkTongQuanModel.fromMap(Map<String, dynamic> map) {
    return TkTongQuanModel(
      tongSoChuyen: _parseInt(map['TongSoChuyen']),
      tongChiPhi: _parseInt(map['TongChiPhi']),
      doanhThuHoanThanh: _parseInt(map['DoanhThuHoanThanh']),
      chiPhiTrungBinh: _parseInt(map['ChiPhiTrungBinh']),
      tyLeHoanThanh: _parseDouble(map['TyLeHoanThanh']),
    );
  }
}

// 2. Collection: loaiphuongtien
// Fields: LoaiPhuongTien, SoLuotVanChuyen, TongDoanhThu, ChiPhiThapNhat, ChiPhiCaoNhat, ChiPhiTrungBinh
class TkLoaiPhuongTienModel {
  final String loaiPhuongTien;
  final int soLuotVanChuyen;
  final int tongDoanhThu;
  final int chiPhiThapNhat;
  final int chiPhiCaoNhat;
  final int chiPhiTrungBinh;

  TkLoaiPhuongTienModel({
    required this.loaiPhuongTien,
    required this.soLuotVanChuyen,
    required this.tongDoanhThu,
    required this.chiPhiThapNhat,
    required this.chiPhiCaoNhat,
    required this.chiPhiTrungBinh,
  });

  factory TkLoaiPhuongTienModel.fromMap(Map<String, dynamic> map) {
    return TkLoaiPhuongTienModel(
      loaiPhuongTien: map['LoaiPhuongTien']?.toString() ?? 'Khác',
      soLuotVanChuyen: _parseInt(map['SoLuotVanChuyen']),
      tongDoanhThu: _parseInt(map['TongDoanhThu']),
      chiPhiThapNhat: _parseInt(map['ChiPhiThapNhat']),
      chiPhiCaoNhat: _parseInt(map['ChiPhiCaoNhat']),
      chiPhiTrungBinh: _parseInt(map['ChiPhiTrungBinh']),
    );
  }
}

// 3. Collection: trangthai
// Fields: TrangThai, SoLuongChuyen, TongChiPhi, TyLePhanTram
class TkTrangThaiModel {
  final String trangThai;
  final int soLuongChuyen;
  final int tongChiPhi;
  final double tyLePhanTram;

  TkTrangThaiModel({
    required this.trangThai,
    required this.soLuongChuyen,
    required this.tongChiPhi,
    required this.tyLePhanTram,
  });

  factory TkTrangThaiModel.fromMap(Map<String, dynamic> map) {
    return TkTrangThaiModel(
      trangThai: map['TrangThai']?.toString() ?? 'Khác',
      soLuongChuyen: _parseInt(map['SoLuongChuyen']),
      tongChiPhi: _parseInt(map['TongChiPhi']),
      tyLePhanTram: _parseDouble(map['TyLePhanTram']),
    );
  }
}

// 4. Collection: tuyenduong
// Fields: TuyenDuong, DiemDi, DiemDen, SoChuyen, SoChuyenHoanThanh, TongDoanhThu, ChiPhiTrungBinh
class TkTuyenDuongModel {
  final String tuyenDuong;
  final String diemDi;
  final String diemDen;
  final int soChuyen;
  final int soChuyenHoanThanh;
  final int tongDoanhThu;
  final int chiPhiTrungBinh;

  TkTuyenDuongModel({
    required this.tuyenDuong,
    required this.diemDi,
    required this.diemDen,
    required this.soChuyen,
    required this.soChuyenHoanThanh,
    required this.tongDoanhThu,
    required this.chiPhiTrungBinh,
  });

  factory TkTuyenDuongModel.fromMap(Map<String, dynamic> map) {
    return TkTuyenDuongModel(
      tuyenDuong: map['TuyenDuong']?.toString() ?? '',
      diemDi: map['DiemDi']?.toString() ?? '',
      diemDen: map['DiemDen']?.toString() ?? '',
      soChuyen: _parseInt(map['SoChuyen']),
      soChuyenHoanThanh: _parseInt(map['SoChuyenHoanThanh']),
      tongDoanhThu: _parseInt(map['TongDoanhThu']),
      chiPhiTrungBinh: _parseInt(map['ChiPhiTrungBinh']),
    );
  }
}

// 5. Collection: taixe
// Fields: TaiXe, TongSoChuyen, SoChuyenHoanThanh, TongDoanhThu, TuyenChayNhieuNhat
class TkTaiXeModel {
  final String taiXe;
  final int tongSoChuyen;
  final int soChuyenHoanThanh;
  final int tongDoanhThu;
  final String tuyenChayNhieuNhat;

  TkTaiXeModel({
    required this.taiXe,
    required this.tongSoChuyen,
    required this.soChuyenHoanThanh,
    required this.tongDoanhThu,
    required this.tuyenChayNhieuNhat,
  });

  factory TkTaiXeModel.fromMap(Map<String, dynamic> map) {
    return TkTaiXeModel(
      taiXe: map['TaiXe']?.toString() ?? '',
      tongSoChuyen: _parseInt(map['TongSoChuyen']),
      soChuyenHoanThanh: _parseInt(map['SoChuyenHoanThanh']),
      tongDoanhThu: _parseInt(map['TongDoanhThu']),
      tuyenChayNhieuNhat: map['TuyenChayNhieuNhat']?.toString() ?? '',
    );
  }
}

// 6. Collection: phuongtien
// Fields: BienSoXe, MaTinh, LoaiPhuongTien, TaiXeChinh, SoChuyenDaChay, TongDoanhThuXe
class TkPhuongTienModel {
  final String bienSoXe;
  final String maTinh;
  final String loaiPhuongTien;
  final String taiXeChinh;
  final int soChuyenDaChay;
  final int tongDoanhThuXe;

  TkPhuongTienModel({
    required this.bienSoXe,
    required this.maTinh,
    required this.loaiPhuongTien,
    required this.taiXeChinh,
    required this.soChuyenDaChay,
    required this.tongDoanhThuXe,
  });

  factory TkPhuongTienModel.fromMap(Map<String, dynamic> map) {
    return TkPhuongTienModel(
      bienSoXe: map['BienSoXe']?.toString() ?? '',
      maTinh: map['MaTinh']?.toString() ?? '',
      loaiPhuongTien: map['LoaiPhuongTien']?.toString() ?? '',
      taiXeChinh: map['TaiXeChinh']?.toString() ?? '',
      soChuyenDaChay: _parseInt(map['SoChuyenDaChay']),
      tongDoanhThuXe: _parseInt(map['TongDoanhThuXe']),
    );
  }
}