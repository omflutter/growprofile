class ServiceListModel {
  final String status;
  final String message;
  final List<ServiceDetails> details;

  ServiceListModel({
    required this.status,
    required this.message,
    required this.details,
  });

  factory ServiceListModel.fromJson(Map<String, dynamic> json) {
    var detailsList = json['details'] as List;
    List<ServiceDetails> details =
    detailsList.map((e) => ServiceDetails.fromJson(e)).toList();

    return ServiceListModel(
      status: json['status'],
      message: json['message'],
      details: details,
    );
  }
}

class ServiceDetails {
  final String id;
  final String name;
  final String value;
  final String warning;
  final String serviceId;
  final String coins;
  final String description;
  final String min;

  ServiceDetails({
    required this.id,
    required this.name,
    required this.value,
    required this.warning,
    required this.serviceId,
    required this.coins,
    required this.description,
    required this.min
  });

  factory ServiceDetails.fromJson(Map<String, dynamic> json) {
    return ServiceDetails(
      id: json['id'],
      name: json['name'],
      value: json['value'],
      warning: json['warning'],
      serviceId: json['service_id'],
      coins: json["coins"],
      description: json["service_desc"],
      min: json["min"],
    );
  }
}
