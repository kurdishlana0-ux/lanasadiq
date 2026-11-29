class AppUser {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String role; // 'customer' or 'owner'
  final String? businessId;

  AppUser({this.id, required this.name, required this.email,
    required this.password, required this.role, this.businessId});

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'email': email, 'password': password,
    'role': role, 'business_id': businessId,
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'] as int?, name: map['name'] as String,
    email: map['email'] as String, password: map['password'] as String,
    role: map['role'] as String, businessId: map['business_id'] as String?,
  );

  bool get isCustomer => role == 'customer';
  bool get isOwner => role == 'owner';
}
