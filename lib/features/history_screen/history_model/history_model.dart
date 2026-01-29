


class History {
  final String status;
  final String message;
  final List<Detail>? details;

  History({
    required this.status,
    required this.message,
    this.details,
  });

  factory History.fromJson(Map<String, dynamic> json) {
    return History(
      status: json['status'] as String,
      message: json['message'] as String,
      details: (json['details'] as List<dynamic>?)
          ?.map((detailJson) => Detail.fromJson(detailJson as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'details': details?.map((detail) => detail.toJson()).toList(),
    };
  }
}

class Detail {
  final String id;
  final String userId;
  final String serviceCode;
  final String serviceId;
  final String link;
  final String target;
  final String orderNo;
  final String createdAt;
  final String updatedAt;
  final String name;
  final String status;
  final String totalCharges;

  Detail({
    required this.id,
    required this.userId,
    required this.serviceCode,
    required this.serviceId,
    required this.link,
    required this.target,
    required this.orderNo,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.status,
    required this.totalCharges,
  });

  factory Detail.fromJson(Map<String, dynamic> json) {
    return Detail(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      serviceCode: json['service_code'] as String,
      serviceId: json['service_id'] as String,
      link: json['link'] as String,
      target: json['target'] as String,
      orderNo: json['order_no'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      totalCharges: json['total_charges'] as String
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'service_code': serviceCode,
      'service_id': serviceId,
      'link': link,
      'target': target,
      'order_no': orderNo,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'name': name,
    };
  }
}
