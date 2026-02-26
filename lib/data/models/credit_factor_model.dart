class CreditFactor {
  final String name;
  final String status;
  final String value;
  final String description;

  const CreditFactor({
    required this.name,
    required this.status,
    required this.value,
    required this.description,
  });

  factory CreditFactor.fromJson(Map<String, dynamic> json) {
    return CreditFactor(
      name: json['name'] as String,
      status: json['status'] as String,
      value: json['value'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'status': status,
    'value': value,
    'description': description,
  };
}
