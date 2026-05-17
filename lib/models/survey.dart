class Survey {
  final String surveyId;
  final String loyaltyProgramId;
  final String name;
  final String message;
  final String status;

  Survey({
    required this.surveyId,
    required this.loyaltyProgramId,
    required this.name,
    required this.message,
    required this.status,
  });

  factory Survey.fromJson(Map<String, dynamic> json) {
    return Survey(
      surveyId: (json['survey_id'] ?? '').toString(),
      loyaltyProgramId: (json['loyalty_program_id'] ?? '').toString(),
      name: json['name'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
