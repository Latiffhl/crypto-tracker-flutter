import 'package:flutter/material.dart';
import '../screens/coin_detail_screen.dart'; // Import halaman detail baru

class CryptoCard extends StatelessWidget {
  final String id; // Ditambahkan id untuk pelacakan API chart
  final String name;
  final String symbol;
  final String imageUrl;
  final int rank;
  final double price;
  final double change;

  const CryptoCard({
    super.key,
    required this.id, // Masuk ke constructor
    required this.name,
    required this.symbol,
    required this.imageUrl,
    required this.rank,
    required this.price,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPositive = change >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            // AKSI INTERAKTIF KETIKA CARD DIKLIK
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CoinDetailScreen(
                    coinId: id,
                    coinName: name,
                    currentPrice: price,
                    priceChange: change,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF26262F),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.network(
                      imageUrl,
                      width: 32,
                      height: 32,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.token_outlined, color: Colors.amber),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: -0.3)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFF26262F), borderRadius: BorderRadius.circular(6)),
                              child: Text('#$rank', style: const TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 6),
                            Text(symbol.toUpperCase(), style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$${price.toStringAsFixed(price < 1 ? 4 : 2)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, fontFamily: 'monospace')),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPositive ? const Color(0xFF14C38E).withOpacity(0.15) : const Color(0xFFFF5DA2).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2), size: 16),
                            Text(
                              '${change.abs().toStringAsFixed(2)}%',
                              style: TextStyle(color: isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}