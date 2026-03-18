class RateModel {
  final double rate;

  RateModel({required this.rate});

  factory RateModel.fromJson(Map<String, dynamic> json, String toCurrency) {
    return RateModel(
      rate: (json['data'][toCurrency]).toDouble(),
    );
  }
}