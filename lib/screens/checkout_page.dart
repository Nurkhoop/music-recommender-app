import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';

class CheckoutPage extends StatefulWidget {
  final CartManager cartManager;
  final Function() didUpdate;
  final Function(Order) onSubmit;

  const CheckoutPage({
    super.key,
    required this.cartManager,
    required this.didUpdate,
    required this.onSubmit,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  Set<int> selectedSegment = {0};
  TimeOfDay? selectedTime = TimeOfDay.now();
  DateTime? selectedDate = DateTime.now();
  final TextEditingController _nameController = TextEditingController();

  String formatDate(DateTime? dateTime) {
    if (dateTime == null) return 'Select Date';
    return DateFormat('yyyy-MM-dd').format(dateTime);
  }

  String formatTimeOfDay(TimeOfDay? timeOfDay) {
    if (timeOfDay == null) return 'Select Time';
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Shipping & Delivery',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Home Delivery'), icon: Icon(Icons.home)),
                ButtonSegment(value: 1, label: Text('Post Office'), icon: Icon(Icons.local_post_office)),
              ],
              selected: selectedSegment,
              onSelectionChanged: (newSelection) => setState(() => selectedSegment = newSelection),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Receiver Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(formatDate(selectedDate)),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) setState(() => selectedDate = picked);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.access_time),
                    label: Text(formatTimeOfDay(selectedTime)),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime ?? TimeOfDay.now(),
                      );
                      if (picked != null) setState(() => selectedTime = picked);
                    },
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text('Your Selection', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: widget.cartManager.isEmpty 
                ? const Center(child: Text('Cart is empty'))
                : ListView.builder(
                    itemCount: widget.cartManager.items.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartManager.itemAt(index);
                      return ListTile(
                        leading: CircleAvatar(child: Text('${item.quantity}')),
                        title: Text(item.name),
                        trailing: Text('\$${(item.price * item.quantity).toStringAsFixed(2)}'),
                      );
                    },
                  ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: widget.cartManager.isEmpty ? null : () {
                final order = Order(
                  selectedSegment: selectedSegment,
                  selectedTime: selectedTime,
                  selectedDate: selectedDate,
                  name: _nameController.text,
                  items: List.from(widget.cartManager.items),
                );
                widget.onSubmit(order);
                widget.cartManager.resetCart();
                widget.didUpdate();
              },
              child: Text('Complete Purchase - \$${widget.cartManager.totalCost.toStringAsFixed(2)}'),
            ),
          ],
        ),
      ),
    );
  }
}
