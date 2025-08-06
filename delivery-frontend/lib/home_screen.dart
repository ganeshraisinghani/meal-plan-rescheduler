import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'api_service.dart';

class DeliverySlotsScreen extends StatefulWidget {
  @override
  _DeliverySlotsScreenState createState() => _DeliverySlotsScreenState();
}

class _DeliverySlotsScreenState extends State<DeliverySlotsScreen> {
  final ApiService apiService = ApiService();
  List<dynamic>? slots;
  bool isLoading = true;

  final List<String> addresses = ['Home', 'Work', 'Other'];
  final List<String> timeSlots = ['10:00', '12:00', '14:00', '16:00'];

  @override
  void initState() {
    super.initState();
    fetchSlots();
  }

  Future<void> fetchSlots() async {
    final fetchedSlots = await apiService.fetchAllSlots();
    setState(() {
      slots = fetchedSlots;
      isLoading = false;
    });
  }

  Future<void> rescheduleSlot(String slotId) async {
    final newDate = '2025-08-10';
    final newTime = '12:00';

    bool success = await apiService.rescheduleSlot(slotId, newDate, newTime);
    if (success) {
      fetchSlots();
    }
  }

  Widget _buildItem(dynamic item, String slotId) {
    String currentAddress = addresses.contains(item['address']) ? item['address'] : addresses.first;
    String currentTimeSlot = timeSlots.contains(item['timeSlot']) ? item['timeSlot'] : timeSlots.first;

    return Card(
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Food: ${item['foodItem']}', style: TextStyle(fontWeight: FontWeight.bold)),

            // Address Dropdown
            DropdownButton<String>(
              value: currentAddress,
              hint: Text('Select Address'),
              items: addresses.map((addr) {
                return DropdownMenuItem<String>(
                  value: addr,
                  child: Text('Address: $addr'),
                );
              }).toList(),
              onChanged: (val) async {
                if (val != null) {
                  await apiService.updateItem(slotId, item['_id'], address: val);
                  fetchSlots();
                }
              },
            ),

            // Time Slot Dropdown
            DropdownButton<String>(
              value: currentTimeSlot,
              hint: Text('Select Time'),
              items: timeSlots.map((time) {
                return DropdownMenuItem<String>(
                  value: time,
                  child: Text('Time: $time'),
                );
              }).toList(),
              onChanged: (val) async {
                if (val != null) {
                  await apiService.updateItem(slotId, item['_id'], timeSlot: val);
                  fetchSlots();
                }
              },
            ),

            // Skip Toggle
            Row(
              children: [
                Text('Skip this item'),
                Switch(
                  value: item['skipped'] == true,
                  onChanged: (val) async {
                    await apiService.updateItem(slotId, item['_id'], skipped: val);
                    fetchSlots();
                  },
                ),
              ],
            ),

            // Swap field
            Row(
              children: [
                Text('Swap with:'),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onSubmitted: (val) async {
                      if (val.isNotEmpty) {
                        await apiService.updateItem(slotId, item['_id'], swappedWith: val);
                        fetchSlots();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: item['swappedWith'] ?? 'Enter item name',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8),

            // Move to another day
            Row(
              children: [
                Text('Move to:'),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () async {
                    DateTime? selected = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2025, 12, 31),
                    );
                    if (selected != null) {
                      final formattedDate = DateFormat('yyyy-MM-dd').format(selected);
                      await apiService.updateItem(slotId, item['_id'], movedDate: formattedDate);
                      fetchSlots();
                    }
                  },
                  child: Text(item['movedDate'] ?? 'Select Date'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Delivery Slots')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: slots?.length ?? 0,
              itemBuilder: (context, index) {
                final slot = slots![index];
                return ExpansionTile(
                  title: Text('Date: ${slot['date']} Time: ${slot['time']}'),
                  children: [
                    ...slot['items'].map<Widget>((item) => _buildItem(item, slot['_id'])).toList(),
                    SizedBox(height: 8),
                    TextButton(
                      onPressed: () => rescheduleSlot(slot['_id']),
                      child: Text('Reschedule Entire Slot'),
                    ),
                    SizedBox(height: 8),
                  ],
                );
              },
            ),
    );
  }
}
