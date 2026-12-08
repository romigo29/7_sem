class AppUser {
  final String uid;
  final String name;
  final String role;

  const AppUser(this.uid, this.name, this.role);

  factory AppUser.fromFirestore(String uid, Map<String, dynamic> data) =>
      AppUser(
        uid,
        data['name'] as String? ?? data['email'] as String? ?? 'User',
        data['role'] as String? ?? 'user',
      );
}

class Course {
  final int id;
  final String title;
  final String imagePath;
  final double price;
  final String description;
  final int discount;
  final double rating;
  final int reviews;
  final String start;
  final int daysLeft;
  final int places;
  final int lessons;
  final int projects;
  final String format;
  final String pace;

  const Course({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.price,
    required this.description,
    this.discount = 0,
    this.rating = 4.8,
    this.reviews = 128,
    this.start = 'Feb 10, 5:00 PM',
    this.daysLeft = 16,
    this.places = 59,
    this.lessons = 48,
    this.projects = 12,
    this.format = '100% Online',
    this.pace = 'Self-paced learning',
  });

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  factory Course.fromFirestore(String documentId, Map<String, dynamic> data) =>
      Course(
        id: int.parse(documentId),
        title: data['title'] as String,
        imagePath: data['imagePath'] as String,
        price: (data['price'] as num).toDouble(),
        description: data['description'] as String,
        discount: (data['discount'] as num?)?.toInt() ?? 0,
        rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
        reviews: (data['reviews'] as num?)?.toInt() ?? 0,
        start: data['start'] as String? ?? '',
        daysLeft: (data['daysLeft'] as num?)?.toInt() ?? 0,
        places: (data['places'] as num?)?.toInt() ?? 0,
        lessons: (data['lessons'] as num?)?.toInt() ?? 0,
        projects: (data['projects'] as num?)?.toInt() ?? 0,
        format: data['format'] as String? ?? '100% Online',
        pace: data['pace'] as String? ?? 'Self-paced learning',
      );

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'title': title,
    'imagePath': imagePath,
    'price': price,
    'description': description,
    'discount': discount,
    'rating': rating,
    'reviews': reviews,
    'start': start,
    'daysLeft': daysLeft,
    'places': places,
    'lessons': lessons,
    'projects': projects,
    'format': format,
    'pace': pace,
  };
}
