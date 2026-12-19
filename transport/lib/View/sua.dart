import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../Controller/transport.dart';
import '../Model/transportmodel.dart';

class sua extends StatefulWidget {
  final transportmodel dulieusua;
  const sua({super.key, required this.dulieusua});

  @override
  State<sua> createState() => _TenViewState();
}

class _TenViewState extends State<sua> {
  final _formKey = GlobalKey<FormState>();

  DateTime _ngayChon = DateTime.now();
  TimeOfDay _gioChon = TimeOfDay.now();

  String? vehicleid;
  String? loaiphuongtien;
  bool trangthai = true;

  final TextEditingController tripid = TextEditingController();
  final TextEditingController machuyen = TextEditingController();
  final TextEditingController biensoxe = TextEditingController();
  final TextEditingController routerid = TextEditingController();
  final TextEditingController tuyenduong = TextEditingController();
  final TextEditingController startstop = TextEditingController();
  final TextEditingController endstop = TextEditingController();
  final TextEditingController taixe = TextEditingController();
  final TextEditingController passengercount = TextEditingController();
  final TextEditingController traveltimeminutes = TextEditingController();
  final TextEditingController delayminutes = TextEditingController();
  final TextEditingController chiphi = TextEditingController();

  final List<String> loaipt = [
    'Xe con 4 chỗ',
    'Xe con 7 chỗ',
    'Taxi 4 chỗ',
    'Taxi 7 chỗ',
    'Xe Limousine 9 chỗ',
    'Xe Limousine 16 chỗ',
    'Xe khách 16 chỗ',
    'Xe khách 29 chỗ',
    'Xe khách 35 chỗ',
    'Xe khách 45 chỗ',
    'Xe khách giường nằm 40 chỗ',
    'Xe giường nằm 40 chỗ',
    'Xe buýt 30 chỗ',
    'Xe buýt 45 chỗ',
    'Xe buýt 60 chỗ',
    'Xe buýt điện 50 chỗ',
    'Xe máy',
    'Xe bán tải',
    'Xe tải nhẹ (1.5 tấn)',
    'Xe tải trung (5 tấn)',
    'Xe tải nặng (15 tấn)',
    'Xe container',
    'Tàu điện / Metro',
  ];

  static const Color _bgPage = Color(0xFF0F172A);
  static const Color _bgCard = Color(0xFF1E293B);
  static const Color _bgInput = Color(0xFF0F172A);
  static const Color _accent = Color(0xFF2DD4BF);
  static const Color _border = Color(0xFF334155);

  @override
  void initState() {
    super.initState();
    final item = widget.dulieusua;
    tripid.text = item.trip_id.toString();
    machuyen.text = item.MaChuyen;
    biensoxe.text = item.BienSoXe;
    routerid.text = item.route_id;
    tuyenduong.text = item.TuyenDuong;
    startstop.text = item.start_stop;
    endstop.text = item.end_stop;
    taixe.text = item.TaiXe;
    passengercount.text = item.passenger_count.toString();
    traveltimeminutes.text = item.travel_time_minutes.toString();
    delayminutes.text = item.delay_minutes.toString();
    chiphi.text = item.ChiPhi.toString();

    vehicleid = item.vehicle_id;
    loaiphuongtien = item.LoaiPhuongTien;
    trangthai = (item.TrangThai == "Hoạt động");

    final ngayGioCu = DateTime.tryParse(item.trip_datetime);
    if (ngayGioCu != null) {
      _ngayChon = ngayGioCu;
      _gioChon = TimeOfDay(hour: ngayGioCu.hour, minute: ngayGioCu.minute);
    }

    Future.microtask(() {
      if (mounted && context.read<transport>().danhSach.isEmpty) {
        context.read<transport>().laydanhsach("");
      }
    });
  }

  @override
  void dispose() {
    tripid.dispose();
    machuyen.dispose();
    biensoxe.dispose();
    routerid.dispose();
    tuyenduong.dispose();
    startstop.dispose();
    endstop.dispose();
    taixe.dispose();
    passengercount.dispose();
    traveltimeminutes.dispose();
    delayminutes.dispose();
    chiphi.dispose();
    super.dispose();
  }

  // --- CÁC HÀM KIỂM TRA ĐỊNH DẠNG (VALIDATORS) ---
  String? _kiemTraBienSo(String? v) {
    final text = v?.trim().toUpperCase() ?? "";
    if (text.isEmpty) return "Không được để trống biển số xe";
    final regexBienSo = RegExp(r'^[1-9][0-9][A-Z]{1,2}[0-9]?-?[0-9]{3}\.?[0-9]{2}$');
    if (!regexBienSo.hasMatch(text)) {
      return "Sai định dạng (VD: 29A-123.45 hoặc 30H-12345)";
    }
    return null;
  }

  String? _kiemTraTenTuyen(String? v) {
    final text = v?.trim() ?? "";
    if (text.isEmpty) return "Vui lòng nhập tên tuyến đường";
    if (text.length < 3) return "Tên tuyến phải từ 3 ký tự trở lên";
    return null;
  }

  String? _kiemTraDiemDung(String? v, String tenTruong, {String? diemSoSanh}) {
    final text = v?.trim() ?? "";
    if (text.isEmpty) return "Vui lòng nhập $tenTruong";
    if (text.length < 2) return "$tenTruong quá ngắn";
    if (diemSoSanh != null &&
        diemSoSanh.trim().isNotEmpty &&
        text.toLowerCase() == diemSoSanh.trim().toLowerCase()) {
      return "Điểm kết thúc không được trùng điểm bắt đầu";
    }
    return null;
  }

  String? _kiemTraTaiXe(String? v) {
    final text = v?.trim() ?? "";
    if (text.isEmpty) return "Vui lòng nhập tên tài xế";
    if (text.length < 2) return "Tên tài xế phải từ 2 ký tự trở lên";
    final regexTen = RegExp(r'^[a-zA-ZÀ-ỹ\s]+$');
    if (!regexTen.hasMatch(text)) {
      return "Tên tài xế chỉ được chứa chữ cái, không nhập số/ký tự lạ";
    }
    return null;
  }

  String? _kiemTraSoNguyen(
    String? v,
    String tenTruong, {
    int min = 0,
    int? max,
  }) {
    final text = v?.trim() ?? "";
    if (text.isEmpty) return "Vui lòng nhập $tenTruong";
    final so = int.tryParse(text);
    if (so == null) return "$tenTruong phải là số nguyên hợp lệ";
    if (so < min) return "$tenTruong phải >= $min";
    if (max != null && so > max) return "$tenTruong tối đa là $max";
    return null;
  }

  Future<void> _chonNgay() async {
    final ngayMoi = await showDatePicker(
      context: context,
      initialDate: _ngayChon,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (ngayMoi != null) setState(() => _ngayChon = ngayMoi);
  }

  Future<void> _chonGio() async {
    final gioMoi = await showTimePicker(
      context: context,
      initialTime: _gioChon,
    );
    if (gioMoi != null) setState(() => _gioChon = gioMoi);
  }

  InputDecoration _inputStyle(String label, IconData icon, {bool isLocked = false}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
      floatingLabelStyle: const TextStyle(color: _accent, fontWeight: FontWeight.w600),
      errorStyle: const TextStyle(color: Color(0xFFF87171), fontSize: 12),
      prefixIcon: Icon(icon, size: 19, color: isLocked ? Colors.amber : _accent),
      suffixIcon: isLocked
          ? const Icon(Icons.lock_outline, size: 16, color: Colors.white38)
          : null,
      filled: true,
      fillColor: isLocked ? const Color(0xFF162032) : _bgInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isLocked ? _border : _accent, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.6),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _accent, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: _border, height: 1),
          ),
          ...children,
        ],
      ),
    );
  }

  Future<void> _xuLySua() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng kiểm tra và sửa các ô báo đỏ bên trên!"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final String thoiGianChuan =
        "${_ngayChon.year}-${_ngayChon.month.toString().padLeft(2, '0')}-${_ngayChon.day.toString().padLeft(2, '0')} "
        "${_gioChon.hour.toString().padLeft(2, '0')}:${_gioChon.minute.toString().padLeft(2, '0')}:00";

    final transportmodel duLieuCapNhat = transportmodel(
      id: widget.dulieusua.id,
      trip_id: int.tryParse(tripid.text.trim()) ?? widget.dulieusua.trip_id,
      MaChuyen: machuyen.text.trim(),
      vehicle_id: vehicleid ?? "",
      BienSoXe: biensoxe.text.trim().toUpperCase(),
      route_id: routerid.text.trim().toUpperCase(),
      LoaiPhuongTien: loaiphuongtien!,
      TuyenDuong: tuyenduong.text.trim(),
      start_stop: startstop.text.trim(),
      end_stop: endstop.text.trim(),
      trip_datetime: thoiGianChuan,
      TaiXe: taixe.text.trim(),
      TrangThai: trangthai ? "Hoạt động" : "Ngừng hoạt động",
      passenger_count: int.parse(passengercount.text.trim()),
      travel_time_minutes: int.parse(traveltimeminutes.text.trim()),
      delay_minutes: int.parse(delayminutes.text.trim()),
      ChiPhi: int.parse(chiphi.text.trim()),
    );

    await context.read<transport>().sua(duLieuCapNhat);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<transport>();

    final Set<String> tapMaXe = ctrl.danhSach
        .map((x) => x.vehicle_id)
        .whereType<String>()
        .where((id) => id.trim().isNotEmpty)
        .toSet();
    if (vehicleid != null && vehicleid!.trim().isNotEmpty) {
      tapMaXe.add(vehicleid!);
    }
    final List<String> dsMaXeKhongTrung = tapMaXe.toList();

    final List<String> dsLoaiPtHopLe = List<String>.from(loaipt);
    if (loaiphuongtien != null &&
        loaiphuongtien!.trim().isNotEmpty &&
        !dsLoaiPtHopLe.contains(loaiphuongtien)) {
      dsLoaiPtHopLe.add(loaiphuongtien!);
    }

    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(
        title: const Text(
          "Cập nhật chuyến vận tải",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: _bgCard,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: _border, height: 1),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  _buildSectionCard(
                    title: "Thông tin chuyến & Phương tiện",
                    icon: Icons.directions_bus_filled,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: tripid,
                              readOnly: true,
                              style: const TextStyle(
                                  color: Colors.amber, fontWeight: FontWeight.bold),
                              decoration: _inputStyle("Trip ID (Cố định)", Icons.tag,
                                  isLocked: true),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: machuyen,
                              readOnly: true,
                              style: const TextStyle(
                                  color: Colors.amber, fontWeight: FontWeight.bold),
                              decoration: _inputStyle(
                                  "Mã chuyến (Cố định)", Icons.qr_code,
                                  isLocked: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: dsMaXeKhongTrung.contains(vehicleid)
                                  ? vehicleid
                                  : null,
                              dropdownColor: _bgCard,
                              style: const TextStyle(color: Colors.white),
                              isExpanded: true,
                              decoration: _inputStyle("Mã xe", Icons.vpn_key),
                              items: dsMaXeKhongTrung
                                  .map((id) => DropdownMenuItem(
                                        value: id,
                                        child: Text(id, overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() => vehicleid = v),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: biensoxe,
                              textCapitalization: TextCapitalization.characters,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputStyle(
                                  "Biển số xe * (VD: 29A-123.45)", Icons.credit_card),
                              validator: _kiemTraBienSo,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: dsLoaiPtHopLe.contains(loaiphuongtien)
                            ? loaiphuongtien
                            : null,
                        dropdownColor: _bgCard,
                        style: const TextStyle(color: Colors.white),
                        isExpanded: true,
                        decoration: _inputStyle(
                            "Loại phương tiện *", Icons.local_shipping_outlined),
                        items: dsLoaiPtHopLe
                            .map((x) => DropdownMenuItem(
                                  value: x,
                                  child: Text(x, overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => loaiphuongtien = v),
                        validator: (v) =>
                            v == null ? "Vui lòng chọn loại phương tiện" : null,
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    title: "Lộ trình & Thời gian khởi hành",
                    icon: Icons.route,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: routerid,
                              textCapitalization: TextCapitalization.characters,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputStyle("Mã tuyến", Icons.alt_route),
                              validator: (v) {
                                final text = v?.trim() ?? "";
                                if (text.isNotEmpty &&
                                    !RegExp(r'^[a-zA-Z0-9\-_]+$').hasMatch(text)) {
                                  return "Chỉ gồm chữ, số và dấu -";
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: tuyenduong,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputStyle("Tên tuyến đường *", Icons.map),
                              validator: _kiemTraTenTuyen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: startstop,
                              style: const TextStyle(color: Colors.white),
                              decoration:
                                  _inputStyle("Điểm bắt đầu *", Icons.trip_origin),
                              validator: (v) => _kiemTraDiemDung(v, "điểm bắt đầu"),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: endstop,
                              style: const TextStyle(color: Colors.white),
                              decoration:
                                  _inputStyle("Điểm kết thúc *", Icons.location_on),
                              validator: (v) => _kiemTraDiemDung(
                                v,
                                "điểm kết thúc",
                                diemSoSanh: startstop.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _bgInput,
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: _border),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: _chonNgay,
                              icon: const Icon(Icons.calendar_today, size: 18, color: _accent),
                              label: Text(
                                "Ngày: ${_ngayChon.day.toString().padLeft(2, '0')}/${_ngayChon.month.toString().padLeft(2, '0')}/${_ngayChon.year}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _bgInput,
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: _border),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: _chonGio,
                              icon: const Icon(Icons.access_time, size: 18, color: _accent),
                              label: Text(
                                "Giờ: ${_gioChon.hour.toString().padLeft(2, '0')}:${_gioChon.minute.toString().padLeft(2, '0')}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    title: "Tài xế & Chi phí vận hành",
                    icon: Icons.analytics_outlined,
                    children: [
                      TextFormField(
                        controller: taixe,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputStyle("Tên tài xế *", Icons.person),
                        validator: _kiemTraTaiXe,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: passengercount,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration:
                                  _inputStyle("Số hành khách *", Icons.groups),
                              validator: (v) =>
                                  _kiemTraSoNguyen(v, "số hành khách", min: 0, max: 100),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: chiphi,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration:
                                  _inputStyle("Chi phí (VNĐ) *", Icons.payments),
                              validator: (v) =>
                                  _kiemTraSoNguyen(v, "chi phí", min: 0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: traveltimeminutes,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: _inputStyle(
                                  "Thời gian đi (phút) *", Icons.timer),
                              validator: (v) =>
                                  _kiemTraSoNguyen(v, "thời gian đi", min: 1),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: delayminutes,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: _inputStyle(
                                  "Thời gian trễ (phút) *", Icons.warning_amber),
                              validator: (v) =>
                                  _kiemTraSoNguyen(v, "thời gian trễ", min: 0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: trangthai
                              ? const Color(0xFF10B981).withOpacity(0.12)
                              : const Color(0xFFEF4444).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: trangthai
                                ? const Color(0xFF10B981).withOpacity(0.4)
                                : const Color(0xFFEF4444).withOpacity(0.4),
                          ),
                        ),
                        child: SwitchListTile(
                          title: const Text(
                            "Trạng thái hoạt động",
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                          subtitle: Text(
                            trangthai ? "Đang hoạt động" : "Ngừng hoạt động",
                            style: TextStyle(
                              color: trangthai
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFFF87171),
                            ),
                          ),
                          activeColor: const Color(0xFF10B981),
                          value: trangthai,
                          onChanged: (v) => setState(() => trangthai = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: _bgCard,
          border: Border(top: BorderSide(color: _border)),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: _border),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Quay lại", style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _xuLySua,
                    icon: const Icon(Icons.save_as),
                    label: const Text("Lưu cập nhật",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}