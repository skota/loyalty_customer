import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loyaltycustomer/models/purchase.dart';
import 'package:loyaltycustomer/services/api_service.dart';
import 'package:loyaltycustomer/services/purchase_service.dart';

// [MODIFIED] PurchasesPage refactored to use PurchaseService and central Purchase model.
// Removed local Purchase class to keep the code DRY.

class PurchasesPage extends StatefulWidget {
  final String deviceId;
  final ApiService? apiService;
  const PurchasesPage({super.key, required this.deviceId, this.apiService});

  @override
  State<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends State<PurchasesPage> {
  late Future<List<Purchase>> _futurePurchases;
  late final PurchaseService _purchaseService;

  @override
  void initState() {
    super.initState();
    final apiService = widget.apiService ?? ApiService();
    _purchaseService = PurchaseService(apiService);
    _futurePurchases = _purchaseService.fetchPurchases(widget.deviceId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Purchases')),
      body: FutureBuilder<List<Purchase>>(
        future: _futurePurchases,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No purchases',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          } else {
            final List<Purchase> purchases = snapshot.data!;
            return ListView.separated(
              itemCount: purchases.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final purchase = purchases[index];
                return PurchaseRow(purchase: purchase);
              },
            );
          }
        },
      ),
    );
  }
}

class PurchaseRow extends StatelessWidget {
  final Purchase purchase;

  const PurchaseRow({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('MMM d, yyyy @ HH:mm');
    final String formattedDate = formatter.format(
      purchase.datePurchased.toLocal(),
    );

    final NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$',
    );
    final String formattedAmount = currencyFormatter.format(purchase.amount);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  purchase.businessName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                formattedAmount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                formattedDate,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${purchase.pointsEarned} Points',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
