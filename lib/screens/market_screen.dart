import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../components/crypto_card.dart';
import 'coin_detail_screen.dart'; // Pastikan import ini ada untuk navigasi chart

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  List<dynamic> cryptoData = [];
  bool isLoading = true;
  String errorMessage = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    fetchCryptoPrices();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) fetchCryptoPrices(isAutoRefresh: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchCryptoPrices({bool isAutoRefresh = false}) async {
    if (!isAutoRefresh && mounted) {
      setState(() { isLoading = true; errorMessage = ''; });
    }

    const url = 'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=bitcoin,ethereum,solana,binancecoin,ripple&order=market_cap_desc&sparkline=false';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() { cryptoData = json.decode(response.body); isLoading = false; });
        }
      } else {
        if (!isAutoRefresh && mounted) {
          setState(() { errorMessage = 'Gagal sinkronisasi data.'; isLoading = false; });
        }
      }
    } catch (e) {
      if (!isAutoRefresh && mounted) {
        setState(() { errorMessage = 'Periksa koneksi internet Anda.'; isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0E13), // Warna background super deep
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom Header Pengganti AppBar Kaku
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Explore', style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
                      SizedBox(height: 4),
                      Text('Crypto Markets', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF14C38E), shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        const Text('Live', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF14C38E))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Konten Utama
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.orangeAccent))
                    : errorMessage.isNotEmpty
                        ? Center(child: Text(errorMessage, style: const TextStyle(color: Colors.red)))
                        : ListView(
                            physics: const BouncingScrollPhysics(),
                            children: [
                              // SECTION 1: Top Highlights (Horizontal Slider Khas Aplikasi Pro)
                              const Text('Hot Assets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 110,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: cryptoData.length > 3 ? 3 : cryptoData.length,
                                  itemBuilder: (context, index) {
                                    final coin = cryptoData[index];
                                    final double change = coin['price_change_percentage_24h']?.toDouble() ?? 0.0;
                                    final double price = coin['current_price']?.toDouble() ?? 0.0;
                                    
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => CoinDetailScreen(
                                              coinId: coin['id'],
                                              coinName: coin['name'],
                                              currentPrice: price,
                                              priceChange: change,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: 140,
                                        margin: const EdgeInsets.only(right: 12),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1E1E24),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Image.network(coin['image'], width: 24, height: 24),
                                                Text(coin['symbol'].toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text('\$${price.toStringAsFixed(price < 1 ? 4 : 2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'monospace')),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${change >= 0 ? '+' : ''}${change.toStringAsFixed(2)}%',
                                                  style: TextStyle(
                                                    color: change >= 0 ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 28),

                              // SECTION 2: All Assets List
                              const Text('All Asset Performance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                              const SizedBox(height: 12),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: cryptoData.length,
                                itemBuilder: (context, index) {
                                  final coin = cryptoData[index];
                                  return CryptoCard(
                                    id: coin['id'],
                                    name: coin['name'],
                                    symbol: coin['symbol'],
                                    imageUrl: coin['image'],
                                    rank: coin['market_cap_rank'] ?? 0,
                                    price: coin['current_price']?.toDouble() ?? 0.0,
                                    change: coin['price_change_percentage_24h']?.toDouble() ?? 0.0,
                                  );
                                },
                              ),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}