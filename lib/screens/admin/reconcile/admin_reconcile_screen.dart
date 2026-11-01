import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/payment_service.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/headers.dart';
import '../orders/admin_order_detail_screen.dart';
import '../widgets/booking_actions.dart';
import 'sepay_unmatched_screen.dart';

/// Module D (Công) – Đối soát chuyển khoản.
/// Admin tải file sao kê .xlsx (Thời gian · Số tiền · Nội dung · Mã giao dịch),
/// server tìm mã đơn SN… trong nội dung, so số tiền: khớp thì tự duyệt đơn,
/// lệch thì đánh dấu "Lệch số tiền" để admin xem và duyệt tay.
class AdminReconcileScreen extends StatefulWidget {
  const AdminReconcileScreen({super.key});

  @override
  State<AdminReconcileScreen> createState() => _AdminReconcileScreenState();
}

class _AdminReconcileScreenState extends State<AdminReconcileScreen> {
  String? _fileName;
  Uint8List? _bytes;
  bool _picking = false;
  bool _importing = false;
  String? _error;
  ImportResult? _result;

  Future<void> _pick() async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['xlsx']);
      if (f == null || !mounted) return;
      if (!f.name.toLowerCase().endsWith('.xlsx')) {
        setState(() => _error = 'Chỉ nhận file Excel .xlsx.');
        return;
      }
      final bytes = await f.xFile.readAsBytes();
      setState(() {
        _fileName = f.name;
        _bytes = bytes;
      });
    } catch (_) {
      setState(() => _error = 'Không mở được file. Thử chọn lại.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _import() async {
    setState(() {
      _importing = true;
      _error = null;
    });
    try {
      final r = await PaymentService().importStatement(bytes: _bytes!, filename: _fileName!);
      adminBookingsRevision.value++; // đơn vừa đổi trạng thái tiền / tự duyệt
      if (mounted) setState(() => _result = r);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  void _reset() => setState(() {
        _result = null;
        _fileName = null;
        _bytes = null;
        _error = null;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Đối soát chuyển khoản'),
      body: _result == null ? _pickView() : _resultView(_result!),
    );
  }

  // ------------------------------------------------------------ Chọn file

  Widget _pickView() {
    final busy = _picking || _importing;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const NoteBox(
          text: 'Tiền chuyển khoản được SePay tự xác nhận. Chỉ tải sao kê khi nghi bị sót giao dịch. '
              'Đơn đã nhận tiền trước đó sẽ không bị tính hai lần.',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: busy ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SepayUnmatchedScreen())),
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: const Text('Giao dịch SePay không khớp'),
        ),
        const SizedBox(height: 16),
        const Text('Đối soát bù bằng sao kê', style: AppStyles.section),
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File sao kê cần có 4 cột', style: AppStyles.section),
              const SizedBox(height: 6),
              for (final c in const [
                'Thời gian (phải đúng ngày khách đặt đơn)',
                'Số tiền',
                'Nội dung (có mã đơn SN…, khách quét QR là tự điền)',
                'Mã giao dịch',
              ])
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text('•  $c', style: AppStyles.muted),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: busy ? null : _pick,
          icon: _picking
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.upload_file, size: 18),
          label: Text(_fileName ?? 'Chọn file sao kê (.xlsx)', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _bytes == null || busy ? null : _import,
          child: _importing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Import và đối soát'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          NoteBox(kind: NoteKind.bad, text: _error!),
        ],
      ],
    );
  }

  // ------------------------------------------------------------ Kết quả

  static const _skipKeys = ['no_code', 'not_transfer', 'cancelled', 'duplicate', 'wrong_date', 'no_date'];

  Widget _resultView(ImportResult r) {
    final s = r.summary;
    final skipped = _skipKeys.fold<int>(0, (a, k) => a + (s[k] ?? 0));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('$_fileName, ${r.rows.length} giao dịch', style: AppStyles.muted),
        const SizedBox(height: 10),
        Row(
          children: [
            _tile('Khớp', r.matched, BadgeKind.ok),
            const SizedBox(width: 8),
            _tile('Lệch tiền', r.mismatch, BadgeKind.wait),
            const SizedBox(width: 8),
            _tile('Không có đơn', s['not_found'] ?? 0, BadgeKind.no),
            const SizedBox(width: 8),
            _tile('Bỏ qua', skipped, BadgeKind.muted),
          ],
        ),
        if ((s['wrong_date'] ?? 0) + (s['no_date'] ?? 0) > 0) ...[
          const SizedBox(height: 10),
          NoteBox(
            kind: NoteKind.warn,
            text: '${(s['wrong_date'] ?? 0) + (s['no_date'] ?? 0)} giao dịch không đúng ngày khách đặt đơn '
                'hoặc không đọc được ngày, chưa ghi vào đơn. Kiểm tra lại rồi xử lý tay.',
          ),
        ],
        if (r.matched > 0) ...[
          const SizedBox(height: 10),
          NoteBox(text: '${r.matched} đơn khớp đúng tiền đã được ghi nhận đã nhận tiền và tự duyệt.'),
        ],
        const SizedBox(height: 12),
        if (r.rows.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Text('File không có giao dịch nào.', textAlign: TextAlign.center, style: AppStyles.muted),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11), // nền dòng lệch tiền không tràn góc bo
              child: Column(
                children: [
                  for (int i = 0; i < r.rows.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _row(r.rows[i]),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: _reset, child: const Text('Import file khác')),
      ],
    );
  }

  Widget _tile(String label, int n, BadgeKind kind) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(color: badgeBg(kind), borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text('$n', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: badgeFg(kind))),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: badgeFg(kind))),
          ],
        ),
      ),
    );
  }

  static (String, BadgeKind) _label(String result) => switch (result) {
        'matched' => ('Khớp, đã duyệt', BadgeKind.ok),
        'mismatch' => ('Lệch tiền', BadgeKind.wait),
        'not_found' => ('Không có đơn', BadgeKind.no),
        'cancelled' => ('Đơn đã hủy', BadgeKind.no),
        'duplicate' => ('Đã nhận trước', BadgeKind.muted),
        'not_transfer' => ('Đơn trả trực tiếp', BadgeKind.muted),
        'wrong_date' => ('Sai ngày', BadgeKind.no),
        'no_date' => ('Không rõ ngày', BadgeKind.no),
        _ => ('Bỏ qua', BadgeKind.muted),
      };

  Widget _row(ImportRow row) {
    final (text, kind) = _label(row.result);
    // Chỉ dòng tìm được đơn mới bấm xem được (sai mã / không có mã thì không)
    final id = row.bookingId;
    final sub = row.customer ?? row.content;
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.code ?? 'Không có mã đơn', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppStyles.muted),
                if (row.time.isNotEmpty) Text(row.time, style: AppStyles.muted),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Đã chuyển ${row.amount == null ? '–' : formatMoney(row.amount!)}',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              Text('Giá ${row.expected == null ? '–' : formatMoney(row.expected!)}', style: AppStyles.muted),
              const SizedBox(height: 3),
              Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: badgeFg(kind))),
            ],
          ),
          if (id != null) const Padding(padding: EdgeInsets.only(left: 4, top: 8), child: Icon(Icons.chevron_right, size: 18, color: AppColors.muted)),
        ],
      ),
    );
    final bg = row.result == 'mismatch' ? AppColors.amberBg : Colors.transparent;
    if (id == null) return ColoredBox(color: bg, child: body);
    return Material(
      color: bg,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrderDetailScreen.byId(id))),
        child: body,
      ),
    );
  }
}
