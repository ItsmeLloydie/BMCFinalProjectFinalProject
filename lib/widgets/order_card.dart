import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderCard({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    // Safely get the timestamp
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate;

    if (timestamp != null) {
      formattedDate = DateFormat('MM/dd/yyyy - hh:mm a')
          .format(timestamp.toDate());
    } else {
      formattedDate = 'Date not available';
    }

    // SAFELY get totalPrice - FIXED LINE
    final dynamic totalPriceData = orderData['totalPrice'];
    final double totalPrice = (totalPriceData is num) ? totalPriceData.toDouble() : 0.0;

    // SAFELY get itemCount
    final dynamic itemCountData = orderData['itemCount'];
    final int itemCount = (itemCountData is int) ? itemCountData : 0;

    // SAFELY get status
    final String status = orderData['status']?.toString() ?? 'Pending';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListTile(
          // FIXED: Using the safely converted totalPrice
          title: Text(
            'Total: ₱${totalPrice.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),

          // FIXED: Using the safely converted itemCount
          subtitle: Text(
            'Items: $itemCount\n'
                'Status: $status',
          ),

          trailing: Text(
            formattedDate,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),

          isThreeLine: true,
        ),
      ),
    );
  }
}