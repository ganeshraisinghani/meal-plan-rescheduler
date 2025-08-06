import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // For emulator use 10.0.2.2, for device use actual IP or localhost if hosted locally.
  final String baseUrl = 'http://localhost:3000';

  // Fetch all delivery slots
  Future<List<dynamic>?> fetchAllSlots() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/delivery-slots'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        print('Failed to fetch slots: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception fetching slots: $e');
      return null;
    }
  }

  // Reschedule an entire delivery slot by slotId
  Future<bool> rescheduleSlot(String slotId, String newDate, String newTime) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/delivery-slots/$slotId/reschedule'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'newDate': newDate, 'newTime': newTime}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Exception rescheduling slot: $e');
      return false;
    }
  }

  /// Update individual item within a slot.
  ///
  /// Only the fields provided (non-null) will be sent to backend.
  Future<bool> updateItem(
    String slotId,
    String itemId, {
    String? address,
    String? timeSlot,
    bool? skipped,
    String? swappedWith,
    String? movedDate,
  }) async {
    try {
      final Map<String, dynamic> body = {};

      if (address != null) body['address'] = address;
      if (timeSlot != null) body['timeSlot'] = timeSlot;
      if (skipped != null) body['skipped'] = skipped;
      if (swappedWith != null) body['swappedWith'] = swappedWith;
      if (movedDate != null) body['movedDate'] = movedDate;

      final response = await http.put(
        Uri.parse('$baseUrl/api/delivery-slots/$slotId/items/$itemId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode != 200) {
        print('Failed to update item: ${response.statusCode} ${response.body}');
      }

      return response.statusCode == 200;
    } catch (e) {
      print('Exception updating item: $e');
      return false;
    }
  }
}
