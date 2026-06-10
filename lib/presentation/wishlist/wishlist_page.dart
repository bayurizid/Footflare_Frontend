import 'package:flutter/material.dart';
import 'package:footflare/data/services/wishlist_service.dart';
import 'package:footflare/presentation/wishlist/widgets/wishlist_card.dart';
import 'package:footflare/presentation/search/search_page.dart';
import 'package:footflare/presentation/product_detail/product_detail_page.dart';
import 'package:footflare/presentation/main_screen.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final WishlistService _wishlistService = WishlistService();

  late Future<List<dynamic>> _futureWishlist;

  List<String> categories = [
    "All",
    "Child",
    "Man",
    "Woman",
    "Unisex",
  ];

  String selectedCategory = "All";

  @override
  void initState() {
    super.initState();

    _futureWishlist = _wishlistService.getWishlist();
  }

  void _reloadWishlist() {
    setState(() {
      _futureWishlist = _wishlistService.getWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,

        leading: _buildHeaderIcon(
          Icons.arrow_back_ios_new,
          () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const MainScreen(),
              ),
              (route) => false,
            );
          },
          size: 16,
        ),

        title: Text(
          "Wishlist",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        actions: [
          _buildHeaderIcon(
            Icons.search,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SearchPage(),
                ),
              );
            },
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [
          _buildCategoryBar(isDark, colorScheme),

          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _futureWishlist,

              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                    ),
                  );
                }

                final wishlistItems =
                    snapshot.data ?? [];

                if (wishlistItems.isEmpty) {
                  return const Center(
                    child: Text(
                      "Wishlist kamu kosong",
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),

                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.55,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 20,
                  ),

                  itemCount: wishlistItems.length,

                  itemBuilder: (context, index) {
                    final item =
                        wishlistItems[index];

                    final product =
                        item['product'];

                    return WishlistCard(
                      name:
                          product['name'] ??
                          '',

                      image:
                          product['thumbnail_url'] ??
                          '',

                      price:
                          (product['price'] as num)
                              .toDouble(),

                      discount:
                          (product['discount_percentage'] ??
                                      0) >
                                  0
                              ? "${product['discount_percentage']}% OFF"
                              : "",

                      discountBg: Colors.red,

                      onRemove: () async {
                        await _wishlistService
                            .removeWishlist(
                          product['id'],
                        );

                        _reloadWishlist();
                      },

                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    ProductDetailPage(
                              product: {
                                "id":
                                    product["id"],

                                "name":
                                    product["name"],

                                "price":
                                    "\$${product["price"]}",

                                "image":
                                    product[
                                        "thumbnail_url"],

                                "sale":
                                    "${product["discount_percentage"]}% OFF",
                              },
                            ),
                          ),
                        );
                        _reloadWishlist();
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(
    IconData icon,
    VoidCallback onTap, {
    double size = 20,
  }) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(
                  alpha: 0.1,
                )
              : const Color(
                  0xFFF7F7F7,
                ),
          borderRadius:
              BorderRadius.circular(8),
        ),
        child: IconButton(
          icon: Icon(
            icon,
            color:
                Theme.of(context)
                    .colorScheme
                    .onSurface,
            size: size,
          ),
          onPressed: onTap,
        ),
      ),
    );
  }

  Widget _buildCategoryBar(
    bool isDark,
    ColorScheme colorScheme,
  ) {
    return Container(
      height: 60,
      margin:
          const EdgeInsets.symmetric(
        vertical: 5,
      ),

      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(
          horizontal: 10,
        ),

        itemCount: categories.length,

        itemBuilder: (context, index) {
          bool isSelected =
              selectedCategory ==
                  categories[index];

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory =
                    categories[index];
              });
            },

            child: Container(
              margin:
                  const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 10,
              ),

              padding:
                  const EdgeInsets.symmetric(
                horizontal: 25,
              ),

              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : (isDark
                        ? Colors.white10
                        : const Color(
                            0xFFF2F2F2,
                          )),

                borderRadius:
                    BorderRadius.circular(
                  10,
                ),
              ),

              child: Center(
                child: Text(
                  categories[index],
                  style: TextStyle(
                    color: isSelected
                        ? (isDark
                            ? Colors.black
                            : Colors.white)
                        : colorScheme
                            .onSurface,

                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}