import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transport/View/them.dart';
import 'package:transport/View/thongkeview.dart';

import '../Controller/transport.dart';
import '../Model/transportmodel.dart';
import '../View/sua.dart';

class transportview extends StatefulWidget {
  const transportview({super.key});

  @override
  State<transportview> createState() => _TenViewState();
}

class _TenViewState extends State<transportview> {
  final TextEditingController timkiem = TextEditingController();
  int _hoveredIndex = -1; // Hiệu ứng hover chuột trên Windows

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<transport>().laydanhsach("");
      }
    });
  }

  @override
  void dispose() {
    timkiem.dispose();
    super.dispose();
  }

  String _dinhDangTien(int soTien) {
    final chuoi = soTien.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return '${chuoi.replaceAllMapped(reg, (Match m) => '${m[1]}.')} đ';
  }

  Color _mauTrangThai(String trangThai) {
    if (trangThai == 'Hoàn thành') return const Color(0xFF00E676);
    if (trangThai == 'Đang vận chuyển') return const Color(0xFF00E5FF);
    if (trangThai == 'Đã hủy') return const Color(0xFFFF5252);
    return const Color(0xFFFFAB40);
  }

  void _xacNhanXoa(BuildContext context, transportmodel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Xác nhận xóa chuyến',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Bạn có chắc muốn xóa chuyến ${item.MaChuyen} (${item.BienSoXe}) không?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5252),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<transport>().xoa(item);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<transport>();
    final List<transportmodel> dsDong = ctrl.danhSach;
    final bool isSmallScreen = MediaQuery.of(context).size.width < 900;

    final int tongChuyen = dsDong.length;
    final int soHoanThanh =
        dsDong.where((e) => e.TrangThai == 'Hoàn thành').length;
    final int tongChiPhi = dsDong.fold(0, (sum, e) => sum + e.ChiPhi);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF111625),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.directions_bus_filled,
                color: Color(0xFF00E5FF),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Text(
                "HỆ THỐNG QUẢN LÝ VẬN TẢI & THỐNG KÊ DỮ LIỆU",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E293B),
                foregroundColor: const Color(0xFFBB86FC),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: const Color(0xFFBB86FC).withValues(alpha: 0.6),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ThongKeView(),
                  ),
                );
              },
              icon: const Icon(Icons.bar_chart_rounded, size: 20),
              label: const Text(
                "Thống kê Spark",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: const Color(0xFF0B0F19),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const them(),
                  ),
                );
              },
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text(
                "Thêm chuyến mới",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: isSmallScreen
            ? const EdgeInsets.all(12.0)
            : const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatCard(
                  title: "Tổng số chuyến",
                  value: "$tongChuyen chuyến",
                  icon: Icons.route_outlined,
                  accentColor: const Color(0xFF00E5FF),
                ),
                const SizedBox(width: 16),
                _buildStatCard(
                  title: "Đã hoàn thành",
                  value: "$soHoanThanh chuyến",
                  icon: Icons.check_circle_outline,
                  accentColor: const Color(0xFF00E676),
                ),
                const SizedBox(width: 16),
                _buildStatCard(
                  title: "Tổng doanh thu / chi phí",
                  value: _dinhDangTien(tongChiPhi),
                  icon: Icons.payments_outlined,
                  accentColor: const Color(0xFFBB86FC),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF13192B).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_list_alt, color: Color(0xFF00E5FF)),
                  const SizedBox(width: 12),
                  const Text(
                    "Lọc theo loại phương tiện:",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: timkiem,
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (val) =>
                          context.read<transport>().laydanhsach(val),
                      decoration: InputDecoration(
                        hintText:
                            "Nhập loại xe (VD: giường nằm, Limousine, 29 chỗ)...",
                        hintStyle: const TextStyle(
                          color: Colors.white38,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0B0F19),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: Colors.white54,
                            size: 18,
                          ),
                          onPressed: () {
                            timkiem.clear();
                            context.read<transport>().laydanhsach("");
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: const Color(0xFF00E5FF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    onPressed: () {
                      context.read<transport>().laydanhsach(timkiem.text);
                    },
                    icon: const Icon(Icons.search, size: 20),
                    label: const Text(
                      "Tìm Kiếm",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF13192B).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  children: [
                    // Tiêu đề cột bảng (Header)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2238),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text("MÃ / BIỂN SỐ", style: _headerStyle),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              "LOẠI PHƯƠNG TIỆN",
                              style: _headerStyle,
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text("TUYẾN ĐƯỜNG", style: _headerStyle),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text("TÀI XẾ", style: _headerStyle),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text("THÔNG SỐ", style: _headerStyle),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text("CHI PHÍ", style: _headerStyle),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text("TRẠNG THÁI", style: _headerStyle),
                          ),
                          SizedBox(
                            width: 90,
                            child: Text(
                              "THAO TÁC",
                              style: _headerStyle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: ctrl.dangTai
                            ? const Center(
                                key: ValueKey('loading'),
                                child: CircularProgressIndicator(
                                  color: Color(0xFF00E5FF),
                                ),
                              )
                            : dsDong.isEmpty
                                ? const Center(
                                    key: ValueKey('empty'),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.inbox_outlined,
                                          size: 54,
                                          color: Colors.white24,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          "Không tìm thấy dữ liệu chuyến xe phù hợp",
                                          style: TextStyle(
                                            color: Colors.white54,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.separated(
                                    key: const ValueKey('list'),
                                    itemCount: dsDong.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      color:
                                          Colors.white.withValues(alpha: 0.06),
                                    ),
                                    itemBuilder: (context, index) {
                                      final item = dsDong[index];
                                      final colorStatus = _mauTrangThai(
                                        item.TrangThai,
                                      );

                                      return TweenAnimationBuilder<double>(
                                        duration: Duration(
                                          milliseconds:
                                              220 + (index % 10) * 35,
                                        ),
                                        tween: Tween(begin: 0.0, end: 1.0),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, child) {
                                          return Opacity(
                                            opacity: value,
                                            child: Transform.translate(
                                              offset:
                                                  Offset(0, 14 * (1 - value)),
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: MouseRegion(
                                          onEnter: (_) => setState(
                                              () => _hoveredIndex = index),
                                          onExit: (_) =>
                                              setState(() => _hoveredIndex = -1),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            color: _hoveredIndex == index
                                                ? const Color(0xFF00E5FF)
                                                    .withValues(alpha: 0.07)
                                                : Colors.transparent,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 14,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        item.MaChuyen,
                                                        style: const TextStyle(
                                                          color:
                                                              Color(0xFF00E5FF),
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        "${item.BienSoXe} (${item.vehicle_id})",
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 3,
                                                  child: Text(
                                                    item.LoaiPhuongTien,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 4,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "[${item.route_id}] ${item.TuyenDuong}",
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 13,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        "Khởi hành: ${item.trip_datetime}",
                                                        style: const TextStyle(
                                                          color: Colors.white54,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    item.TaiXe,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "${item.passenger_count} khách • ${item.travel_time_minutes}p",
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      if (item.delay_minutes >
                                                          0)
                                                        Text(
                                                          "Trễ ${item.delay_minutes} phút",
                                                          style:
                                                              const TextStyle(
                                                            color: Color(
                                                              0xFFFF5252,
                                                            ),
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        )
                                                      else
                                                        const Text(
                                                          "Đúng giờ",
                                                          style: TextStyle(
                                                            color: Color(
                                                              0xFF00E676,
                                                            ),
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    _dinhDangTien(item.ChiPhi),
                                                    style: const TextStyle(
                                                      color: Color(0xFFBB86FC),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: colorStatus
                                                            .withValues(
                                                          alpha: 0.15,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          20,
                                                        ),
                                                        border: Border.all(
                                                          color: colorStatus
                                                              .withValues(
                                                            alpha: 0.5,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        item.TrangThai,
                                                        style: TextStyle(
                                                          color: colorStatus,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 90,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      IconButton(
                                                        tooltip: "Sửa chuyến",
                                                        icon: const Icon(
                                                          Icons.edit_note,
                                                          color:
                                                              Color(0xFF00E5FF),
                                                        ),
                                                        onPressed: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (context) =>
                                                                      sua(
                                                                dulieusua: item,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      IconButton(
                                                        tooltip: "Xóa chuyến",
                                                        icon: const Icon(
                                                          Icons.delete_outline,
                                                          color:
                                                              Color(0xFFFF5252),
                                                        ),
                                                        onPressed: () =>
                                                            _xacNhanXoa(
                                                          context,
                                                          item,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF13192B).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 26),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const TextStyle _headerStyle = TextStyle(
  color: Colors.white70,
  fontWeight: FontWeight.bold,
  fontSize: 12,
  letterSpacing: 0.5,
);