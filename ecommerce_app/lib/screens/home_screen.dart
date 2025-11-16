// Part 1: Imports
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. ADD THIS IMPORT
import 'package:ecommerce_app/screens/admin_panel_screen.dart'; // 2. ADD THIS
import 'package:ecommerce_app/widgets/product_card.dart'; // 1. ADD THIS IMPORT
import 'package:ecommerce_app/screens/product_detail_screen.dart'; // 1. ADD THIS IMPORT
import 'package:ecommerce_app/screens/cart_screen.dart'; // 2. ADD THIS
import 'package:ecommerce_app/screens/order_history_screen.dart'; // 1. ADD THIS (Module 11)
import 'package:ecommerce_app/screens/profile_screen.dart'; // 1. ADD THIS (Module 13)
import 'package:ecommerce_app/screens/chat_screen.dart'; // 1. ADD THIS (Module 18)
import 'package:ecommerce_app/screens/wishlist_screen.dart'; // 1. ADD THIS (Wishlist)
import 'package:ecommerce_app/screens/notifications_screen.dart';
import 'package:ecommerce_app/screens/my_purchased_screen.dart';

// 3. Change StatelessWidget to StatefulWidget
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  // 4. Create the State class
  State<HomeScreen> createState() => _HomeScreenState();
}
// 5. Rename the main class to _HomeScreenState and extend State
class _HomeScreenState extends State<HomeScreen> {
  // All our logic and UI will go inside this class now
  // ... (The build method will be moved inside here)

  // 1. A state variable to hold the user's role. Default to 'user'.
  String _userRole = 'user';
  // 2. Get the current user from Firebase Auth
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  // 3. Category list and selected category
  final List<String> _categories = [
    'All',
    'Basic School Supplies',
    'Writing Supplies',
    'Paper & Notebooks',
    'Organizational Supplies',
    'Math & Science Supplies',
    'Art Supplies',
  ];
  String _selectedCategory = 'All';
  
  // 4. Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  // 5. Sort by price state
  String? _sortByPrice; // 'low_to_high' or 'high_to_low'
  int _selectedBottomIndex = 0;
  // 3. This function runs ONCE when the screen is first created
  @override
  void initState() {
    super.initState();
    // 4. Call our function to get the role as soon as the screen loads
    _fetchUserRole();
    // 5. Add listener for search - updates immediately as user types
    _searchController.addListener(_onSearchChanged);
  }

  // Builds a Badge-wrapped icon with a count
  Widget _badgeIcon({
    required Widget icon,
    required int count,
  }) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: icon,
    );
  }

  // 5.5. Search change handler - updates search query immediately
  void _onSearchChanged() {
    final newQuery = _searchController.text.trim().toLowerCase();
    if (_searchQuery != newQuery) {
      setState(() {
        _searchQuery = newQuery;
      });
    }
  }

  // Opens a small dialog to enter a search term
  void _openSearchDialog() {
    final TextEditingController tempController =
        TextEditingController(text: _searchController.text);
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Search products'),
          content: TextField(
            controller: tempController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Type product name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                tempController.clear();
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
                Navigator.of(context).pop();
              },
              child: const Text('Clear'),
            ),
            ElevatedButton(
              onPressed: () {
                _searchController.text = tempController.text;
                setState(() {
                  _searchQuery = tempController.text.trim().toLowerCase();
                });
                Navigator.of(context).pop();
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 5. This is our new function to get data from Firestore
  Future<void> _fetchUserRole() async {
    // 6. If no one is logged in, do nothing
    if (_currentUser == null) return;
    try {
      // 7. Go to the 'users' collection, find the document
      //    matching the current user's ID
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();
      
      // 8. If the document exists...
      if (doc.exists && doc.data() != null) {
        // 9. ...call setState() to save the role to our variable
        setState(() {
          _userRole = doc.data()!['role'];
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
      // If there's an error, they'll just keep the 'user' role
    }
  }

  // 6. Function to toggle wishlist (add/remove product) with user feedback
  Future<void> _toggleWishlist(BuildContext context, String productId) async {
    final user = _currentUser;
    if (user == null) return;

    try {
      final wishlistRef = FirebaseFirestore.instance
          .collection('wishlists')
          .doc(user.uid);

      final wishlistDoc = await wishlistRef.get();
      
      if (wishlistDoc.exists) {
        final data = wishlistDoc.data() as Map<String, dynamic>;
        final productIds = List<String>.from(data['productIds'] ?? []);
        
        if (productIds.contains(productId)) {
          // Remove from wishlist
          await wishlistRef.update({
            'productIds': FieldValue.arrayRemove([productId]),
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Removed from wishlist'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        } else {
          // Add to wishlist
          await wishlistRef.update({
            'productIds': FieldValue.arrayUnion([productId]),
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Added to wishlist'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      } else {
        // Create wishlist document
        await wishlistRef.set({
          'productIds': [productId],
          'createdAt': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Added to wishlist'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('Error toggling wishlist: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update wishlist: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 7. Function to update product stock (admin only)
  Future<void> _updateProductStock(BuildContext context, String productId, String productName, int currentStock) async {
    final TextEditingController stockController = TextEditingController(text: currentStock.toString());
    
    final result = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Update Stock: $productName'),
          content: TextField(
            controller: stockController,
            decoration: const InputDecoration(
              labelText: 'Stock Quantity',
              hintText: 'Enter new stock quantity',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(null),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newStock = int.tryParse(stockController.text.trim());
                if (newStock != null && newStock >= 0) {
                  Navigator.of(dialogContext).pop(newStock);
                } else {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid positive number')),
                  );
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    if (result != null && result != currentStock) {
      try {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .update({'stock': result});

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Stock updated to $result')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update stock: $e')),
          );
        }
      }
    }
  }

  // 7.5. Function to delete a product (admin only)
  Future<void> _deleteProduct(BuildContext context, String productId, String productName) async {
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: Text('Are you sure you want to delete "$productName"?\n\nThis action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    // If user confirmed, delete the product
    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('"$productName" deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete product: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: _userRole == 'admin'
          ? null
          : Drawer(
              child: SafeArea(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    DrawerHeader(
                      child: Center(
                        child: Image.asset('assets/images/splash_logo.png', height: 48),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.home_outlined),
                      title: const Text('Home'),
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    ListTile(
                      leading: const Icon(Icons.shopping_cart_outlined),
                      title: const Text('Cart'),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline),
                      title: const Text('Wishlist'),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WishlistScreen()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long),
                      title: const Text('My Orders'),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrderHistoryScreen()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.shopping_bag),
                      title: const Text('My Purchased'),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyPurchasedScreen()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Profile'),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
                      },
                    ),
                  ],
                ),
              ),
            ),
      appBar: AppBar(
        automaticallyImplyLeading: _userRole != 'admin', // hide menu for admins
        title: Image.asset('assets/images/splash_logo.png', height: 32),
        centerTitle: true, // Center logo for users
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: _openSearchDialog,
          ),
          if (_userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Panel',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanelScreen(),
                  ),
                );
              },
            ),
          if (_userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.account_circle),
              tooltip: 'Profile',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ProfileScreen(),
                  ),
                );
              },
            ),
        ],
      ),
      
      // 1. REPLACE THE OLD "body: Center(...)" WITH THIS:
      body: Stack(
        children: [
          // Content layer
          Column(
            children: [
          // 3. Sort by price dropdown (removed for users; not shown)
          const SizedBox(height: 8),
          // 4. Category filter chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    selectedColor: Theme.of(context).colorScheme.primaryContainer,
                    checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                );
              },
            ),
          ),
          // 5. Products grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // 6. This is our query to Firestore
              stream: _selectedCategory == 'All'
                  ? FirebaseFirestore.instance
                      .collection('products')
                      .orderBy('createdAt', descending: true) // Show newest first
                      .snapshots()
                      .handleError((error) {
                        print('HomeScreen Stream Error (All): $error');
                        return error;
                      })
                  : FirebaseFirestore.instance
            .collection('products')
                      .where('category', isEqualTo: _selectedCategory)
                      .orderBy('createdAt', descending: true) // Show newest first
            .snapshots()
            .handleError((error) {
              print('HomeScreen Stream Error (Category): $error');
              return error;
            }),
            
              // 5. The builder runs every time new data arrives from the stream
        builder: (context, snapshot) {
          
                // 6. STATE 1: While data is loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
                // 7. STATE 2: If an error occurs
          if (snapshot.hasError) {
            final error = snapshot.error;
            final errorString = error.toString();
            print('HomeScreen Firestore Error: $error');
            print('Error Type: ${error.runtimeType}');
            
            // Check for common error types
            bool isPermissionError = errorString.contains('permission') || 
                                     errorString.contains('PERMISSION');
            bool isNetworkError = errorString.contains('network') || 
                                 errorString.contains('UNAVAILABLE') ||
                                 errorString.contains('deadline');
            bool isIndexError = errorString.contains('index') || 
                               errorString.contains('INDEX');
            
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isPermissionError ? Icons.lock_outline :
                      isNetworkError ? Icons.wifi_off :
                      isIndexError ? Icons.build_outlined :
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isPermissionError ? 'Permission Denied' :
                      isNetworkError ? 'Network Error' :
                      isIndexError ? 'Missing Index' :
                      'Error Loading Products',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isPermissionError 
                        ? 'Please check your Firestore security rules.\n\nMake sure you have applied the complete rules code.'
                        : isNetworkError
                        ? 'Please check your internet connection and try again.'
                        : isIndexError
                        ? 'A Firestore index is required.\n\nClick the error link in the console to create it, or check the setup documentation.'
                        : '$errorString',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      onPressed: () {
                        // Force rebuild by updating state
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            );
          }

                // 8. STATE 3: If there's no data (or no products)
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            print('HomeScreen: No products found');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      _selectedCategory == 'All'
                          ? 'No products found'
                          : 'No products found in "$_selectedCategory"',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedCategory == 'All'
                          ? 'Add products in the Admin Panel'
                          : 'Try selecting a different category',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

                // 9. STATE 4: We have data!
          // Get the list of product documents from the snapshot
                var products = snapshot.data!.docs;

                // 10. Apply search filter - works immediately as user types any letter
                if (_searchQuery.isNotEmpty) {
                  products = products.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    // Get product name only, convert to lowercase for case-insensitive search
                    final name = (data['name'] ?? '').toString().toLowerCase();
                    
                    // Check if search query appears anywhere in product name (partial matching)
                    // This will match "bag" in "School Bag", "Backpack Bag", "Bag Set", etc.
                    // Case-insensitive and partial matching
                    return name.contains(_searchQuery);
                  }).toList();
                  
                  // If search returns no results, show message
                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No products found',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No products match "${_searchController.text}"',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton.icon(
                            icon: const Icon(Icons.clear),
                            label: const Text('Clear Search'),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }
                }

                // 11. Apply sort by price
                if (_sortByPrice != null) {
                  products.sort((a, b) {
                    final priceA = (a.data() as Map<String, dynamic>)['price'] as double? ?? 0.0;
                    final priceB = (b.data() as Map<String, dynamic>)['price'] as double? ?? 0.0;
                    if (_sortByPrice == 'low_to_high') {
                      return priceA.compareTo(priceB);
                    } else {
                      return priceB.compareTo(priceA);
                    }
                  });
                }

                // 10. Use GridView.builder for a 2-column grid
          return GridView.builder(
            padding: const EdgeInsets.all(10.0),
            
                  // 11. This configures the grid
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 columns
              crossAxisSpacing: 10, // Horizontal space between cards
              mainAxisSpacing: 10, // Vertical space between cards
                    childAspectRatio: 0.7, // Adjusted to make images smaller (was 3/4 = 0.75)
            ),
            
            itemCount: products.length,
            itemBuilder: (context, index) {
                    // 12. Get the data for one product
              final productDoc = products[index];
              final productData = productDoc.data() as Map<String, dynamic>;
                    final productId = productDoc.id;
                    final productName = productData['name'] ?? 'Product';
                    
                    // 13. Return product card with wishlist and delete button for admin
                    return StreamBuilder<DocumentSnapshot>(
                      stream: _currentUser != null
                          ? FirebaseFirestore.instance
                              .collection('wishlists')
                              .doc(_currentUser!.uid)
                              .snapshots()
                          : null,
                      builder: (context, wishlistSnapshot) {
                        bool isWishlisted = false;
                        if (wishlistSnapshot.hasData && wishlistSnapshot.data!.exists) {
                          final data = wishlistSnapshot.data!.data() as Map<String, dynamic>?;
                          final productIds = List<String>.from(data?['productIds'] ?? []);
                          isWishlisted = productIds.contains(productId);
                        }

                        return StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('products')
                              .doc(productId)
                              .snapshots(),
                          builder: (context, productSnapshot) {
                            final currentStock = (productSnapshot.data?.data() as Map<String, dynamic>?)?['stock'] ?? 0;
                            
                            return Stack(
                              children: [
                                ProductCard(
                                  productId: productId,
                                  productName: productData['name'],
                                  price: productData['price'],
                                  imageUrl: (productData['imageUrl'] ?? productData['image_url'] ?? '') as String,
                                  description: (productData['description'] ?? '') as String?,
                                  // Only show wishlist for non-admin users
                                  isWishlisted: _userRole != 'admin' ? isWishlisted : false,
                                  onWishlistToggle: _userRole != 'admin' ? () => _toggleWishlist(context, productId) : null,
                onTap: () {
                                    // Navigate to the new screen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                                          // Pass the data to the new screen
                        productData: productData,
                                          productId: productId,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // 14. Admin buttons (stock update and delete)
                                if (_userRole == 'admin')
                                  Positioned(
                                    top: 4,
                                    left: 4,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Stock update button
                                        Material(
                                          color: Colors.blue,
                                          borderRadius: BorderRadius.circular(20),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(20),
                                            onTap: () => _updateProductStock(
                                              context,
                                              productId,
                                              productName,
                                              currentStock is int ? currentStock : 0,
                                            ),
                                            child: const Padding(
                                              padding: EdgeInsets.all(6.0),
                                              child: Icon(
                                                Icons.inventory_2_outlined,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        // Delete button
                                        Material(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(20),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(20),
                                            onTap: () => _deleteProduct(context, productId, productName),
                                            child: const Padding(
                                              padding: EdgeInsets.all(6.0),
                                              child: Icon(
                                                Icons.delete_outline,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                  );
                },
              );
            },
          );
        },
      ),
          ),
        ],
          ),
        ],
      ),
      
      // 1. --- REPLACE YOUR 'floatingActionButton:' (Module 18) ---
      floatingActionButton: _userRole == 'user' && _currentUser != null
          ? StreamBuilder<DocumentSnapshot>( // 2. A new StreamBuilder
              // 3. Listen to *this user's* chat document
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(_currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                
                // 4. If there's an error (like permission denied on logout), hide FAB
                if (snapshot.hasError) {
                  return const SizedBox.shrink();
                }
                
                int unreadCount = 0;
                // 5. Check if the doc exists and has our count field
                if (snapshot.hasData && snapshot.data!.exists) {
                  // Ensure data is not null before casting
                  final data = snapshot.data!.data();
                  if (data != null) {
                    unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
                  }
                }
       
                // 6. --- THE FIX for "trailing not defined" ---
                //    We wrap the FAB in the Badge widget
                return Badge(
                  // 7. Show the count in the badge
                  label: Text('$unreadCount'),
                  // 8. Only show the badge if the count is > 0
                  isLabelVisible: unreadCount > 0,
                  // 9. The FAB is now the *child* of the Badge
                  child: FloatingActionButton.extended(
                    icon: const Icon(Icons.support_agent),
                    label: const Text('Contact Admin'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            chatRoomId: _currentUser!.uid,
                          ),
                        ),
                      );
                    },
                  ),
                );
                // --- END OF FIX ---
              },
            )
          : null, // 10. If admin or no user, don't show the FAB
      
      // Bottom navigation for users (cart, notifications, wishlist, orders, profile)
      bottomNavigationBar: _userRole != 'admin'
          ? BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedBottomIndex,
              onTap: (index) {
                setState(() {
                  _selectedBottomIndex = index;
                });
                switch (index) {
                  case 0:
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                    break;
                  case 1:
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                    break;
                  case 2:
                    if (_currentUser != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const WishlistScreen(),
                        ),
                      );
                    }
                    break;
                  case 3:
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const OrderHistoryScreen(),
                      ),
                    );
                    break;
                  case 4:
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                    break;
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: _currentUser == null
                      ? const Icon(Icons.shopping_cart_outlined)
                      : StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('userCarts')
                              .doc(_currentUser!.uid)
                              .snapshots(),
                          builder: (context, snapshot) {
                            int count = 0;
                            if (snapshot.hasData && snapshot.data!.exists) {
                              final data = snapshot.data!.data() as Map<String, dynamic>?;
                              final items = (data?['cartItems'] as List<dynamic>?) ?? [];
                              count = items.length;
                            }
                            return _badgeIcon(
                              icon: const Icon(Icons.shopping_cart_outlined),
                              count: count,
                            );
                          },
                        ),
                  label: 'Cart',
                ),
                BottomNavigationBarItem(
                  icon: _currentUser == null
                      ? const Icon(Icons.notifications_outlined)
                      : StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('notifications')
                              .where('userId', isEqualTo: _currentUser!.uid)
                              .where('isRead', isEqualTo: false)
                              .snapshots(),
                          builder: (context, snapshot) {
                            final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                            return _badgeIcon(
                              icon: const Icon(Icons.notifications_outlined),
                              count: count,
                            );
                          },
                        ),
                  label: 'Alerts',
                ),
                BottomNavigationBarItem(
                  icon: _currentUser == null
                      ? const Icon(Icons.favorite_outline)
                      : StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('wishlists')
                              .doc(_currentUser!.uid)
                              .snapshots(),
                          builder: (context, snapshot) {
                            int count = 0;
                            if (snapshot.hasData && snapshot.data!.exists) {
                              final data = snapshot.data!.data() as Map<String, dynamic>?;
                              final ids = (data?['productIds'] as List<dynamic>?) ?? [];
                              count = ids.length;
                            }
                            return _badgeIcon(
                              icon: const Icon(Icons.favorite_outline),
                              count: count,
                            );
                          },
                        ),
                  label: 'Wishlist',
                ),
                BottomNavigationBarItem(
                  icon: _currentUser == null
                      ? const Icon(Icons.receipt_long)
                      : StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('orders')
                              .where('userId', isEqualTo: _currentUser!.uid)
                              .snapshots(),
                          builder: (context, snapshot) {
                            // Count only non-completed orders (matching My Orders screen logic)
                            int count = 0;
                            if (snapshot.hasData) {
                              final allOrders = snapshot.data!.docs;
                              count = allOrders.where((doc) {
                                final orderData = doc.data() as Map<String, dynamic>;
                                final status = (orderData['status'] as String? ?? '').trim();
                                // Exclude completed orders (case-insensitive check)
                                return status.toLowerCase() != 'completed';
                              }).length;
                            }
                            return _badgeIcon(
                              icon: const Icon(Icons.receipt_long),
                              count: count,
                            );
                          },
                        ),
                  label: 'Orders',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            )
          : null,
    );
  }
}