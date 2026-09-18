import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:esderp/constants/api_path.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import 'dart:io';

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
  // ============================================================
// UPDATE DELIVERY
// ============================================================

  Future<Map<String, dynamic>> updateDelivery({
    required String token,
    required int orderId,
    required String deliveryDate,
    required File deliveryPhoto,
  }) async {
    try {
      final String url =
          '$baseUrl$updateDeliveryPath/$orderId/update-delivery';

      final uri = Uri.parse(url);

      final request = http.MultipartRequest(
        'POST',
        uri,
      );

      // --------------------------------------------------------
      // Authorization
      // --------------------------------------------------------

      request.headers['Authorization'] =
      'Bearer $token';

      // --------------------------------------------------------
      // Delivery date
      // --------------------------------------------------------

      request.fields['delivery_date'] =
          deliveryDate;

      // --------------------------------------------------------
      // Delivery photo
      // --------------------------------------------------------

      String extension = path
          .extension(deliveryPhoto.path)
          .replaceFirst('.', '')
          .toLowerCase();

      if (extension == 'jpg') {
        extension = 'jpeg';
      }

      if (!['jpeg', 'png', 'webp'].contains(extension)) {
        extension = 'jpeg';
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'delivery_photo',
          deliveryPhoto.path,
          contentType: MediaType(
            'image',
            extension,
          ),
        ),
      );

      // --------------------------------------------------------
      // Send request
      // --------------------------------------------------------

      final streamedResponse =
      await request.send();

      final response =
      await http.Response.fromStream(
        streamedResponse,
      );

      print(
        'Update Delivery Status: ${response.statusCode}',
      );

      print(
        'Update Delivery Response: ${response.body}',
      );

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        return {
          'code': response.statusCode,
          'data': {
            'message':
            'Invalid response from server.',
          },
        };
      }

      return {
        'code': response.statusCode,
        'data': decoded,
      };
    } catch (e) {
      print(
        'Update Delivery Error: $e',
      );

      return {
        'code': 500,
        'data': {
          'message':
          'Unable to connect to server.',
        },
      };
    }
  }
}
