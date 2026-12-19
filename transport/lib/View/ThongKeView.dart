import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Controller/thongke_controller.dart';
import '../Model/thongke_models.dart';

class ThongKeView extends StatefulWidget {
  const ThongKeView({super.key});

  @override
  State<ThongKeView> createState() => _ThongKeViewState();
}

class _ThongKeViewState extends State<ThongKeView> {
  // Bảng màu Dark Glassmorphism đồng bộ với transportview
  static const Color _bgPage = Color(0xFF080C16);
  static const Color _bgAppBar = Color(0xFF0F1524);
  static const Color _bgCard = Color(0xFF12192B);
  static const Color _bgCardAlt = Color(0xFF172036);
  static const Color _bgHeader = Color(0xFF1C2742);

  static const Color _cyan = Color(0xFF00E5FF);
  static const Color _green = Color(0xFF00E676);
  static const Color _purple = Color(0xFFBB86FC);
  static const Color _amber = Color(0xFFFFAB40);
  static const Color _red = Color(0xFFFF5252);

  final ScrollController _scrollCtrl = ScrollController();
  final _keyTongQuan = GlobalKey();
  final _keyTrangThai = GlobalKey();
  final _keyLoaiXe = GlobalKey();
  final _keyTuyenDuong = GlobalKey();
  final _keyTaiXe = GlobalKey();
  final _keyPhuongTien = GlobalKey();

  // Bộ lọc tìm kiếm nhanh cho từng bảng lớn
  String _searchTuyen = '';
  String _searchTaiXe = '';
  String _searchXe = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<ThongKeController>().taiToanBoThongKe();
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _cuonToi(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  String _tien(int soTien) {
    final chuoi = soTien.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return '${chuoi.replaceAllMapped(reg, (Match m) => '${m[1]}.')} đ';
  }

  String _tienGon(int soTien) {
    if (soTien >= 1000000000) {
      return '${(soTien / 1000000000).toStringAsFixed(2)} Tỷ';
    }
    if (soTien >= 1000000) {
      return '${(soTien / 1000000).toStringAsFixed(1)} Tr';
    }
    return _tien(soTien);
  }

  Color _mauTrangThai(String tt) {
    final s = tt.toLowerCase();
    if (s.contains('hoàn thành')) return _green;
    if (s.contains('đang')) return _cyan;
    if (s.contains('chờ')) return _amber;
    return _red;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<ThongKeController>();
    final bool isDesktop = MediaQuery.of(context).size.width >= 1150;

    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bgAppBar,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _cyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _cyan.withValues(alpha: 0.45)),
              ),
              child: const Icon(Icons.insights_rounded, color: _cyan, size: 22),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TRUNG TÂM PHÂN TÍCH & THỐNG KÊ DỮ LIỆU PYSPARK",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
                Text(
                  "Nguồn dữ liệu phân tán: MongoDB / transport (6 collections)",
                  style: TextStyle(fontSize: 11.5, color: Colors.white54),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _bgCardAlt,
                foregroundColor: _cyan,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: _cyan.withValues(alpha: 0.5)),
                ),
              ),
              onPressed: () => ctrl.taiToanBoThongKe(),
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: const Text("Đồng bộ dữ liệu",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: _bgPage.withValues(alpha: 0.7),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _navChip("1. Tổng quan", Icons.dashboard_rounded, _cyan,
                      () => _cuonToi(_keyTongQuan)),
                  _navChip("2. Trạng thái", Icons.donut_large_rounded, _green,
                      () => _cuonToi(_keyTrangThai)),
                  _navChip("3. Loại phương tiện", Icons.bar_chart_rounded,
                      _cyan, () => _cuonToi(_keyLoaiXe)),
                  _navChip("4. Tuyến đường", Icons.alt_route_rounded, _purple,
                      () => _cuonToi(_keyTuyenDuong)),
                  _navChip("5. Tài xế", Icons.badge_rounded, _amber,
                      () => _cuonToi(_keyTaiXe)),
                  _navChip("6. Phương tiện", Icons.local_shipping_rounded,
                      _red, () => _cuonToi(_keyPhuongTien)),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ctrl.dangTai
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: _cyan),
                  SizedBox(height: 14),
                  Text("Đang tổng hợp dữ liệu từ 6 bảng PySpark...",
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            )
          : ctrl.loi != null
              ? Center(
                  child: Text(ctrl.loi!,
                      style: const TextStyle(color: _red, fontSize: 15)),
                )
              : SingleChildScrollView(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. TỔNG QUAN (tongquan)
                          Container(
                            key: _keyTongQuan,
                            child: _buildTongQuanSection(ctrl),
                          ),

                          // 2. TRẠNG THÁI (trangthai) - Donut Chart + Bảng chi tiết
                          Container(
                            key: _keyTrangThai,
                            child: _buildTrangThaiSection(ctrl, isDesktop),
                          ),

                          // 3. LOẠI PHƯƠNG TIỆN (loaiphuongtien) - Biểu đồ cột + Bảng
                          Container(
                            key: _keyLoaiXe,
                            child: _buildLoaiXeSection(ctrl, isDesktop),
                          ),

                          // 4. TUYẾN ĐƯỜNG (tuyenduong) - Biểu đồ Top 10 + Bảng đầy đủ
                          Container(
                            key: _keyTuyenDuong,
                            child: _buildTuyenDuongSection(ctrl, isDesktop),
                          ),

                          // 5. TÀI XẾ (taixe) - Biểu đồ Top 10 + Bảng có tìm kiếm
                          Container(
                            key: _keyTaiXe,
                            child: _buildTaiXeSection(ctrl, isDesktop),
                          ),

                          // 6. PHƯƠNG TIỆN (phuongtien) - Biểu đồ Top 10 + Bảng có tìm kiếm
                          Container(
                            key: _keyPhuongTien,
                            child: _buildPhuongTienSection(ctrl, isDesktop),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _navChip(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                    color: color, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Khung bao bọc mỗi Section BI chuyên nghiệp
  Widget _biSection({
    required String badge,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    Widget? trailing,
    required Widget chartArea,
    required Widget tableArea,
    required bool isDesktop,
    int chartFlex = 5,
    int tableFlex = 6,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 26),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header của Section
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          Divider(color: Colors.white.withValues(alpha: 0.09), height: 28),

          // Khu vực hiển thị song song BIỂU ĐỒ và BẢNG BIỂU
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: chartFlex, child: chartArea),
                const SizedBox(width: 20),
                Expanded(flex: tableFlex, child: tableArea),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                chartArea,
                const SizedBox(height: 18),
                tableArea,
              ],
            ),
        ],
      ),
    );
  }

  Widget _subBox({
    required String label,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgPage.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  // =========================================================================
  // 1. SECTION TỔNG QUAN (tongquan)
  // =========================================================================
  Widget _buildTongQuanSection(ThongKeController ctrl) {
    final tq = ctrl.tongQuan;
    final tyLe = (tq?.tyLeHoanThanh ?? 0).clamp(0.0, 100.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 26),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_bgCard, _bgHeader.withValues(alpha: 0.85)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cyan.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_rounded, color: _cyan, size: 22),
              const SizedBox(width: 10),
              const Text(
                "CHỈ SỐ TỔNG HỢP TOÀN HỆ THỐNG (collection: tongquan)",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _green.withValues(alpha: 0.5)),
                ),
                child: Text(
                  "Hiệu suất hoàn thành: ${tyLe.toStringAsFixed(2)}%",
                  style: const TextStyle(
                      color: _green, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 900;
              final cards = [
                _kpiTile("Tổng số chuyến", "${tq?.tongSoChuyen ?? 0}",
                    "Chuyến vận tải", Icons.directions_bus_filled, _cyan),
                _kpiTile("Tổng giá trị đơn", _tienGon(tq?.tongChiPhi ?? 0),
                    _tien(tq?.tongChiPhi ?? 0), Icons.account_balance, _purple),
                _kpiTile(
                    "Doanh thu thực thu",
                    _tienGon(tq?.doanhThuHoanThanh ?? 0),
                    _tien(tq?.doanhThuHoanThanh ?? 0),
                    Icons.paid_rounded,
                    _green),
                _kpiTile("Chi phí TB / chuyến", _tien(tq?.chiPhiTrungBinh ?? 0),
                    "Bình quân mỗi lượt", Icons.calculate_rounded, _amber),
                _kpiTile("Tỷ lệ hoàn thành", "${tyLe.toStringAsFixed(2)}%",
                    "Trên tổng số chuyến", Icons.verified_rounded, _green),
              ];
              if (isNarrow) {
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: cards
                      .map((c) => SizedBox(width: 240, child: c))
                      .toList(),
                );
              }
              return Row(
                children: cards
                    .map((c) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: c,
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _kpiTile(
      String title, String bigVal, String subVal, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgPage.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style:
                      const TextStyle(color: Colors.white60, fontSize: 12.5)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            bigVal,
            style: TextStyle(
                color: color, fontSize: 20, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subVal,
            style: const TextStyle(color: Colors.white38, fontSize: 11.5),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 2. SECTION TRẠNG THÁI (trangthai) - DONUT CHART + BẢNG CHI TIẾT
  // =========================================================================
  Widget _buildTrangThaiSection(ThongKeController ctrl, bool isDesktop) {
    final ds = ctrl.dsTrangThai;
    final tongChuyen = ds.fold(0, (s, e) => s + e.soLuongChuyen);

    final chartArea = _subBox(
      label: "BIỂU ĐỒ TRÒN TỶ TRỌNG TRẠNG THÁI (DONUT CHART)",
      icon: Icons.donut_large_rounded,
      color: _green,
      child: ds.isEmpty
          ? const Text("Chưa có dữ liệu", style: TextStyle(color: Colors.white54))
          : Row(
              children: [
                SizedBox(
                  width: 170,
                  height: 170,
                  child: CustomPaint(
                    painter: _DonutChartPainter(
                      values:
                          ds.map((e) => e.soLuongChuyen.toDouble()).toList(),
                      colors: ds.map((e) => _mauTrangThai(e.trangThai)).toList(),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "$tongChuyen",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text("Chuyến",
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 11.5)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: ds.map((e) {
                      final mau = _mauTrangThai(e.trangThai);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: mau,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.trangThai,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13)),
                                  Text(
                                      "${e.soLuongChuyen} chuyến (${e.tyLePhanTram}%)",
                                      style: TextStyle(
                                          color: mau,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );

    final tableArea = _subBox(
      label: "BẢNG SỐ LIỆU CHI TIẾT TRẠNG THÁI",
      icon: Icons.table_rows_rounded,
      color: _green,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(_bgHeader),
          columns: const [
            DataColumn(label: Text("Trạng thái", style: _colStyleGreen)),
            DataColumn(
                numeric: true,
                label: Text("Số lượng chuyến", style: _colStyleGreen)),
            DataColumn(
                numeric: true, label: Text("Tỷ lệ (%)", style: _colStyleGreen)),
            DataColumn(
                numeric: true,
                label: Text("Tổng chi phí", style: _colStyleGreen)),
          ],
          rows: ds.map((e) {
            final mau = _mauTrangThai(e.trangThai);
            return DataRow(cells: [
              DataCell(Row(
                children: [
                  Icon(Icons.circle, size: 9, color: mau),
                  const SizedBox(width: 8),
                  Text(e.trangThai,
                      style: TextStyle(
                          color: mau, fontWeight: FontWeight.bold)),
                ],
              )),
              DataCell(Text("${e.soLuongChuyen}",
                  style: const TextStyle(color: Colors.white))),
              DataCell(Text("${e.tyLePhanTram}%",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold))),
              DataCell(Text(_tien(e.tongChiPhi),
                  style: const TextStyle(
                      color: _cyan, fontWeight: FontWeight.w600))),
            ]);
          }).toList(),
        ),
      ),
    );

    return _biSection(
      badge: "COLLECTION: trangthai",
      title: "Phân tích Cơ cấu Trạng thái Chuyến đi",
      subtitle:
          "Biểu đồ vòng tròn tỷ trọng & bảng đối chiếu doanh thu theo trạng thái",
      icon: Icons.pie_chart_rounded,
      accent: _green,
      isDesktop: isDesktop,
      chartFlex: 5,
      tableFlex: 6,
      chartArea: chartArea,
      tableArea: tableArea,
    );
  }

  // =========================================================================
  // 3. SECTION LOẠI PHƯƠNG TIỆN (loaiphuongtien) - CỘT ĐỨNG + BẢNG
  // =========================================================================
  Widget _buildLoaiXeSection(ThongKeController ctrl, bool isDesktop) {
    final ds = ctrl.dsLoaiPhuongTien;
    final maxRev = ds.isEmpty
        ? 1
        : ds.map((e) => e.tongDoanhThu).reduce((a, b) => a > b ? a : b);

    final chartArea = _subBox(
      label: "BIỂU ĐỒ CỘT DOANH THU & LƯỢT VẬN CHUYỂN",
      icon: Icons.bar_chart_rounded,
      color: _cyan,
      child: ds.isEmpty
          ? const Text("Chưa có dữ liệu", style: TextStyle(color: Colors.white54))
          : SizedBox(
              height: 230,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: ds.map((e) {
                  final ratio = maxRev == 0 ? 0.0 : e.tongDoanhThu / maxRev;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _tienGon(e.tongDoanhThu),
                            style: const TextStyle(
                                color: _cyan,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "(${e.soLuotVanChuyen} lượt)",
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 10),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: (145 * ratio).clamp(10.0, 145.0),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [_cyan, _purple.withValues(alpha: 0.45)],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            e.loaiPhuongTien,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
    );

    final tableArea = _subBox(
      label: "BẢNG BIÊN ĐỘ CHI PHÍ & DOANH THU THEO LOẠI XE",
      icon: Icons.table_chart_rounded,
      color: _cyan,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(_bgHeader),
          columnSpacing: 18,
          columns: const [
            DataColumn(label: Text("Loại phương tiện", style: _colStyleCyan)),
            DataColumn(
                numeric: true, label: Text("Số lượt", style: _colStyleCyan)),
            DataColumn(
                numeric: true,
                label: Text("Tổng doanh thu", style: _colStyleCyan)),
            DataColumn(
                numeric: true, label: Text("Thấp nhất", style: _colStyleCyan)),
            DataColumn(
                numeric: true, label: Text("Cao nhất", style: _colStyleCyan)),
            DataColumn(
                numeric: true, label: Text("Trung bình", style: _colStyleCyan)),
          ],
          rows: ds.map((e) {
            return DataRow(cells: [
              DataCell(Text(e.loaiPhuongTien,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600))),
              DataCell(Text("${e.soLuotVanChuyen}",
                  style: const TextStyle(color: Colors.white))),
              DataCell(Text(_tien(e.tongDoanhThu),
                  style: const TextStyle(
                      color: _green, fontWeight: FontWeight.bold))),
              DataCell(Text(_tienGon(e.chiPhiThapNhat),
                  style: const TextStyle(color: Colors.white70))),
              DataCell(Text(_tienGon(e.chiPhiCaoNhat),
                  style: const TextStyle(color: Colors.white70))),
              DataCell(Text(_tien(e.chiPhiTrungBinh),
                  style: const TextStyle(
                      color: _amber, fontWeight: FontWeight.w600))),
            ]);
          }).toList(),
        ),
      ),
    );

    return _biSection(
      badge: "COLLECTION: loaiphuongtien",
      title: "Hiệu quả Kinh doanh theo Loại Phương tiện",
      subtitle:
          "Biểu đồ cột so sánh doanh thu & bảng thống kê Min / Max / Trung bình",
      icon: Icons.directions_bus_filled_rounded,
      accent: _cyan,
      isDesktop: isDesktop,
      chartFlex: 4,
      tableFlex: 6,
      chartArea: chartArea,
      tableArea: tableArea,
    );
  }

  // =========================================================================
  // 4. SECTION TUYẾN ĐƯỜNG (tuyenduong) - BIỂU ĐỒ TOP 10 + BẢNG CÓ TÌM KIẾM
  // =========================================================================
  Widget _buildTuyenDuongSection(ThongKeController ctrl, bool isDesktop) {
    final all = ctrl.dsTuyenDuong;
    final filtered = _searchTuyen.isEmpty
        ? all
        : all
            .where((e) => e.tuyenDuong
                .toLowerCase()
                .contains(_searchTuyen.toLowerCase()))
            .toList();

    final maxRev = all.isEmpty
        ? 1
        : all.map((e) => e.tongDoanhThu).reduce((a, b) => a > b ? a : b);

    final chartArea = _subBox(
      label: "BIỂU ĐỒ TOP 10 TUYẾN ĐƯỜNG DOANH THU CAO NHẤT",
      icon: Icons.leaderboard_rounded,
      color: _purple,
      child: Column(
        children: List.generate(all.take(10).length, (i) {
          final e = all[i];
          return _rankBarRow(
            rank: i + 1,
            title: e.tuyenDuong,
            sub:
                "${e.soChuyen} chuyến • Hoàn thành: ${e.soChuyenHoanThanh} • TB: ${_tienGon(e.chiPhiTrungBinh)}",
            rightText: _tienGon(e.tongDoanhThu),
            ratio: maxRev == 0 ? 0 : e.tongDoanhThu / maxRev,
            color: _purple,
          );
        }),
      ),
    );

    final tableArea = _subBox(
      label: "BẢNG CHI TIẾT TUYẾN ĐƯỜNG (${filtered.length}/${all.length} tuyến)",
      icon: Icons.table_view_rounded,
      color: _purple,
      child: SizedBox(
        height: 460,
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(_bgHeader),
              columnSpacing: 16,
              columns: const [
                DataColumn(label: Text("#", style: _colStylePurple)),
                DataColumn(label: Text("Điểm đi", style: _colStylePurple)),
                DataColumn(label: Text("Điểm đến", style: _colStylePurple)),
                DataColumn(
                    numeric: true,
                    label: Text("Chuyến", style: _colStylePurple)),
                DataColumn(
                    numeric: true,
                    label: Text("Hoàn thành", style: _colStylePurple)),
                DataColumn(
                    numeric: true,
                    label: Text("Doanh thu", style: _colStylePurple)),
                DataColumn(
                    numeric: true,
                    label: Text("Chi phí TB", style: _colStylePurple)),
              ],
              rows: List.generate(filtered.length, (i) {
                final e = filtered[i];
                return DataRow(cells: [
                  DataCell(Text("${i + 1}",
                      style: const TextStyle(color: Colors.white54))),
                  DataCell(Text(e.diemDi,
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text(e.diemDen,
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text("${e.soChuyen}",
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text("${e.soChuyenHoanThanh}",
                      style: const TextStyle(
                          color: _green, fontWeight: FontWeight.bold))),
                  DataCell(Text(_tien(e.tongDoanhThu),
                      style: const TextStyle(
                          color: _purple, fontWeight: FontWeight.bold))),
                  DataCell(Text(_tien(e.chiPhiTrungBinh),
                      style: const TextStyle(color: Colors.white70))),
                ]);
              }),
            ),
          ),
        ),
      ),
    );

    return _biSection(
      badge: "COLLECTION: tuyenduong",
      title: "Thống kê Doanh thu & Lưu lượng Tuyến đường",
      subtitle:
          "Biểu đồ xếp hạng Top 10 tuyến dẫn đầu & bảng tra cứu đầy đủ 20 tuyến",
      icon: Icons.alt_route_rounded,
      accent: _purple,
      isDesktop: isDesktop,
      chartFlex: 5,
      tableFlex: 6,
      trailing: _miniSearchBox(
        hint: "Lọc tuyến đường...",
        onChanged: (v) => setState(() => _searchTuyen = v),
      ),
      chartArea: chartArea,
      tableArea: tableArea,
    );
  }

  // =========================================================================
  // 5. SECTION TÀI XẾ (taixe) - BIỂU ĐỒ TOP 10 + BẢNG CÓ TÌM KIẾM
  // =========================================================================
  Widget _buildTaiXeSection(ThongKeController ctrl, bool isDesktop) {
    final all = ctrl.dsTaiXe;
    final filtered = _searchTaiXe.isEmpty
        ? all
        : all
            .where((e) =>
                e.taiXe.toLowerCase().contains(_searchTaiXe.toLowerCase()) ||
                e.tuyenChayNhieuNhat
                    .toLowerCase()
                    .contains(_searchTaiXe.toLowerCase()))
            .toList();

    final maxRev = all.isEmpty
        ? 1
        : all.map((e) => e.tongDoanhThu).reduce((a, b) => a > b ? a : b);

    final chartArea = _subBox(
      label: "BIỂU ĐỒ TOP 10 TÀI XẾ DOANH THU CAO NHẤT",
      icon: Icons.emoji_events_rounded,
      color: _amber,
      child: Column(
        children: List.generate(all.take(10).length, (i) {
          final e = all[i];
          return _rankBarRow(
            rank: i + 1,
            title: e.taiXe,
            sub:
                "${e.tongSoChuyen} chuyến (Hoàn thành: ${e.soChuyenHoanThanh}) • Tuyến chính: ${e.tuyenChayNhieuNhat}",
            rightText: _tienGon(e.tongDoanhThu),
            ratio: maxRev == 0 ? 0 : e.tongDoanhThu / maxRev,
            color: _amber,
          );
        }),
      ),
    );

    final tableArea = _subBox(
      label:
          "BẢNG XẾP HẠNG TÀI XẾ (Hiển thị ${filtered.take(30).length}/${filtered.length} tài xế)",
      icon: Icons.badge_rounded,
      color: _amber,
      child: SizedBox(
        height: 460,
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(_bgHeader),
              columnSpacing: 16,
              columns: const [
                DataColumn(label: Text("Top", style: _colStyleAmber)),
                DataColumn(label: Text("Họ tên tài xế", style: _colStyleAmber)),
                DataColumn(
                    numeric: true,
                    label: Text("Tổng chuyến", style: _colStyleAmber)),
                DataColumn(
                    numeric: true,
                    label: Text("Hoàn thành", style: _colStyleAmber)),
                DataColumn(
                    numeric: true,
                    label: Text("Tổng doanh thu", style: _colStyleAmber)),
                DataColumn(
                    label: Text("Tuyến chạy nhiều nhất", style: _colStyleAmber)),
              ],
              rows: List.generate(filtered.take(30).length, (i) {
                final e = filtered[i];
                return DataRow(cells: [
                  DataCell(Text("${i + 1}",
                      style: const TextStyle(color: Colors.white54))),
                  DataCell(Text(e.taiXe,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600))),
                  DataCell(Text("${e.tongSoChuyen}",
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text("${e.soChuyenHoanThanh}",
                      style: const TextStyle(
                          color: _green, fontWeight: FontWeight.bold))),
                  DataCell(Text(_tien(e.tongDoanhThu),
                      style: const TextStyle(
                          color: _amber, fontWeight: FontWeight.bold))),
                  DataCell(Text(e.tuyenChayNhieuNhat,
                      style: const TextStyle(color: Colors.white70))),
                ]);
              }),
            ),
          ),
        ),
      ),
    );

    return _biSection(
      badge: "COLLECTION: taixe",
      title: "Thống kê Năng suất & Doanh thu Tài xế (${all.length} tài xế)",
      subtitle:
          "Biểu đồ Top 10 tài xế dẫn đầu & bảng tra cứu chi tiết tuyến sở trường",
      icon: Icons.badge_rounded,
      accent: _amber,
      isDesktop: isDesktop,
      chartFlex: 5,
      tableFlex: 6,
      trailing: _miniSearchBox(
        hint: "Tìm tên tài xế / tuyến...",
        onChanged: (v) => setState(() => _searchTaiXe = v),
      ),
      chartArea: chartArea,
      tableArea: tableArea,
    );
  }

  // =========================================================================
  // 6. SECTION PHƯƠNG TIỆN (phuongtien) - BIỂU ĐỒ TOP 10 + BẢNG CÓ TÌM KIẾM
  // =========================================================================
  Widget _buildPhuongTienSection(ThongKeController ctrl, bool isDesktop) {
    final all = ctrl.dsPhuongTien;
    final filtered = _searchXe.isEmpty
        ? all
        : all
            .where((e) =>
                e.bienSoXe.toLowerCase().contains(_searchXe.toLowerCase()) ||
                e.loaiPhuongTien
                    .toLowerCase()
                    .contains(_searchXe.toLowerCase()) ||
                e.taiXeChinh.toLowerCase().contains(_searchXe.toLowerCase()) ||
                e.maTinh.toLowerCase().contains(_searchXe.toLowerCase()))
            .toList();

    final maxRev = all.isEmpty
        ? 1
        : all.map((e) => e.tongDoanhThuXe).reduce((a, b) => a > b ? a : b);

    final chartArea = _subBox(
      label: "BIỂU ĐỒ TOP 10 XE CÓ DOANH THU CAO NHẤT",
      icon: Icons.local_shipping_rounded,
      color: _red,
      child: Column(
        children: List.generate(all.take(10).length, (i) {
          final e = all[i];
          return _rankBarRow(
            rank: i + 1,
            title: "${e.bienSoXe} • ${e.loaiPhuongTien}",
            sub:
                "Tỉnh: ${e.maTinh} • Tài xế chính: ${e.taiXeChinh} • Đã chạy: ${e.soChuyenDaChay} chuyến",
            rightText: _tienGon(e.tongDoanhThuXe),
            ratio: maxRev == 0 ? 0 : e.tongDoanhThuXe / maxRev,
            color: _red,
          );
        }),
      ),
    );

    final tableArea = _subBox(
      label:
          "BẢNG HOẠT ĐỘNG PHƯƠNG TIỆN (Hiển thị ${filtered.take(30).length}/${filtered.length} xe)",
      icon: Icons.directions_car_filled_rounded,
      color: _red,
      child: SizedBox(
        height: 460,
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(_bgHeader),
              columnSpacing: 16,
              columns: const [
                DataColumn(label: Text("Top", style: _colStyleRed)),
                DataColumn(label: Text("Biển số xe", style: _colStyleRed)),
                DataColumn(label: Text("Mã tỉnh", style: _colStyleRed)),
                DataColumn(label: Text("Loại phương tiện", style: _colStyleRed)),
                DataColumn(label: Text("Tài xế chính", style: _colStyleRed)),
                DataColumn(
                    numeric: true, label: Text("Số chuyến", style: _colStyleRed)),
                DataColumn(
                    numeric: true,
                    label: Text("Tổng doanh thu", style: _colStyleRed)),
              ],
              rows: List.generate(filtered.take(30).length, (i) {
                final e = filtered[i];
                return DataRow(cells: [
                  DataCell(Text("${i + 1}",
                      style: const TextStyle(color: Colors.white54))),
                  DataCell(Text(e.bienSoXe,
                      style: const TextStyle(
                          color: _cyan, fontWeight: FontWeight.bold))),
                  DataCell(Text(e.maTinh,
                      style: const TextStyle(color: Colors.white70))),
                  DataCell(Text(e.loaiPhuongTien,
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text(e.taiXeChinh,
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text("${e.soChuyenDaChay}",
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text(_tien(e.tongDoanhThuXe),
                      style: const TextStyle(
                          color: _green, fontWeight: FontWeight.bold))),
                ]);
              }),
            ),
          ),
        ),
      ),
    );

    return _biSection(
      badge: "COLLECTION: phuongtien",
      title: "Thống kê Khai thác từng Phương tiện (${all.length} xe)",
      subtitle:
          "Biểu đồ Top 10 phương tiện hiệu quả nhất & bảng tra cứu theo biển số / mã tỉnh",
      icon: Icons.local_shipping_rounded,
      accent: _red,
      isDesktop: isDesktop,
      chartFlex: 5,
      tableFlex: 6,
      trailing: _miniSearchBox(
        hint: "Tìm biển số, tỉnh, tài xế...",
        onChanged: (v) => setState(() => _searchXe = v),
      ),
      chartArea: chartArea,
      tableArea: tableArea,
    );
  }

  // =========================================================================
  // WIDGET PHỤ TRỢ CHO BIỂU ĐỒ & Ô TÌM KIẾM
  // =========================================================================
  Widget _rankBarRow({
    required int rank,
    required String title,
    required String sub,
    required String rightText,
    required double ratio,
    required Color color,
  }) {
    final bool isTop3 = rank <= 3;
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isTop3
                      ? color.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: isTop3 ? color : Colors.white.withValues(alpha: 0.15)),
                ),
                child: Text(
                  "$rank",
                  style: TextStyle(
                    color: isTop3 ? color : Colors.white70,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      sub,
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                rightText,
                style: TextStyle(
                  color: color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: _bgHeader,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniSearchBox({
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 230,
      height: 38,
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 12.5),
          prefixIcon:
              const Icon(Icons.search, size: 17, color: Colors.white54),
          filled: true,
          fillColor: _bgPage,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// CUSTOM PAINTER: BIỂU ĐỒ TRÒN DONUT (KHÔNG CẦN CÀI PACKAGE NGOÀI)
// =========================================================================
class _DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    const strokeWidth = 22.0;

    double startAngle = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.03,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => true;
}

const TextStyle _colStyleCyan =
    TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold, fontSize: 12.5);
const TextStyle _colStyleGreen =
    TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 12.5);
const TextStyle _colStylePurple =
    TextStyle(color: Color(0xFFBB86FC), fontWeight: FontWeight.bold, fontSize: 12.5);
const TextStyle _colStyleAmber =
    TextStyle(color: Color(0xFFFFAB40), fontWeight: FontWeight.bold, fontSize: 12.5);
const TextStyle _colStyleRed =
    TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold, fontSize: 12.5);