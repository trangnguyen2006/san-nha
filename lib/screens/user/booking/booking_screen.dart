import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/dates.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../services/booking_service.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../payment/order_draft.dart';
import '../payment/payment_screen.dart';

/// Module C (Bảo) – Chọn lịch: Vãng lai / Cố định, chọn ngày, sân, khung giờ.
/// Ô đã kín lấy từ BookingService.getTaken(), tổng tiền từ BookingService.quote().
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.venue});
  final MockVenue venue;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _service = BookingService();

  bool _fixed = false;
  late DateTime _month = DateTime(today().year, today().month);
  DateTime _date = today(); // vãng lai
  DateTime _start = today(); // cố định
  final Set<int> _wds = {0, 2, 4}; // T2, T4, T6 (0 = T2 ... 6 = CN)
  int _court = 1;
  final List<int> _slots = []; // phút bắt đầu, 780 = 13:00

  /// Ô đã kín theo ngày: dayKey -> {takenKey(court, hour)}.
  final Map<String, Set<String>> _taken = {};
  bool _loadingTaken = false;
  String? _takenError;

  BookingQuote? _quote;
  bool _quoting = false;
  String? _quoteError;
  int _quoteSeq = 0; // bỏ kết quả của lần tính cũ
  Timer? _debounce;

  MockVenue get v => widget.venue;
  DateTime get _refDate => _fixed ? _start : _date;
  List<DateTime> get _sessions => sessionsOf(_start, _wds.toList()..sort());
  List<DateTime> get _days => _fixed ? _sessions : [_date];
  List<int> get _hours => [for (final m in _slots) m ~/ 60]..sort();
  List<int> get _apiWeekdays => _fixed ? [for (final w in _wds.toList()..sort()) w + 1] : const [];
  bool get _enoughSessions => !_fixed || _sessions.length >= 12;

  @override
  void initState() {
    super.initState();
    _loadTaken();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Khung đã kín (ở bất kỳ buổi nào) hoặc đã qua giờ của hôm nay.
  bool _isBooked(int m) {
    final h = m ~/ 60;
    final key = BookingService.takenKey(_court, h);
    if (_days.any((d) => _taken[dayKey(d)]?.contains(key) ?? false)) return true;
    return !_fixed && sameDay(_date, today()) && h <= DateTime.now().hour;
  }

  Future<void> _loadTaken({bool force = false}) async {
    final days = _days.where((d) => force || !_taken.containsKey(dayKey(d))).toList();
    if (days.isEmpty) return;
    setState(() {
      _loadingTaken = true;
      _takenError = null;
    });
    try {
      final sets = await Future.wait(days.map((d) => _service.getTaken(v.id, d)));
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < days.length; i++) {
          _taken[dayKey(days[i])] = sets[i];
        }
        _slots.removeWhere(_isBooked);
      });
      _requote();
    } catch (e) {
      if (mounted) setState(() => _takenError = '$e');
    } finally {
      if (mounted) setState(() => _loadingTaken = false);
    }
  }

  /// Tính lại tiền trên server (chờ 350ms để không gọi liên tục khi bấm nhanh).
  void _requote() {
    _debounce?.cancel();
    final seq = ++_quoteSeq;
    if (_slots.isEmpty || !_enoughSessions) {
      setState(() {
        _quote = null;
        _quoting = false;
        _quoteError = null;
      });
      return;
    }
    setState(() {
      _quoting = true;
      _quoteError = null;
    });
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final q = await _service.quote(
          venueId: v.id,
          mode: _fixed ? 'cd' : 'vl',
          start: _refDate,
          weekdays: _apiWeekdays,
          court: _court,
          hours: _hours,
        );
        if (!mounted || seq != _quoteSeq) return;
        setState(() {
          _quote = q;
          _quoting = false;
        });
      } catch (e) {
        if (!mounted || seq != _quoteSeq) return;
        setState(() {
          _quote = null;
          _quoting = false;
          _quoteError = '$e';
        });
      }
    });
  }

  /// Đổi lựa chọn, bỏ các khung không còn chọn được, rồi tải lại lịch và tiền.
  void _update(VoidCallback change) {
    setState(() {
      change();
      _slots.removeWhere(_isBooked);
    });
    _loadTaken();
    _requote();
  }

  Future<void> _confirm() async {
    final q = _quote!;
    final draft = OrderDraft.court(
      venue: v,
      fixed: _fixed,
      start: _refDate,
      weekdays: _apiWeekdays,
      court: _court,
      hours: _hours,
      total: q.total,
      sessions: q.sessions,
      end: DateTime.tryParse(q.end),
    );
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen.draft(draft: draft)));
    // Quay lại (vd. bị trùng lịch): tải lại các ô đã kín.
    if (mounted) _loadTaken(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final n = _sessions.length;
    final hours = _slots.length;
    final disabled = _slots.isEmpty || !_enoughSessions || _quoting || _quote == null;
    final what = _fixed ? '$n buổi × $hours giờ' : '$hours giờ · ngày ${formatDayMonth(_date)}';
    final label = _quoting ? '$what · đang tính...' : what;

    return Scaffold(
      appBar: SubPageAppBar(title: 'Chọn lịch · ${v.name}'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _radio('Vãng lai', !_fixed, () => _update(() => _fixed = false)),
              const SizedBox(width: 20),
              _radio('Cố định', _fixed, () => _update(() => _fixed = true)),
            ],
          ),
          const SizedBox(height: 10),
          if (!_fixed)
            const NoteBox(text: 'Chọn 1 ngày còn lịch, sau đó chọn sân và khung giờ.')
          else ...[
            const NoteBox(text: 'Chọn ngày bắt đầu trên lịch và các thứ trong tuần (T2, T3, …). Ngày kết thúc tự tính đủ 1 tháng.'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _readOnlyBox('Ngày bắt đầu', formatDate(_start))),
                const SizedBox(width: 10),
                Expanded(child: _readOnlyBox('Ngày kết thúc', formatDate(fixedEndOf(_start)))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _toggleBox(kWeekdayShort[i], _wds.contains(i), () => _update(() {
                            if (!_wds.remove(i)) _wds.add(i);
                          })),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          _calendar(),
          if (_fixed) ...[
            const SizedBox(height: 10),
            NoteBox(
              kind: n < 12 ? NoteKind.warn : NoteKind.info,
              text: n < 12 ? '$n buổi trong tháng. Gói cố định cần tối thiểu 12 buổi, hãy chọn thêm thứ.' : '$n buổi trong tháng, đủ điều kiện gói cố định.',
            ),
          ],
          const SizedBox(height: 16),
          const SectionLabel('Chọn sân'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int c = 1; c <= v.courts; c++)
                AppChip(label: 'Sân $c', selected: _court == c, onTap: () => _update(() => _court = c)),
            ],
          ),
          const SizedBox(height: 16),
          const SectionLabel('Khung giờ'),
          const Text('Khung gạch ngang là đã qua, đã có người đặt hoặc đang chờ chủ sân duyệt.', style: AppStyles.muted),
          const SizedBox(height: 10),
          if (_loadingTaken)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: LinearProgressIndicator(minHeight: 2, color: AppColors.darkGreen, backgroundColor: AppColors.lightGreen),
            ),
          if (_takenError != null) ...[
            NoteBox(kind: NoteKind.bad, text: _takenError!),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => _loadTaken(force: true), child: const Text('Tải lại lịch')),
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _half('Sáng', Icons.wb_sunny_outlined, AppColors.amberBg, AppColors.amber, 300, 720)),
              const SizedBox(width: 10),
              Expanded(child: _half('Chiều', Icons.nightlight_outlined, AppColors.pmBg, AppColors.pmText, 720, 1320)),
            ],
          ),
          if (_quoteError != null) ...[
            const SizedBox(height: 12),
            NoteBox(kind: NoteKind.bad, text: _quoteError!),
          ],
        ],
      ),
      bottomNavigationBar: PriceFooter(label: label, amount: _quote?.total ?? 0, buttonText: 'Xác nhận', onPressed: disabled ? null : _confirm),
    );
  }

  // --------------------------------------------------------------- lịch tháng
  Widget _calendar() {
    final t = today();
    final first = DateTime(_month.year, _month.month, 1);
    final offset = first.weekday - 1; // T2 = 0
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final canPrev = _month.year > t.year || (_month.year == t.year && _month.month > t.month);
    final sessionSet = _fixed ? _sessions.map((d) => d.toIso8601String()).toSet() : <String>{};

    final cells = <Widget>[
      for (final w in kWeekdayShort)
        Center(child: Text(w, style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600))),
      for (int i = 0; i < offset; i++) const SizedBox(),
    ];
    for (int d = 1; d <= days; d++) {
      final date = DateTime(_month.year, _month.month, d);
      final past = date.isBefore(t);
      final on = _fixed ? sessionSet.contains(date.toIso8601String()) : sameDay(date, _date);
      final isStart = _fixed && sameDay(date, _start);
      final isToday = sameDay(date, t);
      cells.add(GestureDetector(
        onTap: past
            ? null
            : () => _update(() {
                  if (_fixed) {
                    _start = date;
                  } else {
                    _date = date;
                  }
                }),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: past ? Colors.transparent : (on ? AppColors.darkGreen : AppColors.lightGreen),
            borderRadius: BorderRadius.circular(8),
            border: isStart
                ? Border.all(color: AppColors.lime, width: 2)
                : (isToday && !on ? Border.all(color: AppColors.primary, width: 1.5) : null),
          ),
          child: Text(
            '$d',
            style: TextStyle(
              fontSize: 12,
              fontWeight: on ? FontWeight.w700 : FontWeight.w500,
              color: past ? AppColors.disabledText : (on ? Colors.white : AppColors.text),
            ),
          ),
        ),
      ));
    }

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: canPrev ? () => setState(() => _month = DateTime(_month.year, _month.month - 1)) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(child: Text('Tháng ${_month.month}, ${_month.year}', textAlign: TextAlign.center, style: AppStyles.section)),
            IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)), icon: const Icon(Icons.chevron_right)),
          ],
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 1.15,
          children: cells,
        ),
      ],
    );
  }

  // ---------------------------------------------------------- khung giờ sáng/chiều
  Widget _half(String title, IconData icon, Color bg, Color fg, int from, int to) {
    final slots = <int>[for (int m = from; m < to; m += 60) m];
    return Column(
      children: [
        Container(
          height: 34,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 1.55,
          children: [for (final m in slots) _slot(m)],
        ),
      ],
    );
  }

  Widget _slot(int m) {
    final booked = _isBooked(m);
    final on = _slots.contains(m);
    return GestureDetector(
      onTap: booked
          ? null
          : () {
              setState(() {
                if (on) {
                  _slots.remove(m);
                } else {
                  _slots.add(m);
                }
              });
              _requote();
            },
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: booked ? AppColors.slotDisabledBg : (on ? AppColors.darkGreen : Colors.white),
          border: Border.all(color: on ? AppColors.darkGreen : AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${formatMinutes(m)}\n${formatMinutes(m + 60)}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            height: 1.3,
            fontWeight: on ? FontWeight.w700 : FontWeight.w400,
            color: booked ? AppColors.disabledText : (on ? Colors.white : AppColors.text),
            decoration: booked ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ nhỏ
  Widget _radio(String text, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? AppColors.darkGreen : AppColors.muted, size: 20),
            const SizedBox(width: 6),
            Text(text, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyBox(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          height: 44,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AppColors.lightGreen, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
          child: Text(value, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _toggleBox(String text, bool on, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? AppColors.darkGreen : Colors.white,
          border: Border.all(color: on ? AppColors.darkGreen : AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.white : AppColors.text)),
      ),
    );
  }
}
