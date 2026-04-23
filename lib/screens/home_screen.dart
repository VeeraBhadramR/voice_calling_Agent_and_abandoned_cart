import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voice_calling_agent/controller/cart_controller.dart';
import 'package:voice_calling_agent/services/voice_service.dart';
import 'package:voice_calling_agent/screens/cart_screen.dart';
import '../models/product.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Product> allProducts = [
    Product(
      id: "1",
      name: "Premium Sport Shoes",
      price: 1999,
      imageUrl: "👟",
      description: "Comfortable running shoes with breathable mesh",
      category: "Shoes",
    ),
    Product(
      id: "2",
      name: "Cotton T-Shirt",
      price: 799,
      imageUrl: "👕",
      description: "100% organic cotton, premium quality",
      category: "Clothing",
    ),
    Product(
      id: "3",
      name: "Smart Watch",
      price: 2999,
      imageUrl: "⌚",
      description: "Fitness tracker with heart rate monitor",
      category: "Accessories",
    ),
    Product(
      id: "4",
      name: "Denim Jeans",
      price: 2499,
      imageUrl: "👖",
      description: "Stylish slim fit jeans",
      category: "Clothing",
    ),
    Product(
      id: "5",
      name: "Backpack",
      price: 1599,
      imageUrl: "🎒",
      description: "Waterproof laptop backpack",
      category: "Bags",
    ),
  ];

  String selectedCategory = "All";

  String searchQuery = "";

  List<Product> filteredProducts = [];

  @override
  void initState() {
    super.initState();
    filteredProducts = allProducts;
  }

  void filterProducts() {
    setState(() {
      filteredProducts = allProducts.where((product) {
        final matchesCategory =
            selectedCategory == "All" || product.category == selectedCategory;

        final matchesSearch =
            searchQuery.isEmpty ||
            product.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            product.description.toLowerCase().contains(
              searchQuery.toLowerCase(),
            );

        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  void updateCategory(String category) {
    setState(() {
      selectedCategory = category;
      filterProducts();
    });
  }

  void updateSearch(String query) {
    setState(() {
      searchQuery = query;
      filterProducts();
    });
  }

  void _triggerVoiceReminder(
    BuildContext context,
    CartController controller,
  ) async {
    final voiceService = VoiceService();
    await voiceService.speakCartStatus(
      controller.cart.length,
      controller.totalPrice,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("🔊 Voice reminder playing..."),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        toolbarHeight: 80,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome back!",
              style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
            ),
            Text(
              "Style Store",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<CartController>(
            builder: (context, controller, _) => IconButton(
              icon: Icon(
                Icons.volume_up,
                color: controller.cart.isNotEmpty ? Colors.blue : Colors.grey,
              ),
              onPressed: controller.cart.isNotEmpty
                  ? () => _triggerVoiceReminder(context, controller)
                  : null,
              tooltip: "Cart Reminder",
            ),
          ),
          Consumer<CartController>(
            builder: (context, controller, _) =>
                _buildCartIcon(context, controller),
          ),
          SizedBox(width: 20),
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.grey.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search products...",
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.grey.shade400,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildCategoryChip("All", selectedCategory == "All"),
                        _buildCategoryChip(
                          "Shoes",
                          selectedCategory == "Shoes",
                        ),
                        _buildCategoryChip(
                          "Clothing",
                          selectedCategory == "Clothing",
                        ),
                        _buildCategoryChip(
                          "Accessories",
                          selectedCategory == "Accessories",
                        ),
                        _buildCategoryChip("Bags", selectedCategory == "Bags"),
                      ],
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.all(16),
                sliver: Consumer<CartController>(
                  builder: (context, controller, _) {
                    if (controller.isLoading) {
                      return SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.black,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text("Loading products..."),
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.60,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildProductCard(
                          filteredProducts[index],
                          controller,
                          context,
                        ),
                        childCount: filteredProducts.length,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartIcon(BuildContext context, CartController controller) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.shopping_bag_outlined, color: Colors.black87),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => CartScreen(),
                  transitionsBuilder: (_, a, __, c) =>
                      FadeTransition(opacity: a, child: c),
                ),
              );
            },
          ),
        ),
        if (controller.cart.isNotEmpty)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.red.shade200, blurRadius: 4),
                ],
              ),
              constraints: BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                "${controller.cart.length}",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      margin: EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            updateCategory(label);
          }
        },
        backgroundColor: Colors.white,
        selectedColor: Colors.black,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: StadiumBorder(
          side: isSelected
              ? BorderSide.none
              : BorderSide(color: Colors.grey.shade300),
        ),
        elevation: isSelected ? 2 : 0,
      ),
    );
  }

  Widget _buildProductCard(
    Product product,
    CartController controller,
    BuildContext context,
  ) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 300),
      builder: (context, double value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image/Icon
            Container(
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.grey.shade100, Colors.grey.shade50],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Center(
                child: Text(
                  product.imageUrl ?? "🛍️",
                  style: TextStyle(fontSize: 60),
                ),
              ),
            ),

            // Product Details
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    product.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "₹${product.price}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            "₹${(product.price * 1.2).toInt()}",
                            style: TextStyle(
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                      _buildAddButton(product, controller, context),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(
    Product product,
    CartController controller,
    BuildContext context,
  ) {
    final isInCart = controller.cart.contains(product);

    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            controller.add(product);
            _showAddedSnackbar(context, product);
          },
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isInCart ? Colors.green.shade50 : Colors.black,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isInCart ? Colors.green.shade200 : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isInCart ? Icons.check : Icons.add_shopping_cart,
                  size: 16,
                  color: isInCart ? Colors.green.shade700 : Colors.white,
                ),
                SizedBox(width: 6),
                Text(
                  isInCart ? "Added" : "Add",
                  style: TextStyle(
                    color: isInCart ? Colors.green.shade700 : Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddedSnackbar(BuildContext context, Product product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 20),
            SizedBox(width: 12),
            Expanded(child: Text("${product.name} added to cart")),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.white,
        elevation: 0,
        duration: Duration(seconds: 1),
      ),
    );
  }
}
