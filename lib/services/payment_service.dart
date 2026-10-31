import 'api_client.dart';

/// Một dòng sao kê sau khi đối soát.
class ImportRow {
  final int row;
  final String time;
  final int? amount;
  final String content;
  final String ref; // mã giao dịch trên sao kê
  final String? code;
  final String? bookingId; // id đơn khớp mã (null nếu không có đơn)
  final int? expected; // tổng tiền của đơn (nếu tìm thấy)
  final String? customer;
  final String result; // matched | mismatch | not_found | no_code | not_transfer | cancelled | duplicate
  final String resultLabel;

  ImportRow.fromJson(Map<String, dynamic> d)
      : row = (d['row'] as num).toInt(),
        time = d['time'] ?? '',
        amount = (d['amount'] as num?)?.toInt(),
        content = d['content'] ?? '',
        ref = d['ref'] ?? '',
        code = d['code'],
        bookingId = d['bookingId'],
        expected = (d['expected'] as num?)?.toInt(),
        customer = d['customer'],
        result = d['result'] ?? '',
        resultLabel = d['resultLabel'] ?? '';
}

/// Kết quả một lần tải sao kê.
class ImportResult {
  final Map<String, int> summary;
  final List<ImportRow> rows;

  ImportResult.fromJson(Map<String, dynamic> d)
      : summary = asMap(d['summary'])
            .map((k, v) => MapEntry(k, (v as num).toInt())),
        rows = asList(d['rows']).map(ImportRow.fromJson).toList();

  int get matched => summary['matched'] ?? 0;
  int get mismatch => summary['mismatch'] ?? 0;
}

/// Giao dịch SePay tiền vào mà không gắn được đơn (cần hoàn tiền cho khách).
class SepayTransaction {
  final String id;
  final String? code; // mã đơn tìm được trong nội dung (null = không có mã)
  final int amount;
  final String content; // nội dung chuyển khoản (giao dịch cũ có thể trống)
  final String gateway; // ngân hàng
  final String ref; // mã tham chiếu ngân hàng
  final String transactionDate;
  final String? bookingId; // đơn có mã này (null nếu không có đơn)
  final String result; // no_code | not_found | cancelled | duplicate | not_transfer
  final String resultLabel;

  SepayTransaction.fromJson(Map<String, dynamic> d)
      : id = d['id'] ?? '',
        code = d['code'],
        amount = (d['amount'] as num?)?.toInt() ?? 0,
        content = d['content'] ?? '',
        gateway = d['gateway'] ?? '',
        ref = d['ref'] ?? '',
        transactionDate = d['transactionDate'] ?? '',
        bookingId = d['bookingId'],
        result = d['result'] ?? '',
        resultLabel = d['resultLabel'] ?? '';
}

/// Tài khoản nhận tiền chuyển khoản (SePay theo dõi tài khoản này).
class BankInfo {
  final String bank; // tên viết tắt theo VietQR, vd MBBank
  final String accountNumber;
  final String accountName;

  BankInfo.fromJson(Map<String, dynamic> d)
      : bank = d['bank'] ?? '',
        accountNumber = d['accountNumber'] ?? '',
        accountName = d['accountName'] ?? '';

  /// Ảnh VietQR điền sẵn số tiền và nội dung (mã đơn SN…).
  String qrUrl({required int amount, required String content}) =>
      Uri.https('vietqr.app', '/img', {
        'acc': accountNumber,
        'bank': bank,
        'amount': '$amount',
        'des': content,
      }).toString();
}

/// API thanh toán: tài khoản nhận tiền (khách), đối soát (admin).
class PaymentService {
  final _api = ApiClient.instance;

  /// Tài khoản nhận tiền để hiện mã QR chuyển khoản.
  Future<BankInfo> getBankInfo() async =>
      BankInfo.fromJson(asMap(await _api.get('/payments/bank-info', auth: true)));

  /// Tải file sao kê .xlsx lên, nhận lại kết quả khớp từng dòng.
  Future<ImportResult> importStatement(
          {required List<int> bytes, required String filename}) async =>
      ImportResult.fromJson(asMap(await _api.upload('/payments/import',
          bytes: bytes, filename: filename)));

  /// Tiền vào qua SePay mà không gắn được đơn nào, mới nhất trước (admin).
  Future<List<SepayTransaction>> getSepayUnmatched() async =>
      asList(await _api.get('/payments/sepay-unmatched', auth: true))
          .map(SepayTransaction.fromJson)
          .toList();
}
