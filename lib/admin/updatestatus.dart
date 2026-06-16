import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class OrderConfirmationPage extends StatelessWidget {
  final String orderId;

  // Constructor to accept orderId from the previous page
  const OrderConfirmationPage({Key? key, required this.orderId}) : super(key: key);

  // Function to update the order status in Firestore
  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('Orders').doc(orderId).update({
        'status': newStatus,
      });
    } catch (e) {
      print('Error updating order status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Query Firestore to fetch the specific user's order details
        stream: FirebaseFirestore.instance
            .collection('Orders')
            .where(FieldPath.documentId, isEqualTo: orderId) // Filter by orderId
            .snapshots(),
        builder: (context, snapshot) {
          // Show a loader while fetching data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Check if there was an error in fetching data
          if (snapshot.hasError) {
            return const Center(child: Text('Error fetching order data.'));
          }

          // If no data is found
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }

          final orderDoc = snapshot.data!.docs.first; // Get the first order document
          final orderData = orderDoc.data() as Map<String, dynamic>;
          final orderId = orderDoc.id;
          final orderName = orderData['name'] ?? 'Unknown';
          final orderAddress = orderData['address'] ?? 'No address provided';
          final orderPhone = orderData['phone'] ?? 'No phone number provided';
          final subtotal = orderData['subtotal']?.toDouble() ?? 0.0;
          final status = orderData['status'] ?? 'Pending';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Summary Section
                const Text(
                  'Order Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text('Order ID: $orderId'),
                const SizedBox(height: 5),
                Text('Name: $orderName'),
                const SizedBox(height: 5),
                Text('Address: $orderAddress'),
                const SizedBox(height: 5),
                Text('Phone: $orderPhone'),
                const SizedBox(height: 10),

                // Display subtotal and order status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal:', style: TextStyle(fontSize: 16)),
                    Text('Rs. ${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Order Status:', style: TextStyle(fontSize: 16)),
                    Text(status, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),

                // Dropdown to change the order status
                DropdownButton<String>(
                  value: status,
                  onChanged: (String? newStatus) {
                    if (newStatus != null && newStatus != status) {
                      _updateOrderStatus(orderId, newStatus);
                    }
                  },
                  items: ['Pending', 'Shipped', 'Delivered', 'Cancelled']
                      .map((statusOption) => DropdownMenuItem<String>(
                            value: statusOption,
                            child: Text(statusOption),
                          ))
                      .toList(),
                ),

                const SizedBox(height: 20),

                // Button to go back to CartPage or other actions
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Go back to the CartPage or another page
                  },
                  child: const Text('Go Back to Cart'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
