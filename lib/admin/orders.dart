import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'drawer.dart';

class OrderConfirmationPage extends StatelessWidget {
  final String userName;
  const OrderConfirmationPage({super.key, required this.userName});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
      ),
      drawer: sidebar(
        userName: userName,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Query Firestore to fetch the user's order details
        stream: FirebaseFirestore.instance.collection('Orders').snapshots(),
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

          // Display all orders in the list
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 250, 218, 221),
                  Color.fromARGB(255, 197, 234, 248),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ListView.builder(
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final orderDoc =
                    snapshot.data!.docs[index]; // Get the order document
                final orderData = orderDoc.data() as Map<String, dynamic>;
                final orderId = orderDoc.id;
                final orderName = orderData['name'] ?? 'Unknown';
                final orderAddress =
                    orderData['address'] ?? 'No address provided';
                final orderPhone =
                    orderData['phone'] ?? 'No phone number provided';
                final subtotal = orderData['subtotal']?.toDouble() ?? 0.0;
                final status = orderData['status'] ?? 'Pending';

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4.0,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order Summary Section
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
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
                              const Text('Subtotal:',
                                  style: TextStyle(fontSize: 16)),
                              Text('Rs. ${subtotal.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 16)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Order Status:',
                                  style: TextStyle(fontSize: 16)),
                              Text(status,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Update Status Button
                          ElevatedButton(
                            onPressed: () async {
                              // Show a dialog or use a new status selection
                              final newStatus =
                                  await _showStatusDialog(context);
                              if (newStatus != null) {
                                // Update the order status in Firestore
                                await FirebaseFirestore.instance
                                    .collection('Orders')
                                    .doc(orderId)
                                    .update({'status': newStatus});
                              }
                            },
                            child: const Text(
                              'Update Status',
                            ),
                          ),

                          // Button to go back to CartPage or other actions
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // Method to show the status selection dialog
  Future<String?> _showStatusDialog(BuildContext context) async {
    String selectedStatus = 'Pending'; // Default status
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Order Status'),
          content: DropdownButton<String>(
            value: selectedStatus,
            onChanged: (String? newValue) {
              if (newValue != null) {
                selectedStatus = newValue;
              }
            },
            items: <String>['Pending', 'Shipped', 'Delivered', 'Cancelled']
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context)
                    .pop(selectedStatus); // Return the selected status
              },
              child: const Text('Update'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(null); // Return null if no update
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
