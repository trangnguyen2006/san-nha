import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart' show Sport, SportInfo;
import '../../models/tournament.dart';
import '../../models/venue.dart';
import '../../services/api_client.dart';
import '../../services/tournament_service.dart';
import '../../services/venue_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/cards.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../user/tournament/tournament_adapter.dart';
import '../user/venue/venue_adapter.dart';

/// Module D (Trang) – Tạo / sửa giải đấu, lưu thật qua API.
/// tournament == null -> Tạo giải;  tournament != null -> Sửa giải.
class AdminTournamentFormScreen extends StatefulWidget {
  const AdminTournamentFormScreen({super.key, this.tournament});
  final Tournament? tournament;

  @override
  State<AdminTournamentFormScreen> createState() =>
      _AdminTournamentFormScreenState();
}

class _AdminTournamentFormScreenState extends State<AdminTournamentFormScreen> {
  late final Tournament? _old = widget.tournament;
  late Sport _sport = _old == null ? Sport.badminton : sportOf(_old);
  late String? _venueId = _old?.venueId;
  late DateTime? _date = _old == null ? null : dayOf(_old.date);
  late DateTime? _deadline = _old == null ? null : dayOf(_old.deadline);
  late final _name = TextEditingController(text: _old?.name);
  late final _format = TextEditingController(text: _old?.format);
  late final _slots = TextEditingController(text: _old?.slots.toString());
  late final _fee = TextEditingController(text: _old?.fee.toString());
  late final _prize = TextEditingController(text: _old?.prize);
  final Map<String, String> _err = {};

  bool get _edit => _old != null;
  int get _registered => _old?.registered ?? 0;

  /// Đã có người đăng ký: khóa môn, lệ phí, ngày thi đấu và sân.
  bool get _locked => _registered > 0;

  /// Sân thật từ API. null = đang tải.
  List<Venue>? _venues;
  String? _venueLoadError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadVenues());
  }

  @override
  void dispose() {
    for (final c in [_name, _format, _slots, _fee, _prize]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadVenues() async {
    setState(() => _venueLoadError = null);
    try {
      final list = await VenueService().getAll();
      if (!mounted) return;
      setState(() => _venues = list);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _venueLoadError = e is ApiException
            ? e.message
            : 'Không tải được danh sách sân.',
      );
    }
  }

  /// enum Sport của UI -> mã môn của API.
  String _code(Sport s) => switch (s) {
    Sport.badminton => 'cl',
    Sport.pickleball => 'pb',
    Sport.football => 'bd',
    Sport.tennis => 'tn',
  };

  Future<void> _pickDate(bool isDeadline) async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isDeadline ? _deadline : _date) ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isDeadline) {
        _deadline = picked;
      } else {
        _date = picked;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    _err.clear();
    if (_name.text.trim().isEmpty) _err['name'] = 'Nhập tên giải';
    if (_date == null) _err['date'] = 'Chọn ngày thi đấu';
    if (_deadline == null) _err['deadline'] = 'Chọn hạn đăng ký';
    if (_date != null && _deadline != null && !_deadline!.isBefore(_date!)) {
      _err['deadline'] = 'Hạn đăng ký phải trước ngày thi đấu';
    }
    if (_venueId == null) _err['venue'] = 'Chọn địa điểm';
    if (_format.text.trim().isEmpty) _err['format'] = 'Nhập thể thức';
    final slots = int.tryParse(_slots.text.trim());
    if (slots == null || slots < 2) {
      _err['slots'] = 'Tối thiểu 2 suất';
    } else if (slots < _registered) {
      _err['slots'] = 'Đã có $_registered đội đăng ký';
    }
    final fee = int.tryParse(_fee.text.replaceAll(RegExp(r'[.,\s]'), ''));
    if (fee == null || fee < 0) _err['fee'] = 'Nhập lệ phí (số, không âm)';
    if (_prize.text.trim().isEmpty) _err['prize'] = 'Nhập giải thưởng';
    setState(() {});
    if (_err.isNotEmpty) return;

    setState(() => _saving = true);
    try {
      await TournamentService().save(
        id: _old?.id,
        name: _name.text.trim(),
        sport: _code(_sport),
        venueId: _venueId!,
        date: _date!,
        deadline: _deadline!,
        prize: _prize.text.trim(),
        fee: fee!,
        slots: slots!,
        format: _format.text.trim(),
      );
      if (!mounted) return;
      showAppToast(context, _edit ? 'Đã lưu thay đổi' : 'Đã tạo giải');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showAppToast(
        context,
        e is ApiException
            ? e.message
            : 'Không lưu được giải. Thử lại sau.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final venues = (_venues ?? const <Venue>[])
        .where((v) => sportFromCode(v.sport) == _sport)
        .toList();
    const gap = SizedBox(height: 14);
    // Sân đang chọn có thể không còn trong danh sách lọc (đang tải, sân đã đổi môn)
    final selectedVenue = venues.any((v) => v.id == _venueId) ? _venueId : null;
    final lockedVenueName = (_venues ?? const <Venue>[])
        .where((v) => v.id == _venueId)
        .firstOrNull
        ?.name;

    final String venueHint;
    if (_venueLoadError != null) {
      venueHint = 'Lỗi tải sân';
    } else if (_venues == null) {
      venueHint = 'Đang tải danh sách sân...';
    } else {
      venueHint = venues.isEmpty ? 'Chưa có sân môn này' : 'Chọn sân';
    }

    return Scaffold(
      appBar: SubPageAppBar(title: _edit ? 'Sửa giải đấu' : 'Tạo giải đấu'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_locked) ...[
            NoteBox(
              text:
                  'Giải đã có $_registered đội đăng ký nên không đổi được môn, ngày thi đấu, địa điểm và lệ phí.',
            ),
            gap,
          ],
          const Text(
            'Môn thể thao',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Sport.values)
                AppChip(
                  label: s.label,
                  selected: _sport == s,
                  dimmed: _locked && _sport != s,
                  onTap: () {
                    if (_locked) return;
                    setState(() {
                      // Đổi môn thì bỏ sân đã chọn (sân phải đúng môn của giải)
                      if (s != _sport) _venueId = null;
                      _sport = s;
                    });
                  },
                ),
            ],
          ),
          gap,
          AppTextField(
            label: 'Tên giải',
            hint: 'Ví dụ: Giải cầu lông mùa đông',
            controller: _name,
            errorText: _err['name'],
          ),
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
                  onTap: _locked ? null : () => _pickDate(false),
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
          const Text(
            'Địa điểm',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: _err['venue'] != null ? AppColors.red : AppColors.border,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: selectedVenue,
                hint: Text(venueHint, style: const TextStyle(fontSize: 13)),
                disabledHint: Text(
                  lockedVenueName ?? venueHint,
                  style: const TextStyle(fontSize: 13),
                ),
                items: [
                  for (final v in venues)
                    DropdownMenuItem(
                      value: v.id,
                      child: Text(v.name, style: const TextStyle(fontSize: 13)),
                    ),
                ],
                onChanged: _locked
                    ? null
                    : (id) => setState(() => _venueId = id),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 2),
            child: _venueLoadError != null
                ? Row(
                    children: [
                      Expanded(
                        child: Text(
                          _venueLoadError!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.red,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _loadVenues,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  )
                : Text(
                    _err['venue'] ?? 'Chọn trong các sân bạn đang quản lý.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _err['venue'] != null
                          ? AppColors.red
                          : AppColors.muted,
                    ),
                  ),
          ),
          gap,
          AppTextField(
            label: 'Thể thức',
            hint: 'Ví dụ: Đôi nam nữ, loại trực tiếp',
            controller: _format,
            errorText: _err['format'],
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Tổng số suất',
                  hint: '32',
                  controller: _slots,
                  keyboardType: TextInputType.number,
                  errorText: _err['slots'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  label: 'Lệ phí (đ/đội)',
                  hint: '200000',
                  controller: _fee,
                  readOnly: _locked,
                  keyboardType: TextInputType.number,
                  errorText: _err['fee'],
                ),
              ),
            ],
          ),
          gap,
          AppTextField(
            label: 'Tổng giải thưởng',
            hint: 'Ví dụ: 20 triệu',
            controller: _prize,
            errorText: _err['prize'],
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_edit ? 'Lưu thay đổi' : 'Tạo giải'),
        ),
      ),
    );
  }
}
