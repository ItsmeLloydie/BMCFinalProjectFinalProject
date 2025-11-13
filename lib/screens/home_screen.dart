import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';
import 'package:ecommerce_app/widgets/notification_icon.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'all'; // 'all', 'coffee', 'hot_coffee', 'iced_coffee', 'tea', 'milk_tea', 'fruit_tea'
  bool _showTeaSubcategories = false;
  bool _showCoffeeSubcategories = false;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
    print('=== HOME SCREEN INITIALIZED ===');
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = doc.data()!['role'];
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
    }
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  // Category filter chips
  Widget _buildCategoryFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Main categories
          Container(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryChip('All', 'all'),
                const SizedBox(width: 8),
                _buildCoffeeCategoryChip(),
                const SizedBox(width: 8),
                _buildTeaCategoryChip(),
              ],
            ),
          ),

          // Coffee subcategories (shown when coffee is selected)
          if (_showCoffeeSubcategories) ...[
            const SizedBox(height: 8),
            Container(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildSubcategoryChip('All Coffee', 'coffee'),
                  const SizedBox(width: 8),
                  _buildSubcategoryChip('Hot Coffee', 'hot_coffee'),
                  const SizedBox(width: 8),
                  _buildSubcategoryChip('Iced Coffee', 'iced_coffee'),
                ],
              ),
            ),
          ],

          // Tea subcategories (shown when tea is selected)
          if (_showTeaSubcategories) ...[
            const SizedBox(height: 8),
            Container(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildSubcategoryChip('All Tea', 'tea'),
                  const SizedBox(width: 8),
                  _buildSubcategoryChip('Milk Tea', 'milk_tea'),
                  const SizedBox(width: 8),
                  _buildSubcategoryChip('Fruit Tea', 'fruit_tea'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String category) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: _selectedCategory == category ? Colors.white : Colors.black87,
        ),
      ),
      selected: _selectedCategory == category,
      backgroundColor: Colors.grey[300],
      selectedColor: const Color(0xFFA09100),
      checkmarkColor: Colors.white,
      onSelected: (bool selected) {
        setState(() {
          _selectedCategory = category;
          _showCoffeeSubcategories = false;
          _showTeaSubcategories = false;
        });
      },
    );
  }

  Widget _buildCoffeeCategoryChip() {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Coffee',
            style: TextStyle(
              color: _selectedCategory == 'coffee' ||
                  _selectedCategory == 'hot_coffee' ||
                  _selectedCategory == 'iced_coffee'
                  ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            _showCoffeeSubcategories ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            size: 20,
            color: _selectedCategory == 'coffee' ||
                _selectedCategory == 'hot_coffee' ||
                _selectedCategory == 'iced_coffee'
                ? Colors.white : Colors.black87,
          ),
        ],
      ),
      selected: _selectedCategory == 'coffee' ||
          _selectedCategory == 'hot_coffee' ||
          _selectedCategory == 'iced_coffee',
      backgroundColor: Colors.grey[300],
      selectedColor: const Color(0xFFA09100),
      checkmarkColor: Colors.white,
      onSelected: (bool selected) {
        setState(() {
          if (selected) {
            _selectedCategory = 'coffee';
            _showCoffeeSubcategories = true;
            _showTeaSubcategories = false;
          } else {
            _selectedCategory = 'all';
            _showCoffeeSubcategories = false;
          }
        });
      },
    );
  }

  Widget _buildTeaCategoryChip() {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tea',
            style: TextStyle(
              color: _selectedCategory == 'tea' ||
                  _selectedCategory == 'milk_tea' ||
                  _selectedCategory == 'fruit_tea'
                  ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            _showTeaSubcategories ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            size: 20,
            color: _selectedCategory == 'tea' ||
                _selectedCategory == 'milk_tea' ||
                _selectedCategory == 'fruit_tea'
                ? Colors.white : Colors.black87,
          ),
        ],
      ),
      selected: _selectedCategory == 'tea' ||
          _selectedCategory == 'milk_tea' ||
          _selectedCategory == 'fruit_tea',
      backgroundColor: Colors.grey[300],
      selectedColor: const Color(0xFFA09100),
      checkmarkColor: Colors.white,
      onSelected: (bool selected) {
        setState(() {
          if (selected) {
            _selectedCategory = 'tea';
            _showTeaSubcategories = true;
            _showCoffeeSubcategories = false;
          } else {
            _selectedCategory = 'all';
            _showTeaSubcategories = false;
          }
        });
      },
    );
  }

  Widget _buildSubcategoryChip(String label, String category) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: _selectedCategory == category ? Colors.white : Colors.black87,
        ),
      ),
      selected: _selectedCategory == category,
      backgroundColor: Colors.grey[200],
      selectedColor: const Color(0xFF8A7B00), // Slightly darker for subcategories
      checkmarkColor: Colors.white,
      onSelected: (bool selected) {
        setState(() {
          _selectedCategory = category;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    print('=== HOME SCREEN BUILD CALLED ===');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0), // Changed to warm off-white background
      appBar: AppBar(
        title: Align(
          alignment: Alignment.centerLeft,
          child: Image.asset(
            'assets/images/playstore.png',
            height: 60,
          ),
        ),
        backgroundColor: const Color(0xFFA09100),
        elevation: 1,
        actions: [
          // Cart Icon - Only show for users
          if (_userRole == 'user')
            Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text(cart.itemCount.toString()),
                  isLabelVisible: cart.itemCount > 0,
                  backgroundColor: Colors.deepOrange,
                  textColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined,
                        color: Colors.white),
                    onPressed: () {
                      print('=== CART BUTTON PRESSED ===');
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

          const NotificationIcon(),

          // Orders Icon - Only show for users
          if (_userRole == 'user')
            IconButton(
              icon: const Icon(Icons.receipt_long, color: Colors.white),
              tooltip: 'My Orders',
              onPressed: () {
                print('=== ORDERS BUTTON PRESSED ===');
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const OrderHistoryScreen(),
                  ),
                );
              },
            ),

          // Admin Panel Icon - Only show for admins
          if (_userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
              tooltip: 'Admin Panel',
              onPressed: () {
                print('=== ADMIN PANEL BUTTON PRESSED ===');
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanelScreen(),
                  ),
                );
              },
            ),

          // Profile Icon - Show for both users and admins
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            tooltip: 'Profile',
            onPressed: () {
              print('=== PROFILE BUTTON PRESSED ===');
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F5F0), // Warm off-white
              Color(0xFFF1ECE0), // Slightly warmer tone
            ],
          ),
        ),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.clear, color: Colors.grey[600]),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
            ),

            // Category Filter
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _buildCategoryFilter(),
            ),

            // Products Grid
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  print('=== STREAM BUILDER CALLED ===');
                  print('Connection state: ${snapshot.connectionState}');
                  print('Has data: ${snapshot.hasData}');
                  print('Has error: ${snapshot.hasError}');

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    print('=== STREAM: WAITING FOR DATA ===');
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFA09100)),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    print('=== STREAM: ERROR ===');
                    print('Error: ${snapshot.error}');
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Something went wrong',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please try again later',
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    print('=== STREAM: NO DATA ===');
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'No products found',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add some products in the Admin Panel',
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    );
                  }

                  final products = snapshot.data!.docs;
                  print('=== STREAM: DATA RECEIVED ===');
                  print('Number of products: ${products.length}');

                  // Filter products based on search query AND category
                  final filteredProducts = products.where((doc) {
                    final productData = doc.data() as Map<String, dynamic>;
                    final productName = productData['name']?.toString().toLowerCase() ?? '';
                    final productCategory = productData['category']?.toString().toLowerCase() ?? '';

                    // Search filter
                    final matchesSearch = _searchQuery.isEmpty ||
                        productName.contains(_searchQuery);

                    // Category filter
                    bool matchesCategory;
                    if (_selectedCategory == 'all') {
                      matchesCategory = true;
                    } else if (_selectedCategory == 'coffee') {
                      // Show all coffee products (both hot_coffee and iced_coffee)
                      matchesCategory = productCategory == 'hot_coffee' ||
                          productCategory == 'iced_coffee' ||
                          productCategory == 'coffee';
                    } else if (_selectedCategory == 'tea') {
                      // Show all tea products (both milk_tea and fruit_tea)
                      matchesCategory = productCategory == 'milk_tea' ||
                          productCategory == 'fruit_tea' ||
                          productCategory == 'tea';
                    } else {
                      matchesCategory = productCategory == _selectedCategory;
                    }

                    return matchesSearch && matchesCategory;
                  }).toList();

                  print('Filtered products: ${filteredProducts.length}');
                  print('Selected category: $_selectedCategory');

                  if (filteredProducts.isEmpty) {
                    print('=== NO PRODUCTS AFTER FILTERING ===');
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'No products found',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try different search terms or category',
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final productDoc = filteredProducts[index];
                        final productData = productDoc.data() as Map<String, dynamic>;

                        // SAFE DATA EXTRACTION WITH TYPE CONVERSION
                        final String productName = productData['name']?.toString() ?? 'Unnamed Product';
                        final dynamic priceData = productData['price'];
                        final double price = (priceData is num) ? priceData.toDouble() : 0.0;
                        final String imageUrl = productData['imageUrl']?.toString() ?? '';
                        final String category = productData['category']?.toString() ?? '';

                        print('=== BUILDING PRODUCT CARD $index ===');
                        print('Product: $productName');
                        print('Category: $category');
                        print('Price: $price (original: $priceData)');
                        print('Image URL: $imageUrl');
                        print('Product ID: ${productDoc.id}');

                        return ProductCard(
                          productName: productName,
                          price: price, // Now passing the converted double
                          imageUrl: imageUrl,
                          onTap: () {
                            print('=== PRODUCT CARD TAPPED ===');
                            print('Product: $productName');
                            print('ID: ${productDoc.id}');
                            print('Price: $price');
                            print('Category: $category');
                            print('User Role: $_userRole');

                            // PREVENT ADMIN FROM ACCESSING PRODUCT DETAILS
                            if (_userRole == 'admin') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Admin cannot purchase products'),
                                  backgroundColor: Colors.orange,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              return;
                            }

                            // Only allow users to view product details
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  productData: productData,
                                  productId: productDoc.id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _userRole == 'user'
          ? StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('chats').doc(_currentUser!.uid).snapshots(),
        builder: (context, snapshot) {
          int unreadCount = 0;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data();
            if (data != null) {
              unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
            }
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Badge(
              label: Text('$unreadCount'),
              isLabelVisible: unreadCount > 0,
              backgroundColor: Colors.red,
              textColor: Colors.white,
              child: FloatingActionButton.extended(
                icon: const Icon(Icons.support_agent, color: Colors.white),
                label: const Text(
                  'contact admin',
                  style: TextStyle(color: Colors.white),
                ),
                backgroundColor: const Color(0xFFA09100),
                elevation: 4,
                onPressed: () {
                  print('=== CONTACT ADMIN BUTTON PRESSED ===');
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        chatRoomId: _currentUser!.uid,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      )
          : null,
    );
  }
}