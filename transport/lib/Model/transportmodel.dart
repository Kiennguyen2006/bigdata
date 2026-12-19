import 'package:mongo_dart/mongo_dart.dart';

class transportmodel {
  ObjectId? id;
  int trip_id;
  String MaChuyen;
  String vehicle_id;
  String BienSoXe;
  String route_id;
  String LoaiPhuongTien;
  String TuyenDuong;
  String start_stop;
  String end_stop;
  String trip_datetime;
  String TaiXe;
  String TrangThai;
  int passenger_count;
  int travel_time_minutes;
  int delay_minutes;
  int ChiPhi;
  transportmodel({
    this.id,
    required this.trip_id,
    required this.MaChuyen,
    required this.vehicle_id,
    required this.BienSoXe,
    required this.route_id,
    required this.LoaiPhuongTien,
    required this.TuyenDuong,
    required this.start_stop,
    required this.end_stop,
    required this.trip_datetime,
    required this.TaiXe,
    required this.TrangThai,
    required this.passenger_count,
    required this.travel_time_minutes,
    required this.delay_minutes,
    required this.ChiPhi,
  });
  factory transportmodel.fromMap(Map<String, dynamic> map) {
    return transportmodel(
      id: map['_id'] is ObjectId ? map['_id'] : null,
      trip_id: (map['trip_id'] as num?)?.toInt() ?? 0,
      MaChuyen: map['MaChuyen']?.toString() ?? '',
      vehicle_id: map['vehicle_id']?.toString() ?? '',
      BienSoXe: map['BienSoXe']?.toString() ?? '',
      route_id: map['route_id']?.toString() ?? '',
      LoaiPhuongTien: map['LoaiPhuongTien']?.toString() ?? '',
      TuyenDuong: map['TuyenDuong']?.toString() ?? '',
      start_stop: map['start_stop']?.toString() ?? '',
      end_stop: map['end_stop']?.toString() ?? '',
      trip_datetime: map['trip_datetime']?.toString() ?? '',
      TaiXe: map['TaiXe']?.toString() ?? '',
      TrangThai: map['TrangThai']?.toString() ?? '',
      passenger_count: (map['passenger_count'] as num?)?.toInt() ?? 0,
      travel_time_minutes: (map['travel_time_minutes'] as num?)?.toInt() ?? 0,
      delay_minutes: (map['delay_minutes'] as num?)?.toInt() ?? 0,
      ChiPhi: (map['ChiPhi'] as num?)?.toInt() ?? 0,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      'trip_id': trip_id,
      'MaChuyen': MaChuyen,
      'vehicle_id': vehicle_id,
      'BienSoXe': BienSoXe,
      'route_id': route_id,
      'LoaiPhuongTien': LoaiPhuongTien,
      'TuyenDuong': TuyenDuong,
      'start_stop': start_stop,
      'end_stop': end_stop,
      'trip_datetime': trip_datetime,
      'TaiXe': TaiXe,
      'TrangThai': TrangThai,
      'passenger_count': passenger_count,
      'travel_time_minutes': travel_time_minutes,
      'delay_minutes': delay_minutes,
      'ChiPhi': ChiPhi,
    };
  }
}
