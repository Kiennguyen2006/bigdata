import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart';

import '../Model/transportmodel.dart';

class transport extends ChangeNotifier {
  static Db? _db;
  List<transportmodel> danhSach = [];
  bool dangTai = false;
  Future<DbCollection> _bangDuLieu() async {
    if (_db == null || !_db!.isConnected) {
      _db = await Db.create("mongodb://localhost:27017/transport");
      await _db!.open();
    }
    return _db!.collection("Giaothong");
  }
  Future<void> laydanhsach(String timkiem) async {
    dangTai = true;
    notifyListeners();
    final csdl = await _bangDuLieu();
    if (timkiem.trim().isEmpty) {
      final mang = await csdl.find().toList();
      danhSach = mang.map((x) => transportmodel.fromMap(x)).toList();
    } else {
      final mang = await csdl.find({
        'LoaiPhuongTien': {'\$regex': timkiem.trim(), '\$options': 'i'},
      }).toList();
      danhSach = mang.map((x) => transportmodel.fromMap(x)).toList();
    }

    dangTai = false;
    notifyListeners();
  }

  Future<void> them(transportmodel item) async {
    final csdl = await _bangDuLieu();
    await csdl.insertOne(item.toMap());
    await laydanhsach("");
  }

  Future<void> sua(transportmodel item) async {
    final csdl = await _bangDuLieu();
    await csdl.replaceOne({'_id': item.id}, item.toMap());
    await laydanhsach("");
  }

  Future<void> xoa(transportmodel item) async {
    final csdl = await _bangDuLieu();
    await csdl.deleteOne({'_id': item.id});
    await laydanhsach("");
  }
}
