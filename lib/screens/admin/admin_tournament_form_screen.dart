import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';

/// Module D (Trang) – Tạo giải đấu
class AdminTournamentFormScreen extends StatefulWidget {
  const AdminTournamentFormScreen({super.key});

  @override
  State<AdminTournamentFormScreen> createState() => _AdminTournamentFormScreenState();
}

class _AdminTournamentFormScreenState extends State<AdminTournamentFormScreen> {
  Sport _sport = Sport.badminton;
  String? _venueId;
  DateTime? _date;
  DateTime? _deadline;
  final _name = TextEditingController();
  final _format = TextEditingController();
  final _slots = TextEditingController();
  final _fee = TextEditingController();
  final _prize = TextEditingController();
  final Map<String, String> _err = {};

  @override
  void dispose() {
    for (final c in [_name, _format, _slots, _fee, _prize]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(bool isDeadline) async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isDeadline ? _deadline : _date) ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    setState(() {
      if (isDeadline) {
        _deadline = picked;
      } else {
        _date = picked;
      }
    });
  }

  void _save() {
    _err.clear();
    if (_name.text.trim().isEmpty) _err['name'] = 'Nhập tên giải';
    if (_date == null) _err['date'] = 'Chọn ngày thi đấu';
    if (_deadline == null) _err['deadline'] = 'Chọn hạn đăng ký';
    if (_date != null && _deadline != null && _deadline!.isAfter(_date!)) _err['deadline'] = 'Hạn đăng ký phải trước ngày thi đấu';
    if (_venueId == null) _err['venue'] = 'Chọn địa điểm';
    if (_format.text.trim().isEmpty) _err['format'] = 'Nhập thể thức';
    final slots = int.tryParse(_slots.text.trim());
    if (slots == null || slots < 2) _err['slots'] = 'Tối thiểu 2 suất';
    final fee = int.tryParse(_fee.text.replaceAll('.', '').trim());
    if (fee == null) _err['fee'] = 'Nhập lệ phí';
    if (_prize.text.trim().isEmpty) _err['prize'] = 'Nhập giải thưởng';
    setState(() {});
    if (_err.isNotEmpty) return;

    // TODO(Trang): TournamentService.create(...)
    MockData.tournaments.add(MockTournament(
      id: 't${DateTime.now().millisecondsSinceEpoch}',
      sport: _sport,
      name: _name.text.trim(),
      date: _date!,
      venueId: _venueId!,
      prize: _prize.text.trim(),
      fee: fee!,
      slots: slots!,
      left: slots,
      deadline: _deadline!,
      format: _format.text.trim(),
    ));
    MockData.notifyAdmin();
    showAppToast(context, 'Đã tạo giải');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final venues = MockData.venues.where((v) => v.sport == _sport).toList();
    if (_venueId != null && !venues.any((v) => v.id == _venueId)) _venueId = null;
    const gap = SizedBox(height: 14);

    return Scaffold(
      appBar: const SubPageAppBar(title: 'Tạo giải đấu'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Môn thể thao', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in Sport.values) AppChip(label: s.label, selected: _sport == s, onTap: () => setState(() => _sport = s))],
          ),
          gap,
          AppTextField(label: 'Tên giải', hint: 'Ví dụ: Giải cầu lông mùa đông', controller: _name, errorText: _err['name']),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  key: ValueKey('date-$_date'),
                  label: 'Ngày thi đấu',
                  hint: 'Chọn ngày',
                  initialValue: _date == null ? '' : formatDate(_date!),
                  readOnly: true,
                  onTap: () => _pickDate(false),
                  prefixIcon: Icons.calendar_month_outlined,
                  errorText: _err['date'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  key: ValueKey('deadline-$_deadline'),
                  label: 'Hạn đăng ký',
                  hint: 'Chọn ngày',
                  initialValue: _deadline == null ? '' : formatDate(_deadline!),
                  readOnly: true,
                  onTap: () => _pickDate(true),
                  prefixIcon: Icons.flag_outlined,
                  errorText: _err['deadline'],
                ),
              ),
            ],
          ),
          gap,
          const Text('Địa điểm', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: _err['venue'] != null ? AppColors.red : AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _venueId,
                hint: Text(venues.isEmpty ? 'Chưa có sân môn này' : 'Chọn sân', style: const TextStyle(fontSize: 13)),
                items: [for (final v in venues) DropdownMenuItem(value: v.id, child: Text(v.name, style: const TextStyle(fontSize: 13)))],
                onChanged: (id) => setState(() => _venueId = id),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 2),
            child: Text(_err['venue'] ?? 'Chọn trong các sân bạn đang quản lý.',
                style: TextStyle(fontSize: 11.5, color: _err['venue'] != null ? AppColors.red : AppColors.muted)),
          ),
          gap,
          AppTextField(label: 'Thể thức', hint: 'Ví dụ: Đôi nam nữ, loại trực tiếp', controller: _format, errorText: _err['format']),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppTextField(label: 'Tổng số suất', hint: '32', controller: _slots, keyboardType: TextInputType.number, errorText: _err['slots'])),
              const SizedBox(width: 10),
              Expanded(child: AppTextField(label: 'Lệ phí (đ/đội)', hint: '200000', controller: _fee, keyboardType: TextInputType.number, errorText: _err['fee'])),
            ],
          ),
          gap,
          AppTextField(label: 'Tổng giải thưởng', hint: 'Ví dụ: 20 triệu', controller: _prize, errorText: _err['prize']),
        ],
      ),
      bottomNavigationBar: BottomBar(child: ElevatedButton(onPressed: _save, child: const Text('Tạo giải'))),
    );
  }
}