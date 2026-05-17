import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// import 'package:loyaltycustomer/pages/home/home_page.dart';
// import 'package:loyaltycustomer/utils.dart';
import 'package:loyaltycustomer/services/api_service.dart';
import 'package:loyaltycustomer/services/loyalty_program_service.dart';

class ResultsPage extends StatefulWidget {
  final String loyaltyProgramId;
  final String deviceId;
  final ApiService? apiService;

  const ResultsPage({
    super.key,
    required this.loyaltyProgramId,
    required this.deviceId,
    this.apiService,
  });

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  bool _isLoadingJoin = false;
  late final LoyaltyProgramService _loyaltyService;

  @override
  void initState() {
    super.initState();
    final apiService = widget.apiService ?? ApiService();
    _loyaltyService = LoyaltyProgramService(apiService);
  }

  Future<void> _joinRewards() async {
    setState(() {
      _isLoadingJoin = true;
    });

    debugPrint(
      'Joining rewards for loyaltyProgramId: ${widget.loyaltyProgramId}, deviceId: ${widget.deviceId}',
    );

    try {
      await _loyaltyService.joinProgram(
        widget.deviceId,
        widget.loyaltyProgramId,
      );

      if (!mounted) return;

      //await setOnboarded();
      _showSnackBar('Success! You have joined the program.', Colors.green);

      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error joining rewards: $e');
      _showSnackBar('Failed to join the rewards program.', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingJoin = false;
        });
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Program Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.card_giftcard, size: 80, color: Colors.blue),
            const SizedBox(height: 24),
            const Text(
              'Join Loyalty Program',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You are about to join the program ID: ${widget.loyaltyProgramId}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoadingJoin ? null : _joinRewards,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: _isLoadingJoin
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      )
                    : const Text(
                        'Confirm & Join',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
