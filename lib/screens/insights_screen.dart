import 'package:flutter/material.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0E13),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text('Research', style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            const Text('Market Insights', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            const SizedBox(height: 20),
            _buildNewsCard(
              'On-Chain Metrics',
              'Whale Wallet Accumulation Hints at Major Support Breakout',
              'Data metrik on-chain menunjukkan akumulasi intensif whale Bitcoin di area support utama. Sinyal pasar jangka panjang menguat.',
              '3h ago',
            ),
            _buildNewsCard(
              'Liquidity Supply',
              'Stablecoin State: Exchange Inflow Surges to 3-Month High',
              'Pasokan USDT di jaringan exchange meningkat tajam, mengindikasikan daya beli cadangan para trader bersiap memasuki pasar kembali.',
              '5h ago',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsCard(String tag, String title, String description, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24),
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.orangeAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(tag, style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                  Text(time, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: -0.3)),
              const SizedBox(height: 8),
              Text(description, style: TextStyle(color: Colors.grey[400], fontSize: 13, height: 1.5), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}