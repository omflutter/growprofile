class ServiceRequestModel {
  final int status;
  final String message;
  final ServiceRequestDetails details;

  ServiceRequestModel({
    required this.status,
    required this.message,
    required this.details,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    // Try to convert status to int safely
    int status;
    if (json['status'] is int) {
      status = json['status'];
    } else if (json['status'] is String) {
      status = int.tryParse(json['status']) ?? 0;
    } else {
      status = 0;
    }

    return ServiceRequestModel(
      status: status,
      message: json['message']?.toString() ?? '',
      details: ServiceRequestDetails.fromJson(
          (json['details'] as Map<String, dynamic>?) ?? {}),
    );
  }
}

class ServiceRequestDetails {
  final int order;

  ServiceRequestDetails({
    required this.order,
  });

  factory ServiceRequestDetails.fromJson(Map<String, dynamic> json) {
    int order;
    if (json['order'] is int) {
      order = json['order'];
    } else if (json['order'] is String) {
      order = int.tryParse(json['order']) ?? 0;
    } else {
      order = 0;
    }

    return ServiceRequestDetails(
      order: order,
    );
  }
}
