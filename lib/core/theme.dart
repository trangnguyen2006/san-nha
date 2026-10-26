import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bảng màu Sân Nhà (theo style guide của nhóm).
class AppColors {
  AppColors._();

  static const primary = Color(
    0xFF65B741,
  ); // Primary Green: màu chủ đạo, nút đặt sân, trạng thái được chọn
  static const darkGreen = Color(
    0xFF2D6A32,
  ); // Dark Green: tiêu đề, icon, thành phần nhấn mạnh
  static const lime = Color(
    0xFFC7F36B,
  ); // Lime Green: điểm nhấn thể thao, khuyến mãi, chi tiết đồ họa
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

  // ---- Màu bổ sung: style guide chưa có, nhóm xem lại và chốt ----
  static final textMuted = text.withValues(alpha: 0.6); // chữ phụ, mô tả nhỏ
  static const pending = Color(0xFFB7791F); // nhãn Chờ duyệt (cam)
  static const pendingBg = Color(0xFFFFF4DC);
  static const approved = darkGreen; // nhãn Đã duyệt
  static const approvedBg = lightGreen;
  static const cancelled = Color(0xFFC0392B); // nhãn Đã hủy (đỏ)
  static const cancelledBg = Color(0xFFFDECEA);

  /// Màu từng môn. TODO: lấy đúng mã màu từ prototype nếu khác.
  static const sport = <String, Color>{
    'cl': darkGreen, // Cầu lông
    'pb': Color(0xFF2B6CB0), // Pickleball
    'bd': Color(0xFFC0392B), // Bóng đá
    'tn': Color(0xFFB7791F), // Tennis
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
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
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
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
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
