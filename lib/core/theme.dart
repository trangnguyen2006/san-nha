import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bảng màu Sân Nhà (theo style guide của nhóm + prototype HTML).
class AppColors {
  AppColors._();

  static const primary = Color(
    0xFF65B741,
  ); // Primary Green: màu chủ đạo, trạng thái được chọn, viền ô đang nhập
  static const darkGreen = Color(
    0xFF2D6A32,
  ); // Dark Green: header, nút chính, tiêu đề, icon, giá tiền
  static const lime = Color(
    0xFFC7F36B,
  ); // Lime Green: điểm nhấn thể thao, nền logo
  static const lightGreen = Color(
    0xFFF2F8EC,
  ); // Light Green: nền thẻ sân, vùng thông tin phụ
  static const white = Color(0xFFFFFFFF); // White: nền chính
  static const text = Color(
    0xFF26332A,
  ); // Dark Text: văn bản chính, giá sân, thông tin quan trọng
  static const border = Color(
    0xFFE5EAE3,
  ); // Border Gray: viền thẻ, đường phân cách

  // ---- Màu bổ sung (Trinh chốt theo prototype) ----
  static const textMuted = Color(0xFF5B675E); // chữ phụ, mô tả nhỏ
  static const pending = Color(0xFF8A5300); // nhãn Chờ duyệt (cam)
  static const pendingBg = Color(0xFFFFF2DC);
  static const approved = darkGreen; // nhãn Đã duyệt
  static const approvedBg = Color(0xFFE3F2E3);
  static const cancelled = Color(0xFFB42318); // nhãn Đã hủy (đỏ)
  static const cancelledBg = Color(0xFFFCECEA);

  static const disabledText = Color(0xFF8A958C); // ngày đã qua, khung giờ kín
  static const slotDisabledBg = Color(0xFFF4F5F4);
  static const switchOff = Color(0xFFCBD3C8);
  static const grayBg = Color(0xFFEEF1ED); // nhãn trung tính
  static const amberBorder = Color(0xFFF0D9B0);
  static const redBorder = Color(0xFFF1C9C4);
  static const blue = Color(0xFF2B6CB0);
  static const pmBg = Color(0xFFE7EEF8); // nền khung giờ "Chiều"
  static const pmText = Color(0xFF24507F);
  static const map = Color(0xFFE6EFE1); // nền bản đồ

  // Tên gọi ngắn dùng trong UI mẫu (trỏ về màu ở trên)
  static const muted = textMuted;
  static const amber = pending;
  static const amberBg = pendingBg;
  static const red = cancelled;
  static const redBg = cancelledBg;
  static const okBg = approvedBg;

  // Màu từng môn (đúng mã trong prototype)
  static const badminton = darkGreen;
  static const pickleball = Color(0xFF2B6CB0);
  static const football = Color(0xFFB83227);
  static const tennis = Color(0xFF9A5B00);

  static const sport = <String, Color>{
    'cl': badminton, // Cầu lông
    'pb': pickleball, // Pickleball
    'bd': football, // Bóng đá
    'tn': tennis, // Tennis
  };
}

/// Tên môn hiển thị.
const sportNames = <String, String>{
  'cl': 'Cầu lông',
  'pb': 'Pickleball',
  'bd': 'Bóng đá',
  'tn': 'Tennis',
};

/// Kiểu chữ Montserrat:
/// SemiBold (w600) cho tên sân, tiêu đề thẻ; Regular (w400) cho nội dung, mô tả;
/// Bold (w700) cho nút hành động.
class AppText {
  AppText._();

  static TextStyle title({double size = 16, Color color = AppColors.text}) =>
      GoogleFonts.montserrat(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle body({double size = 14, Color? color}) =>
      GoogleFonts.montserrat(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.text,
      );

  static TextStyle button({double size = 15, Color color = AppColors.white}) =>
      GoogleFonts.montserrat(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
      );

  /// Giá sân: đậm, màu chữ chính.
  static TextStyle price({double size = 15}) => GoogleFonts.montserrat(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );
}

/// Kiểu chữ cố định (const) dùng trong UI mẫu. Font Montserrat lấy từ theme.
class AppStyles {
  AppStyles._();
  static const title = TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text);
  static const section = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text);
  static const body = TextStyle(fontSize: 13, color: AppColors.text);
  static const muted = TextStyle(fontSize: 12, color: AppColors.muted);
  static const price = TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkGreen);
}

/// Bo góc dùng chung.
class AppRadius {
  AppRadius._();
  static const card = 16.0;
  static const button = 12.0;
  static const chip = 20.0;
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.montserrat().fontFamily, // Montserrat cho cả app
    );
    final textTheme = base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );

    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        secondary: AppColors.darkGreen,
        onSecondary: AppColors.white,
        tertiary: AppColors.lime,
        surface: AppColors.white,
        onSurface: AppColors.text,
        outline: AppColors.border,
      ),
      scaffoldBackgroundColor: AppColors.white,
      textTheme: textTheme.copyWith(
        titleLarge: AppText.title(size: 20),
        titleMedium: AppText.title(size: 16),
        titleSmall: AppText.title(size: 14),
        bodyLarge: AppText.body(size: 16),
        bodyMedium: AppText.body(size: 14),
        bodySmall: AppText.body(size: 12, color: AppColors.textMuted),
        labelLarge: AppText.button(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppText.title(size: 18),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightGreen,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      // Nút chính dùng xanh đậm như prototype (chữ trắng đọc rõ hơn).
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(48),
          textStyle: AppText.button(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.darkGreen.withAlpha(115),
          disabledForegroundColor: AppColors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          textStyle: AppText.button(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkGreen,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColors.border),
          textStyle: AppText.button(color: AppColors.darkGreen),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.darkGreen,
          textStyle: AppText.button(size: 13, color: AppColors.darkGreen),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: AppText.body(color: AppColors.textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: const BorderSide(color: AppColors.cancelled),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: const BorderSide(color: AppColors.cancelled, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        labelStyle: AppText.body(size: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.lightGreen,
        labelTextStyle: WidgetStatePropertyAll(AppText.body(size: 12)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.text,
        contentTextStyle: AppText.body(color: AppColors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}