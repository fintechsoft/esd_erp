import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:esderp/constants/api_path.dart';

class OrderService {
  OrderService._();
  static final instance = OrderService._();

  Future<Map<String, dynamic>> getOrders(
    String token,
    int company, {
    String? startDate,
    String? endDate,
    int? customerId,
    int page = 1,
    int perPage = 20,
  }) async {
    final String url = baseUrl + orderlist; // e.g. "/api/v1/auth/login"
    final params = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (startDate != null) params['start_date'] = startDate;
    if (endDate != null) params['end_date'] = endDate;
    if (customerId != null) params['customer_id'] = customerId.toString();

    final uri = Uri.parse('${url}/$company')
        .replace(queryParameters: params);

    final response = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });

    return {
      'code': response.statusCode,
      'data': json.decode(response.body),
    };
  }
}
