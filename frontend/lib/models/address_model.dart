class AddressModel {
  final String id;
  final String label; // Home, Work, Other
  final String fullAddress;
  final String? landmark;
  final String city;
  final String pincode;

  AddressModel({
    required this.id,
    required this.label,
    required this.fullAddress,
    this.landmark,
    required this.city,
    required this.pincode,
  });

  AddressModel copyWith({
    String? id,
    String? label,
    String? fullAddress,
    String? landmark,
    String? city,
    String? pincode,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
    );
  }
}
