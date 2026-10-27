import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../payment/payment_screen.dart';

/// Module C (Bảo) – Chọn lịch: Vãng lai / Cố định, chọn ngày, sân, khung giờ.
/// TODO(Bảo): thay MockData.isSlotBooked bằng BookingService.getTaken(),
/// tổng tiền bằng BookingService.quote().
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.venue});
  final MockVenue venue;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  bool _fixed = false;
  late DateTime _month = DateTime(today().year, today().month);
  DateTime _date = today(); // vãng lai
  DateTime _start = today(); // cố định
  final Set<int> _wds = {0, 2, 4}; // T2, T4, T6
  int _court = 1;
  final List<int> _slots = [];

  MockVenue get v => widget.venue;
  DateTime get _refDate => _fixed ? _start : _date;
  List<DateTime> get _sessions => sessionsOf(_start, _wds.toList()..sort());

  void _pruneSlots() {
    _slots.removeWhere((m) => MockData.isSlotBooked(v, _refDate, m ~/ 60, _court));
  }

  int get _total {
    if (_fixed) return _sessions.length * _slots.length * v.priceFixed;
    return _slots.length * MockData.slotPrice(v, _date);
  }

  void _confirm() {
    final order = MockOrder(
      code: MockData.newCode(),
      type: OrderType.court,
      customerName: MockData.user.name,
      phone: MockData.user.phone,
      venueId: v.id,
      court: _court,
      isFixed: _fixed,
      start: _refDate,
      weekdays: _fixed ? (_wds.toList()..sort()) : const [],
      slots: [..._slots]..sort(),
      total: _total,
    );
    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(order: order)));
  }

  @override
  Widget build(BuildContext context) {
    final n = _sessions.length;
    final hours = _slots.length;
    final disabled = _slots.isEmpty || (_fixed && n < 12);
    final label = _fixed ? '$n buổi × $hours giờ · tạm tính' : '$hours giờ · ngày ${formatDayMonth(_date)} · tạm tính';

    return Scaffold(
      appBar: SubPageAppBar(title: 'Chọn lịch · ${v.name}'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _radio('Vãng lai', !_fixed, () => setState(() {
                    _fixed = false;
                    _pruneSlots();
                  })),
              const SizedBox(width: 20),
              _radio('Cố định', _fixed, () => setState(() {
                    _fixed = true;
                    _pruneSlots();
                  })),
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
                      child: _toggleBox(kWeekdayShort[i], _wds.contains(i), () => setState(() {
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
                AppChip(label: 'Sân $c', selected: _court == c, onTap: () => setState(() {
                      _court = c;
                      _pruneSlots();
                    })),
            ],
          ),
          const SizedBox(height: 16),
          const SectionLabel('Khung giờ'),
          const Text('Khung gạch ngang là đã có người đặt hoặc đang chờ chủ sân duyệt.', style: AppStyles.muted),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _half('Sáng', Icons.wb_sunny_outlined, AppColors.amberBg, AppColors.amber, 300, 720)),
              const SizedBox(width: 10),
              Expanded(child: _half('Chiều', Icons.nightlight_outlined, AppColors.pmBg, AppColors.pmText, 720, 1320)),
            ],
          ),
        ],
      ),
      bottomNavigationBar: PriceFooter(label: label, amount: _total, buttonText: 'Xác nhận', onPressed: disabled ? null : _confirm),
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
            : () => setState(() {
                  if (_fixed) {
                    _start = date;
                  } else {
                    _date = date;
                  }
                  _pruneSlots();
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
    final booked = MockData.isSlotBooked(v, _refDate, m ~/ 60, _court);
    final on = _slots.contains(m);
    return GestureDetector(
      onTap: booked
          ? null
          : () => setState(() {
                if (on) {
                  _slots.remove(m);
                } else {
                  _slots.add(m);
                }
              }),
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