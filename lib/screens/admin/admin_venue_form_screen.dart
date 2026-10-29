import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../models/venue.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/cards.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../user/venue/venue_adapter.dart';
import 'admin_venue_store.dart';

/// Module A (Trinh) – Thêm sân mới / Sửa sân, lưu thật qua API.
/// venue == null  -> Thêm sân;  venue != null -> Sửa sân.
class AdminVenueFormScreen extends StatefulWidget {
  const AdminVenueFormScreen({super.key, this.venue});
  final MockVenue? venue;

  @override
  State<AdminVenueFormScreen> createState() => _AdminVenueFormScreenState();
}

class _AdminVenueFormScreenState extends State<AdminVenueFormScreen> {
  late Sport _sport = widget.venue?.sport ?? Sport.badminton;
  late final _name = TextEditingController(text: widget.venue?.name ?? '');
  late final _street = TextEditingController(text: widget.venue?.street ?? '');
  late final _ward = TextEditingController(text: widget.venue?.ward ?? '');
  late final _phone = TextEditingController(text: widget.venue?.phone ?? '');
  late final _courts = TextEditingController(text: '${widget.venue?.courts ?? ''}');
  late final _pWeekday = TextEditingController(text: '${widget.venue?.priceWeekday ?? ''}');
  late final _pWeekend = TextEditingController(text: '${widget.venue?.priceWeekend ?? ''}');
  late final _pHoliday = TextEditingController(text: '${widget.venue?.priceHoliday ?? ''}');
  late final _pFixed = TextEditingController(text: '${widget.venue?.priceFixed ?? ''}');
  final Map<String, String> _err = {};
  bool _saving = false;
  String? _formError;

  bool get _edit => widget.venue != null;

  @override
  void dispose() {
    for (final c in [_name, _street, _ward, _phone, _courts, _pWeekday, _pWeekend, _pHoliday, _pFixed]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _int(TextEditingController c) => int.tryParse(c.text.replaceAll('.', '').replaceAll(',', '').trim());

  /// Môn của UI -> mã môn của API
  String _code(Sport s) => switch (s) {
        Sport.badminton => 'cl',
        Sport.pickleball => 'pb',
        Sport.football => 'bd',
        Sport.tennis => 'tn',
      };

  Future<void> _save() async {
    _err.clear();
    _formError = null;
    if (_name.text.trim().isEmpty) _err['name'] = 'Nhập tên sân';
    if (_street.text.trim().isEmpty) _err['street'] = 'Nhập số nhà, đường';
    if (_ward.text.trim().isEmpty) _err['ward'] = 'Nhập phường / xã';
    if (!RegExp(r'^0\d{9}$').hasMatch(_phone.text.replaceAll(RegExp(r'\s'), ''))) {
      _err['phone'] = 'Số điện thoại gồm 10 số, bắt đầu bằng 0';
    }
    final courts = _int(_courts);
    if (courts == null || courts < 1 || courts > 5) _err['courts'] = 'Từ 1 đến 5 sân con';
    for (final e in {'pWeekday': _pWeekday, 'pWeekend': _pWeekend, 'pHoliday': _pHoliday, 'pFixed': _pFixed}.entries) {
      final n = _int(e.value);
      if (n == null || n <= 0) _err[e.key] = 'Nhập giá lớn hơn 0';
    }
    setState(() {});
    if (_err.isNotEmpty) return;

    // Sửa sân: API ghi đè cả sân nên phải gửi kèm ảnh và tọa độ cũ, nếu không sẽ mất.
    final old = widget.venue;
    final loc = old == null ? null : venueLocationById[old.id];
    final venue = Venue(
      id: old?.id ?? '',
      name: _name.text.trim(),
      sport: _code(_sport),
      street: _street.text.trim(),
      ward: _ward.text.trim(),
      phone: _phone.text.trim(),
      courts: courts!,
      prices: VenuePrices(
        weekday: _int(_pWeekday)!,
        weekend: _int(_pWeekend)!,
        holiday: _int(_pHoliday)!,
        fixed: _int(_pFixed)!,
      ),
      accepting: old?.accepting ?? true,
      images: old == null ? const [] : (venueImagesById[old.id] ?? const []),
      lat: loc?.lat,
      lng: loc?.lng,
    );

    setState(() => _saving = true);
    try {
      await AdminVenueStore.instance.save(venue, isNew: !_edit);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _formError = AdminVenueStore.messageOf(e);
      });
      return;
    }
    if (!mounted) return;
    showAppToast(context, _edit ? 'Đã lưu thay đổi' : 'Đã thêm sân');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: SubPageAppBar(title: _edit ? 'Sửa sân' : 'Thêm sân mới'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Hình ảnh sân', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                // Tải ảnh lên cần thêm image_picker + nơi lưu ảnh, chưa làm trong đợt này
                onTap: () => showAppToast(context, 'Chưa hỗ trợ tải ảnh lên. Sân chưa có ảnh sẽ hiện ảnh minh họa theo môn.'),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(color: AppColors.lightGreen, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, color: AppColors.darkGreen),
                      SizedBox(height: 4),
                      Text('Thêm ảnh', style: TextStyle(fontSize: 11, color: AppColors.darkGreen, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Khi chưa có ảnh, app hiển thị ảnh minh họa theo môn.', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
          gap,
          const Text('Môn thể thao', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Sport.values) AppChip(label: s.label, selected: _sport == s, onTap: () => setState(() => _sport = s)),
            ],
          ),
          gap,
          AppTextField(label: 'Tên sân', hint: 'Ví dụ: CLB Cầu Lông Trường Chinh 909', controller: _name, errorText: _err['name']),
          gap,
          AppTextField(label: 'Số nhà, đường', hint: 'Ví dụ: 909/6 Trường Chinh', controller: _street, errorText: _err['street']),
          gap,
          AppTextField(
            label: 'Phường / xã',
            hint: 'Ví dụ: Phường Tây Thạnh',
            controller: _ward,
            helper: 'Dùng tên phường, xã mới sau sáp nhập; không cần quận.',
            errorText: _err['ward'],
          ),
          gap,
          AppTextField(label: 'Số điện thoại', hint: '0901 234 567', controller: _phone, keyboardType: TextInputType.phone, errorText: _err['phone']),
          gap,
          const AppTextField(label: 'Giờ hoạt động', initialValue: '05:00 – 22:00', readOnly: true, helper: 'Cố định cho mọi sân, khách đặt theo khung giờ này.'),
          gap,
          AppTextField(label: 'Số sân con', hint: '4', controller: _courts, keyboardType: TextInputType.number, helper: 'Tối đa 5 sân con mỗi sân.', errorText: _err['courts']),
          gap,
          const SectionLabel('Bảng giá (đ/giờ)'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppTextField(label: 'Ngày thường', hint: '80000', controller: _pWeekday, keyboardType: TextInputType.number, helper: 'T2 – T6', errorText: _err['pWeekday'])),
              const SizedBox(width: 10),
              Expanded(child: AppTextField(label: 'Cuối tuần', hint: '130000', controller: _pWeekend, keyboardType: TextInputType.number, helper: 'T7, CN', errorText: _err['pWeekend'])),
            ],
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppTextField(label: 'Ngày lễ', hint: '150000', controller: _pHoliday, keyboardType: TextInputType.number, helper: '1/1, 30/4, 1/5, 2/9', errorText: _err['pHoliday'])),
              const SizedBox(width: 10),
              Expanded(child: AppTextField(label: 'Đặt cố định', hint: '70000', controller: _pFixed, keyboardType: TextInputType.number, helper: 'Gói 12 buổi/tháng', errorText: _err['pFixed'])),
            ],
          ),
          if (_formError != null) ...[
            gap,
            NoteBox(kind: NoteKind.bad, text: _formError!),
          ],
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(_edit ? 'Lưu thay đổi' : 'Thêm sân'),
        ),
      ),
    );
  }
}