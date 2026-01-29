
class CreditListModel {
  CreditListModel({
    required this.status,
    required this.message,
    required this.details,
  });

  final String status;
  final String message;
  final List<CreditListDetails> details;

  factory CreditListModel.fromJson(Map<String, dynamic> json) => CreditListModel(
    status: json["status"],
    message: json["message"],
    details: List<CreditListDetails>.from(json["details"].map((x) => CreditListDetails.fromJson(x))),
  );


}

class CreditListDetails {
  CreditListDetails({
    required this.id,
    required this.credits,
    required this.ogPrice,
    required this.price,
    required this.discount,
  });

  final String id;
  final String credits;
  final String ogPrice;
  final String price;
  final String discount;

  factory CreditListDetails.fromJson(Map<String, dynamic> json) => CreditListDetails(
    id: json["id"],
    credits: json["credits"],
    ogPrice: json["og_price"],
    price: json["price"],
    discount: json["discount"],
  );
}
