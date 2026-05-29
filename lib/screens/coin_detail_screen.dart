import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

class CoinDetailScreen extends StatefulWidget {
  final String coinId;
  final String coinName;
  final double currentPrice;
  final double priceChange;

  const CoinDetailScreen({
    super.key,
    required this.coinId,
    required this.coinName,
    required this.currentPrice,
    required this.priceChange,
  });

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  List<FlSpot> chartData = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchChartData();
  }

  Future<void> fetchChartData() async {
    // Mengambil data pasar historis 7 hari terakhir dari CoinGecko
    final url = 'https://api.coingecko.com/api/v3/coins/${widget.coinId}/market_chart?vs_currency=usd&days=7&interval=daily';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> prices = data['prices'];

        List<FlSpot> spots = [];
        for (int i = 0; i < prices.length; i++) {
          // prices[i][0] adalah timestamp, prices[i][1] adalah harga
          double price = prices[i][1].toDouble();
          spots.add(FlSpot(i.toDouble(), price));
        }

        if (mounted) {
          setState(() {
            chartData = spots;
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            errorMessage = 'Gagal memuat grafik harga.';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Koneksi bermasalah.';
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPositive = widget.priceChange >= 0;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0E13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.coinName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.orangeAccent))
            : errorMessage.isNotEmpty
                ? Center(child: Text(errorMessage, style: const TextStyle(color: Colors.red)))
                : Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Informasi Harga Atas
                        Text(
                          '\$${widget.currentPrice.toStringAsFixed(widget.currentPrice < 1 ? 4 : 2)}',
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                              color: isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2),
                            ),
                            Text(
                              '${widget.priceChange.toStringAsFixed(2)}% (7d)',
                              style: TextStyle(
                                color: isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        
                        // AREA LIVE CHART PREMIUM
                        const Text('Price History (Past 7 Days)', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.only(right: 16, top: 16),
                            child: LineChart(
                              LineChartData(
                                gridData: const FlGridData(show: false), // Sembunyikan garis kotak latar belakang agar minimalis
                                titlesData: const FlTitlesData(show: false), // Sembunyikan angka koordinat kaku bawaan
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: chartData,
                                    isCurved: true, // Membuat garis melengkung smooth (bukan patah-patah)
                                    color: isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2),
                                    barWidth: 4,
                                    isStrokeCapRound: true,
                                    dotData: const FlDotData(show: false), // Sembunyikan titik-titik koordinat lingkaran kecil
                                    belowBarData: BarAreaData(
                                      show: true,
                                      // Efek gradient di bawah garis chart
                                      gradient: LinearGradient(
                                        colors: [
                                          (isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2)).withOpacity(0.2),
                                          (isPositive ? const Color(0xFF14C38E) : const Color(0xFFFF5DA2)).withOpacity(0.0),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
      ),
    );
  }
}