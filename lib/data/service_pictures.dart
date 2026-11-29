
class ServicePictures {
  static String getPicture(String businessId, String serviceName) {
    final name = serviceName.toLowerCase().trim();

    if (businessId == 'barber1') {
      switch (name) {
        case 'haircut':
          return 'https://images.unsplash.com/photo-1653875700329-a7c8aca94c95?w=300';

        case 'beard trim':
          return 'https://images.unsplash.com/photo-1599011176306-4a96f1516d4d?w=300';

        case 'shaving':
          return 'https://images.unsplash.com/photo-1761148438883-e34e0289a214?w=300';

        case 'skin care':
        case 'skincare':
          return 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=300';

        case 'hair wash':
          return 'https://images.unsplash.com/photo-1762827990160-9f2d35fb0fd5?w=300';
      }
    }

    if (businessId == 'salon1') {
      switch (name) {
        case 'manicure':
          return 'https://images.unsplash.com/photo-1632345031435-8727f6897d53?w=300';

        case 'haircut':
          return 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=300';

        case 'hair coloring':
          return 'https://images.unsplash.com/photo-1785456411888-c2e842552820?w=300';

        case 'skincare':
        case 'skin care':
          return 'https://images.unsplash.com/photo-1761718210089-ba3bb5ccb54f?w=300';

        case 'pedicure':
          return 'https://images.unsplash.com/photo-1707725238063-0c54fb6963d1?w=300';

        case 'hair treatment (keratin)':
          return 'https://images.unsplash.com/photo-1777988683368-1295e7bd7ba5?w=300';

        case 'makeup':
          return 'https://images.unsplash.com/photo-1560869683-94e483e13bb0?w=300';
      }
    }

    if (businessId == 'gym1') {
      switch (name) {
        case 'swimming':
          return 'https://images.unsplash.com/photo-1721097777541-eb4bdfe6719d?w=300';

        case 'pilates':
          return 'https://images.unsplash.com/photo-1754258167278-4a91a38a4bd9?w=300';

        case 'yoga':
          return 'https://images.unsplash.com/photo-1447452001602-7090c7ab2db3?w=300';

        case 'workout':
          return 'https://images.unsplash.com/photo-1745329532593-53a9ec306787?w=300';

        case 'gym session':
          return 'https://images.unsplash.com/photo-1659331150328-e6c822ae77b2?w=300';
      }
    }

    if (businessId == 'clinic1') {
      switch (name) {
        case 'general checkup':
          return 'https://images.unsplash.com/photo-1666214277767-b8c2a7b4c064?w=300';

        case 'dental care':
          return 'https://images.unsplash.com/photo-1662837625427-970713d74aa6?w=300';

        case 'dermatology':
          return 'https://images.unsplash.com/photo-1676312754401-d97fe43c2c4b?w=300';

        case 'eye exam':
          return 'https://images.unsplash.com/photo-1766310549795-dd0fc75d499f?w=300';

        case 'pediatrics':
          return 'https://images.unsplash.com/photo-1632053002928-1919605ee6f7?w=300';
      }
    }

    return 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=300';
  }
}
