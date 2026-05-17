import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltycustomer/models/survey.dart';
import 'package:loyaltycustomer/services/survey_service.dart';
// import 'package:loyaltycustomer/utils.dart';

class SurveyPage extends StatefulWidget {
  final String surveyId;
  final String deviceId;

  const SurveyPage({super.key, required this.surveyId, required this.deviceId});

  @override
  State<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends State<SurveyPage> {
  Survey? _survey;
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSurvey();
  }

  Future<void> _loadSurvey() async {
    try {
      final surveys = await SurveyService.fetchSurveys(widget.deviceId);
      if (surveys.isNotEmpty) {
        // As per instruction: "fetch first item of this array and show it on the page"
        setState(() {
          _survey = surveys.first;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "No surveys found for this device.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Failed to load survey: $e";
        _isLoading = false;
      });
    }
  }

  Future<void> _submitSurvey() async {
    if (_rating == 0) return;

    setState(() => _isLoading = true);
    try {
      await SurveyService.respondToSurvey(
        rating: _rating,
        feedback: _feedbackController.text,
        deviceId: widget.deviceId,
        surveyId: _survey?.surveyId ?? widget.surveyId,
      );
      if (mounted) {
        context.go('/survey-submitted');
      }
    } catch (e) {
      setState(() {
        _error = "Failed to submit survey: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hello, Thanks for participating',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600, // semi bold
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 8.0,
                    ),
                    child: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 40,
                    ),
                  ),
                );
              }),
            ),
            const Divider(),
            const SizedBox(height: 10),
            Text(
              _survey?.message ?? '',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: const InputDecoration(
                hintText: 'Add your feedback here...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _rating > 0 ? _submitSurvey : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Submit survey'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
