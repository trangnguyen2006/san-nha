import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';

/// Module A (Trinh) – Trung tâm trợ giúp
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final faq = MockData.faq;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Trung tâm trợ giúp'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionLabel('Câu hỏi thường gặp'),
          Container(
            decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < faq.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  InkWell(
                    onTap: () => setState(() => _open = _open == i ? null : i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(child: Text(faq[i][0], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                          Icon(_open == i ? Icons.expand_less : Icons.expand_more, color: AppColors.muted),
                        ],
                      ),
                    ),
                  ),
                  if (_open == i)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Text(faq[i][1], style: const TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.5)),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionLabel('Vẫn cần hỗ trợ?'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
            child: const Row(
              children: [
                Icon(Icons.phone_outlined, size: 20, color: AppColors.muted),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tổng đài hỗ trợ: 1900 0000', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      SizedBox(height: 4),
                      Text('Hoặc gọi số điện thoại của sân trong trang chi tiết sân.', style: TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}