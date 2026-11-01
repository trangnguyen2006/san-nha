import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Nền xanh có hoạ tiết sân (header Trang chủ, Giải đấu, Admin...)
class GreenHeader extends StatelessWidget {
  const GreenHeader({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(16, 18, 16, 18)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      color: AppColors.darkGreen,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _HeaderDecoPainter())),
          Padding(padding: padding.copyWith(top: padding.top + top), child: child),
        ],
      ),
    );
  }
}

class _HeaderDecoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 390;
    final line = Paint()
      ..color = Colors.white.withAlpha(33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(Rect.fromLTWH(190 * sx, -30, 240 * sx, size.height + 30), line);
    for (final x in [230.0, 310.0, 390.0]) {
      canvas.drawLine(Offset(x * sx, -30), Offset(x * sx, size.height), line);
    }
    canvas.drawLine(Offset(190 * sx, size.height * 0.4), Offset(430 * sx, size.height * 0.4), line);
    canvas.drawCircle(Offset(20 * sx, size.height + 20), 80, Paint()..color = AppColors.lime.withAlpha(31));
    canvas.drawCircle(Offset(372 * sx, size.height - 12), 34, Paint()..color = AppColors.primary.withAlpha(89));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logo vuông bo góc màu lime
class LogoBox extends StatelessWidget {
  const LogoBox({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(size * 0.32)),
      clipBehavior: Clip.antiAlias,
      // Ngôi nhà trong logo Sân Nhà (assets/logo_mark.png, nền trắng)
      child: Image.asset('assets/logo_mark.png', fit: BoxFit.cover),
    );
  }
}

/// Header xanh có tiêu đề + mô tả + nút bên phải (Giải đấu, Đơn đặt, Quản lý sân...)
class GreenTitleHeader extends StatelessWidget {
  const GreenTitleHeader({super.key, required this.title, this.subtitle, this.action, this.showBack = false});

  final String title;
  final String? subtitle;
  final Widget? action;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return GreenHeader(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
              tooltip: 'Quay lại',
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(230))),
                  ),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Nút trắng nhỏ trên header xanh: "+ Thêm sân", "+ Tạo giải"
class HeaderActionButton extends StatelessWidget {
  const HeaderActionButton({super.key, required this.label, required this.onPressed, this.icon = Icons.add_circle_outline});

  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkGreen,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: AppText.button(size: 12),
      ),
    );
  }
}

/// AppBar trắng có nút quay lại + đường kẻ dưới (các màn con)
class SubPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SubPageAppBar({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.text)),
      actions: actions,
      bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, thickness: 1, color: AppColors.border)),
    );
  }
}

/// Tiêu đề giữa (màn Tài khoản của khách)
class CenterTitleBar extends StatelessWidget implements PreferredSizeWidget {
  const CenterTitleBar({super.key, required this.title});
  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
      bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, thickness: 1, color: AppColors.border)),
    );
  }
}