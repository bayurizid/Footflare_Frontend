import 'package:flutter/material.dart';
import '../../../../data/services/product_service.dart'; // Sesuaikan arah path folder service kamu jika berbeda
import '../../product_detail/product_detail_page.dart';

class ProductGrid extends StatefulWidget {
  const ProductGrid({super.key});
  @override
  State<ProductGrid> createState() => _ProductGridState();
}

class _ProductGridState extends State<ProductGrid> {
  final ProductService _productService = ProductService();
  late Future<List<dynamic>> _futureProducts;

  @override
  void initState() {
    super.initState();
    // Memulai penarikan data dari API Laravel saat widget pertama kali dimuat
    _futureProducts = _productService.fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<List<dynamic>>(
      future: _futureProducts,
      builder: (context, snapshot) {
        // 1. Kondisi Loading (Menunggu data dari API)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(color: Colors.black),
            ),
          );
        }

        // 2. Kondisi jika ada Error Sistem/Koneksi
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat produk: ${snapshot.error}',
              style: const TextStyle(fontFamily: 'Jost', color: Colors.red),
            ),
          );
        }

        // 3. Kondisi jika data kosong
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Tidak ada produk yang tersedia',
              style: TextStyle(fontFamily: 'Jost'),
            ),
          );
        }

        // 4. Kondisi Sukses (Data dari DB Laravel siap ditampilkan)
        final products = snapshot.data!;

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 24,
            childAspectRatio: 0.58,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];

            // Membuat mapping data lokal tiruan agar tidak merusak halaman detail produkmu yang lama
            final Map<String, dynamic> compatibilityProduct = {
              'id': product['id'],
              'name': product['name'] ?? 'No Name',

              // Tetap String untuk UI
              'price': 'Rp ${product['price']}',

              // Simpan nilai asli untuk kebutuhan lain
              'price_raw': product['price'],

              'isFavorite': false,

              // Sesuaikan dengan kolom database
              'image': product['thumbnail_url'] ?? 'assets/images/kaki-1.png',

              'discount': '${product['discount_percentage'] ?? 0}%',

              'description': product['description'] ?? '',
            };
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProductDetailPage(product: compatibilityProduct),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                compatibilityProduct['image'],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (compatibilityProduct['discount']
                              .toString()
                              .isNotEmpty)
                            Positioned(
                              top: 0,
                              left: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 12,
                                ),
                                decoration: const BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(100),
                                  ),
                                ),
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Text(
                                    compatibilityProduct['discount']
                                        .toString()
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Jost',
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Icon(
                              Icons.favorite_border,
                              color: Colors.grey.shade400,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: Text(
                      compatibilityProduct['name'],
                      style: TextStyle(
                        fontFamily: 'Jost',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          compatibilityProduct['price'],
                          style: TextStyle(
                            fontFamily: 'Jost',
                            fontWeight: FontWeight.bold,
                            fontSize:
                                15, // Disesuaikan sedikit ukurannya agar teks nominal rupiah tidak overflow
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF2A2D3A)
                              : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
