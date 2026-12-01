class Client {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? document;
  final String? address;

  Client({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.document,
    this.address,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      document: json['document'] as String?,
      address: json['address'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'document': document,
    'address': address,
  };
}

class MaterialItem {
  final int id;
  final String name;
  final String unit;
  final double defaultUnitPrice;
  final String? category;
  final String? supplier;

  MaterialItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.defaultUnitPrice,
    this.category,
    this.supplier,
  });

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      id: json['id'] as int,
      name: json['name'] as String,
      unit: json['unit'] as String,
      defaultUnitPrice: (json['defaultUnitPrice'] as num).toDouble(),
      category: json['category'] as String?,
      supplier: json['supplier'] as String?,
    );
  }
}

class QuoteSummary {
  final int id;
  final String code;
  final String status;
  final double totalAmount;
  final String clientName;
  final String? clientPhone;
  final String? clientAddress;
  final String? createdAt;
  final double? estimatedMargin;

  QuoteSummary({
    required this.id,
    required this.code,
    required this.status,
    required this.totalAmount,
    required this.clientName,
    this.clientPhone,
    this.clientAddress,
    this.createdAt,
    this.estimatedMargin,
  });

  factory QuoteSummary.fromJson(Map<String, dynamic> json) {
    return QuoteSummary(
      id: json['id'] as int,
      code: json['code'] as String? ?? 'ORC-${json['id']}',
      status: json['status'] as String? ?? 'DRAFT',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      clientName: json['clientName'] as String? ?? 'Cliente',
      clientPhone: json['clientPhone'] as String?,
      clientAddress: json['clientAddress'] as String?,
      createdAt: json['createdAt'] as String?,
      estimatedMargin: (json['estimatedMargin'] as num?)?.toDouble(),
    );
  }
}

class UserProfile {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? companyName;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.companyName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      companyName: json['companyName'] as String?,
    );
  }
}
