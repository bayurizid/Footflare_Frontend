import 'package:flutter/material.dart';
import 'widgets/cart_item_card.dart';
import 'checkout_screen.dart';
import 'package:footflare/presentation/main_screen.dart';
import 'package:footflare/data/services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();
  late Future<List<dynamic>> _futureCart;

  @override
  void initState() {
    super.initState();
    _futureCart = _cartService.getCart();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1E1F28) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1F28) : Colors.white,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 52,
        leading: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            margin: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2D3A) : const Color(0xFFF3F3F3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MainScreen(initialIndex: 0),
                  ),
                  (route) => false,
                );
              },
              style: ButtonStyle(
                overlayColor: WidgetStateProperty.all(Colors.transparent),
                splashFactory: NoSplash.splashFactory,
              ),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: isDark ? Colors.white : Colors.black,
                size: 18,
              ),
            ),
          ),
        ),
        title: Text(
          "My Cart",
          style: TextStyle(
            fontFamily: 'Jost',
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
              width: 36,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2D3A) : const Color(0xFFF3F3F3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                onPressed: () {},
                style: ButtonStyle(
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  splashFactory: NoSplash.splashFactory,
                ),
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.location_on_outlined,
                  color: isDark ? Colors.white : Colors.black,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureCart,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
            );
          }

          final cartItems = snapshot.data ?? [];

          if (cartItems.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(fontFamily: 'Jost', fontSize: 16),
              ),
            );
          }

          // Menghitung subtotal secara dinamis dari data API
          int subtotal = cartItems.fold(
            0,
            (sum, item) {
              final price = item['product']['price'] ?? 0;
              final qty = item['quantity'] ?? 0;
              return sum + (price * qty as int);
            },
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily: 'Jost',
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 20,
                        ),
                        children: [
                          const TextSpan(text: "Subtotal "),
                          TextSpan(
                            text: "\$$subtotal",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 24,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Your order is eligible for free Delivery",
                          style: TextStyle(
                            fontFamily: 'Jost',
                            color: Colors.green,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];

                    return CartItemCard(
                      key: ValueKey(item['id']), // Menggunakan ID unik dari database
                      name: item['product']['name'],
                      price: "\$${item['product']['price']}",
                      imagePath: item['product']['thumbnail_url'],
                      quantity: item['quantity'],
                      onAdd: () async {
                        final success = await _cartService.updateQuantity(
                          cartId: item['id'],
                          quantity: item['quantity'] + 1,
                        );

                        if (success) {
                          setState(() {
                            _futureCart = _cartService.getCart();
                          });
                        }
                      },

                      onRemove: () async {
                        if (item['quantity'] <= 1) return;

                        final success = await _cartService.updateQuantity(
                          cartId: item['id'],
                          quantity: item['quantity'] - 1,
                        );

                        if (success) {
                          setState(() {
                            _futureCart = _cartService.getCart();
                          });
                        }
                      },

                      onDelete: () async {
                        final success = await _cartService.deleteCartItem(item['id']);
                        if (success) {
                          setState(() {
                            _futureCart = _cartService.getCart();
                          });
                        }
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(
                          items: cartItems.map<Map<String, dynamic>>((item) {
                            return {
                              'name': item['product']['name'],
                              'price': item['product']['price'],
                              'qty': item['quantity'],
                              'discount_percentage':
                                  item['product']['discount_percentage'] ?? 0,
                            };
                          }).toList(),
                        ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white : Colors.black,
                      minimumSize: const Size(double.infinity, 60),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledMouseCursor: SystemMouseCursors.click,
                    ).copyWith(
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                    ),
                    child: Text(
                      "Proceed to Buy (${cartItems.length} Items)",
                      style: TextStyle(
                        fontFamily: 'Jost',
                        color: isDark ? Colors.black : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}