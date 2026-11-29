
const Map<String, String> serviceImages = {
  // BARBER
  'haircut':
  'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=600',
  'beard trim':
  'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=600',
  'shaving':
  'https://images.unsplash.com/photo-1622296089863-eb7fc530daa8?w=600',
  'skin care':
  'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=600',
  'hair wash':
  'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=600',

  // BEAUTY SALON
  'manicure':
  'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=600',
  'hair coloring':
  'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=600',
  'skincare':
  'https://images.unsplash.com/photo-1616394584738-fc6e612e71b9?w=600',
  'pedicure':
  'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?w=600',
  'hair treatment (keratin)':
  'https://images.unsplash.com/photo-1527799820374-dcf8d9d4a388?w=600',
  'makeup':
  'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?w=600',

  // CLINIC
  'general checkup':
  'https://images.unsplash.com/photo-1576091160399-112ba8d25d1f?w=600',
  'dental care':
  'https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=600',
  'dermatology':
  'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=600',
  'eye exam':
  'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=600',
  'pediatrics':
  'https://images.unsplash.com/photo-1516627145497-ae6968895b74?w=600',

  // GYM
  'swimming':
  'https://images.unsplash.com/photo-1530549387789-4c1017266635?w=600',
  'pilates':
  'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=600',
  'yoga':
  'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=600',
  'workout':
  'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600',
  'gym session':
  'https://images.unsplash.com/photo-1571902943202-507ec2618e8f?w=600',
};

String getServiceImage(String serviceName) {
  return serviceImages[serviceName.toLowerCase()] ??
      'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=600';
}
