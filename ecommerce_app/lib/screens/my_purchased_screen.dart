import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';

class MyPurchasedScreen extends StatelessWidget {
  const MyPurchasedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Purchased Products'),
      ),
      body: user == null
          ? const Center(child: Text('Please log in to view your purchases.'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('userId', isEqualTo: user.uid)
                  .where('status', isEqualTo: 'Completed')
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
                            'Error Loading Purchases',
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
                        ],
                      ),
                    ),
                  );
                }

                final completedOrders = ordersSnapshot.data?.docs ?? [];
                
                // Sort orders by createdAt in descending order (newest first)
                completedOrders.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aTime = aData['createdAt'] as Timestamp?;
                  final bTime = bData['createdAt'] as Timestamp?;
                  
                  if (aTime == null && bTime == null) return 0;
                  if (aTime == null) return 1;
                  if (bTime == null) return -1;
                  
                  return bTime.compareTo(aTime); // Descending order
                });

                if (completedOrders.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Purchased Products Yet',
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your completed orders will appear here.',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Collect all unique product IDs and track total quantity purchased
                final Set<String> purchasedProductIds = {};
                final Map<String, int> purchasedQuantities = {}; // Track quantity per product
                final Map<String, Map<String, dynamic>> productDataMap = {};

                for (var order in completedOrders) {
                  final orderData = order.data() as Map<String, dynamic>;
                  final items = orderData['items'] as List<dynamic>? ?? [];
                  
                  for (var item in items) {
                    final itemData = item as Map<String, dynamic>;
                    final productId = itemData['id'] as String?;
                    final quantity = (itemData['quantity'] ?? 0) as int;
                    
                    if (productId != null) {
                      purchasedProductIds.add(productId);
                      // Accumulate total quantity purchased for this product
                      purchasedQuantities[productId] = (purchasedQuantities[productId] ?? 0) + quantity;
                      // Store product info from order item (only if not already stored)
                      if (!productDataMap.containsKey(productId)) {
                        productDataMap[productId] = {
                          'id': productId,
                          'name': itemData['name'] ?? 'Unknown Product',
                          'price': itemData['price'] ?? 0.0,
                          'imageUrl': itemData['imageUrl'], // May not be in order item
                        };
                      }
                    }
                  }
                }

                if (purchasedProductIds.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Products Found',
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Fetch product details from products collection
                // Use client-side filtering to avoid Firestore whereIn limit (max 10 items)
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
                        child: Text('Error: ${productsSnapshot.error}'),
                      );
                    }

                    final allProducts = productsSnapshot.data?.docs ?? [];
                    
                    // Filter to only show purchased products
                    final purchasedProducts = allProducts.where((product) {
                      return purchasedProductIds.contains(product.id);
                    }).toList();

                    if (purchasedProducts.isEmpty) {
                      return const Center(
                        child: Text('No products found in your purchases.'),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: purchasedProducts.length,
                      itemBuilder: (context, index) {
                        final product = purchasedProducts[index];
                        final productId = product.id;
                        final data = product.data() as Map<String, dynamic>;

                        return ProductCard(
                          productId: productId,
                          productName: data['name'] ?? 'Unknown',
                          price: (data['price'] ?? 0.0).toDouble(),
                          imageUrl: data['imageUrl'] ?? '',
                          description: (data['description'] ?? '') as String?,
                          purchasedQuantity: purchasedQuantities[productId] ?? 0,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  productId: productId,
                                  productData: data,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}

