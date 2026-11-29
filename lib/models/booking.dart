class Booking {
  final int? id;
  final int customerId;
  final String businessId;
  final int serviceId;
  final String date; // YYYY-MM-DD
  final String time; // HH:mm
  final String status;
  final int? bookedPrice;
  final int? bookedDuration;

  Booking({this.id, required this.customerId, required this.businessId,
    required this.serviceId, required this.date, required this.time,
    this.status = 'pending', this.bookedPrice, this.bookedDuration});

  Map<String, dynamic> toMap() => {
    'id': id, 'customer_id': customerId, 'business_id': businessId,
    'service_id': serviceId, 'date': date, 'time': time,
    'status': status, 'booked_price': bookedPrice, 'booked_duration': bookedDuration,
  };

  factory Booking.fromMap(Map<String, dynamic> map) => Booking(
    id: map['id'] as int?, customerId: map['customer_id'] as int,
    businessId: map['business_id'] as String,
    serviceId: map['service_id'] as int, date: map['date'] as String,
    time: map['time'] as String, status: map['status'] as String,
    bookedPrice: map['booked_price'] as int?,
    bookedDuration: map['booked_duration'] as int?,
  );
}
