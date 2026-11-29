class SampleBusinesses {
  static const List<Map<String, String>> businesses = [
    {
      'id': 'barber1',
      'name': 'Classic Barber',
      'category': 'Barber',
      'location': 'Duhok',
      'description': 'Haircuts, beard grooming, shaving, and skin care for men.',
      'image': 'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=900',
    },
    {
      'id': 'clinic1',
      'name': 'Care Medical Clinic',
      'category': 'Clinic',
      'location': 'Duhok',
      'description': 'Book a medical consultation at a convenient time.',
      'image': 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1f?w=900',
    },
    {
      'id': 'salon1',
      'name': 'Beauty Salon',
      'category': 'Salon',
      'location': 'Duhok',
      'description': 'Hair, makeup, nails, and skincare for women.',
      'image': 'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=900',
    },
    {
      'id': 'gym1',
      'name': 'Fit Zone Gym',
      'category': 'Gym',
      'location': 'Duhok',
      'description': 'Book swimming, Pilates, yoga, workout, and gym sessions.',
      'image': 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=900',
    },
  ];

  static Map<String, String>? getBusinessById(String id) {
    for (final business in businesses) {
      if (business['id'] == id) return business;
    }
    return null;
  }
}