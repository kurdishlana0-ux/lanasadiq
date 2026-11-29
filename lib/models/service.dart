class Service {
  final int? id;
  final String businessId;
  final String name;
  final int price;
  final int duration; // minutes

  Service({this.id, required this.businessId, required this.name,
    required this.price, required this.duration});

  Map<String, dynamic> toMap() => {
    'id': id, 'business_id': businessId, 'name': name,
    'price': price, 'duration': duration,
  };

  factory Service.fromMap(Map<String, dynamic> map) => Service(
    id: map['id'] as int?, businessId: map['business_id'] as String,
    name: map['name'] as String, price: map['price'] as int,
    duration: map['duration'] as int,
  );
}
