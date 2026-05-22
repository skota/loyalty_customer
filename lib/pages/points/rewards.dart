import 'package:flutter/material.dart';
import 'package:loyaltycustomer/services/api_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

class RewardsPage extends StatefulWidget {
  final String deviceId;
  final ApiService? apiService;

  const RewardsPage({super.key, required this.deviceId, this.apiService});

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  late Future<List<dynamic>> _futureRewards;
  late final ApiService _apiService;
  final Set<int> _expanded = {}; // store reward ids with QR visible

  Future<List<dynamic>> _fetchRewards() async {
    final response = await _apiService.get(
      '/api/v1/rewards/${widget.deviceId}',
    );
    if (response is List) {
      return response;
    }

    return const [];
  }

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ApiService();
    _futureRewards = _fetchRewards();
  }

  void _toggleQr(int id) {
    setState(() {
      if (_expanded.contains(id)) {
        _expanded.remove(id);
      } else {
        _expanded.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rewards")),
      body: FutureBuilder<List<dynamic>>(
        future: _futureRewards,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final rewards = snapshot.data ?? [];
          if (rewards.isEmpty) {
            return const Center(child: Text("no rewards"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: rewards.length,
            itemBuilder: (context, idx) {
              final r = rewards[idx];
              final id = r["id"] as int;
              final showQr = _expanded.contains(id);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // row 1: name + points
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            r["name"] ?? "",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "${r["points_required"]} pts",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // row 2: description
                      Text(r["description"] ?? ""),

                      const SizedBox(height: 12),

                      // row 3: button
                      ElevatedButton(
                        onPressed: () => _toggleQr(id),
                        child: Text(showQr ? "Hide QR" : "Show QR"),
                      ),

                      // row 4: QR placeholder

                      // TODO: data should be device_id+reward_id
                      if (showQr) ...[
                        const SizedBox(height: 12),
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(24),
                          child: QrImageView(
                            data:
                                "${widget.deviceId}+${r["id"]}", // encode anything needed
                            version: QrVersions.auto,
                            size: 350,
                            gapless: false,
                            padding: EdgeInsets.all(16),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
