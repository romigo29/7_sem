class Course {
  final String title;
  final double price;
  final String description;
  final double rating;
  final int discountPercent;
  final List<String> images;

  const Course({
    required this.title,
    required this.price,
    required this.description,
    required this.rating,
    required this.images,
    this.discountPercent = 0,
  });

  String get imagePath => images.first;

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}

const graphicCourse = Course(
  title: 'Graphic Essentials',
  price: 89.99,
  description:
      'Learn the foundations of graphic design: composition, color, '
      'typography and visual hierarchy. Practice with creative projects '
      'and build expressive layouts for digital and printed media.',
  rating: 4.7,
  images: [
    'assets/images/graphic_design.jpg',
    'assets/images/creative_design.jpg',
    'assets/images/workspace.jpg',
  ],
);

const creativeCourse = Course(
  title: 'Creative Portfolio',
  price: 79.99,
  description:
      'Create a portfolio that showcases your creative work. Learn '
      'to select projects, write case studies and present your designs '
      'clearly to future clients and employers.',
  rating: 4.9,
  images: [
    'assets/images/creative_design.jpg',
    'assets/images/workspace.jpg',
    'assets/images/graphic_design.jpg',
  ],
);

const beginnerCourse = Course(
  title: 'UI/UX Design for Beginners',
  price: 49.99,
  description:
      'This beginner-friendly course introduces the fundamentals '
      'of UI/UX design. Learn user research, wireframes, visual '
      'interfaces and interactive prototypes.',
  rating: 4.8,
  discountPercent: 50,
  images: [
    'assets/images/design_beginner.jpg',
    'assets/images/workspace.jpg',
    'assets/images/creative_design.jpg',
  ],
);

const workspaceCourse = Course(
  title: 'Digital Design Workshop',
  price: 59.99,
  description:
      'Improve your digital design workflow with practical exercises. '
      'Organize your workspace, create reusable components and turn '
      'your ideas into consistent digital layouts.',
  rating: 4.6,
  discountPercent: 30,
  images: [
    'assets/images/workspace.jpg',
    'assets/images/design_beginner.jpg',
    'assets/images/graphic_design.jpg',
  ],
);
