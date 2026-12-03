import 'dart:io';

import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/reports/farm_report.dart';

/// Reporting a farm — `/reports`.
///
/// The list of farms comes from the server, which derives it from the
/// customer's own orders; the app never picks who can be reported.
class ReportRepository {
  ReportRepository({required this.api});

  final ApiClient api;

  List<dynamic> _asList(ApiResponse res) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return const [];
  }

  Future<List<ReportableFarm>> farms() async {
    final res = await api.get(path: ApiConstants.reportableFarms);
    return _asList(
      res,
    ).whereType<Map<String, dynamic>>().map(ReportableFarm.fromJson).toList();
  }

  Future<List<ReportableOrder>> ordersWith(String sellerId) async {
    final res = await api.get(path: ApiConstants.reportableOrders(sellerId));
    return _asList(
      res,
    ).whereType<Map<String, dynamic>>().map(ReportableOrder.fromJson).toList();
  }

  Future<List<FarmReport>> mine() async {
    final res = await api.get(path: ApiConstants.myReports);
    return _asList(
      res,
    ).whereType<Map<String, dynamic>>().map(FarmReport.fromJson).toList();
  }

  /// Files a report. [evidence] is the receipt or screenshot backing it up —
  /// optional, because a customer may be reporting something no receipt shows.
  Future<void> submit({
    required String sellerId,
    required String reason,
    String? details,
    String? orderId,
    File? evidence,
  }) async {
    await api.post(
      path: ApiConstants.reports,
      body: {
        'seller_id': sellerId,
        'reason': reason,
        if (details != null && details.isNotEmpty) 'details': details,
        if (orderId != null) 'order_id': orderId,
      },
      files: evidence == null
          ? null
          : [await UploadFile.fromFile(fieldName: 'evidence', file: evidence)],
    );
  }
}
