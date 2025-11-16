import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:ecommerce_app/screens/admin_all_orders_screen.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Analytics Dashboard')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('status', isEqualTo: 'Completed')
            .orderBy('createdAt', descending: true) // Order by newest first
            .snapshots(),
        builder: (context, ordersSnapshot) {
          if (ordersSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ordersSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Error Loading Analytics',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${ordersSnapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      onPressed: () {
                        // Force rebuild
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const AdminAnalyticsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          final completedOrders = ordersSnapshot.data?.docs ?? [];

          // Calculate total revenue and items sold from ALL completed orders
          double totalRevenue = 0.0;
          int totalOrders = completedOrders.length;
          int totalItemsSold = 0;
          Map<String, int> productSalesCount = {}; // Track sales per product

          // Process each completed order to calculate statistics
          for (var order in completedOrders) {
            final data = order.data() as Map<String, dynamic>;

            // Add to total revenue
            final total = (data['totalPrice'] ?? 0.0) as double;
            totalRevenue += total;

            // Process items in the order
            final items = data['items'] as List<dynamic>? ?? [];
            for (var item in items) {
              final itemData = item as Map<String, dynamic>;
              final quantity = (itemData['quantity'] ?? 0) as int;
              totalItemsSold += quantity;

              // Track sales per product
              // Try both 'id' and 'productId' fields for compatibility
              final productId =
                  (itemData['id'] ?? itemData['productId'] ?? '') as String;
              if (productId.isNotEmpty) {
                productSalesCount[productId] =
                    (productSalesCount[productId] ?? 0) + quantity;
              }
            }
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .snapshots(),
            builder: (context, productsSnapshot) {
              if (productsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (productsSnapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error Loading Products',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${productsSnapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final products = productsSnapshot.data?.docs ?? [];

              // Create a map of product names for lookup
              Map<String, String> productNames = {};
              Map<String, String> productImages = {};

              for (var product in products) {
                final productData = product.data() as Map<String, dynamic>;
                productNames[product.id] =
                    productData['name'] ?? 'Unknown Product';
                productImages[product.id] = productData['imageUrl'] ?? '';
              }

              // Sort products by sales count (descending) and get top 5
              final sortedProducts = productSalesCount.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));

              final topProducts = sortedProducts.take(5).toList();

              // Get latest 5 completed orders (already sorted by createdAt descending)
              final latestOrders = completedOrders.take(5).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Total Revenue',
                            value: '₱${totalRevenue.toStringAsFixed(2)}',
                            icon: Icons.payments,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Orders',
                            value: '$totalOrders',
                            icon: Icons.receipt_long,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Items Sold',
                            value: '$totalItemsSold',
                            icon: Icons.shopping_bag,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Products',
                            value: '${products.length}',
                            icon: Icons.inventory,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Top Products Section
                    Text(
                      'Top 5 Best Selling Products',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (topProducts.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'No sales data available yet.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      )
                    else
                      ...topProducts.asMap().entries.map((entry) {
                        final index = entry.key;
                        final productEntry = entry.value;
                        final productId = productEntry.key;
                        final productName =
                            productNames[productId] ?? 'Unknown Product';
                        final salesCount = productEntry.value;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getRankColor(index),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              productName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '$salesCount ${salesCount == 1 ? 'item' : 'items'} sold',
                            ),
                            trailing: Icon(
                              Icons.trending_up,
                              color: _getRankColor(index),
                            ),
                          ),
                        );
                      }),

                    const SizedBox(height: 24),

                    // Latest Purchased Orders Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Latest Completed Orders',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (completedOrders.length > 5)
                          TextButton.icon(
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const Text('View All'),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminAllOrdersScreen(),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (latestOrders.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'No completed orders yet.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      )
                    else
                      ...latestOrders.map((order) {
                        final data = order.data() as Map<String, dynamic>;
                        final total = (data['totalPrice'] ?? 0.0) as double;
                        final createdAt = data['createdAt'] as Timestamp?;
                        final orderId = order.id;

                        // Get item count from order data or calculate from items
                        final items = data['items'] as List<dynamic>? ?? [];
                        final itemCount =
                            data['itemCount'] as int? ?? items.length;

                        String formattedDate = 'No date';
                        if (createdAt != null) {
                          formattedDate = DateFormat(
                            'MM/dd/yyyy hh:mm a',
                          ).format(createdAt.toDate());
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                            ),
                            title: Text(
                              'Order #${orderId.substring(0, 8)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(formattedDate),
                                const SizedBox(height: 4),
                                Text(
                                  '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              '₱${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber; // Gold for #1
      case 1:
        return Colors.grey[400]!; // Silver for #2
      case 2:
        return Colors.brown[300]!; // Bronze for #3
      default:
        return Colors.blue;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                Icon(icon, color: color, size: 24),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.clip,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
