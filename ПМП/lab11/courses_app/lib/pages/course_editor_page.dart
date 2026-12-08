import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';
import '../models/catalog_models.dart';

class CourseEditorPage extends StatefulWidget {
  final Course? course;

  const CourseEditorPage({super.key, this.course});

  @override
  State<CourseEditorPage> createState() => _CourseEditorPageState();
}

class _CourseEditorPageState extends State<CourseEditorPage> {
  final _formKey = GlobalKey<FormState>();
  int? _newCourseId;

  late final Map<String, TextEditingController> _fields;

  static const _integerFields = {
    'Discount (%)',
    'Reviews',
    'Days left',
    'Available places',
    'Lessons',
    'Projects',
  };

  static const _decimalFields = {'Price', 'Rating'};
  static const _maxLengths = {
    'Title': 500,
    'Image path': 2048,
    'Description': 20000,
    'Start': 200,
    'Format': 200,
    'Pace': 200,
  };

  @override
  void initState() {
    super.initState();

    final course = widget.course;

    final values = {
      'Title': course?.title ?? '',
      'Image path': course?.imagePath ?? 'assets/images/design_beginner.jpg',
      'Price': '${course?.price ?? 49.99}',
      'Description': course?.description ?? '',
      'Discount (%)': '${course?.discount ?? 0}',
      'Rating': '${course?.rating ?? 4.8}',
      'Reviews': '${course?.reviews ?? 0}',
      'Start': course?.start ?? 'Feb 10, 5:00 PM',
      'Days left': '${course?.daysLeft ?? 16}',
      'Available places': '${course?.places ?? 59}',
      'Lessons': '${course?.lessons ?? 48}',
      'Projects': '${course?.projects ?? 12}',
      'Format': course?.format ?? '100% Online',
      'Pace': course?.pace ?? 'Self-paced learning',
    };

    _fields = values.map(
      (name, value) => MapEntry(name, TextEditingController(text: value)),
    );
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }

    super.dispose();
  }

  String _text(String name) => _fields[name]!.text.trim();

  String? _validate(String name, String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return 'Required';
    final maxLength = _maxLengths[name];
    if (maxLength != null && text.length > maxLength) {
      return 'Maximum $maxLength characters';
    }

    if (_integerFields.contains(name)) {
      final number = int.tryParse(text);

      if (number == null || number < 0) {
        return 'Enter a non-negative integer';
      }

      if (name == 'Discount (%)' && number > 100) {
        return 'Enter a value from 0 to 100';
      }
    }

    if (_decimalFields.contains(name)) {
      final number = double.tryParse(text);

      if (number == null || !number.isFinite || number < 0) {
        return 'Enter a non-negative number';
      }

      if (name == 'Rating' && number > 5) {
        return 'Enter a value from 0 to 5';
      }
      if (name == 'Price' && number > 1000000000) {
        return 'Maximum price is 1000000000';
      }
    }

    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final state = context.read<CourseBloc>().state;
    if (state is! CourseLoadSuccess) return;
    final id = widget.course?.id ?? (_newCourseId ??= state.nextCourseId);

    final course = Course(
      id: id,
      title: _text('Title'),
      imagePath: _text('Image path'),
      price: double.parse(_text('Price')),
      description: _text('Description'),
      discount: int.parse(_text('Discount (%)')),
      rating: double.parse(_text('Rating')),
      reviews: int.parse(_text('Reviews')),
      start: _text('Start'),
      daysLeft: int.parse(_text('Days left')),
      places: int.parse(_text('Available places')),
      lessons: int.parse(_text('Lessons')),
      projects: int.parse(_text('Projects')),
      format: _text('Format'),
      pace: _text('Pace'),
    );

    context.read<CourseBloc>().add(CourseSaveRequested(course));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CourseBloc, CourseState>(
      listenWhen: (previous, current) {
        if (current is! CourseLoadSuccess) return false;
        if (previous is CourseLoadSuccess &&
            previous.effect == current.effect) {
          return false;
        }
        return current.effect is CourseSavedEffect;
      },
      listener: (context, state) => Navigator.pop(context),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F6FF),
        appBar: AppBar(
          title: Text(widget.course == null ? 'Add course' : 'Edit course'),
          backgroundColor: const Color(0xFFF7F6FF),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final entry in _fields.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: TextFormField(
                    controller: entry.value,
                    decoration: InputDecoration(
                      labelText: entry.key,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    minLines: entry.key == 'Description' ? 3 : 1,
                    maxLines: entry.key == 'Description' ? 5 : 1,
                    keyboardType: _integerFields.contains(entry.key)
                        ? TextInputType.number
                        : _decimalFields.contains(entry.key)
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : entry.key == 'Description'
                        ? TextInputType.multiline
                        : TextInputType.text,
                    validator: (value) => _validate(entry.key, value),
                  ),
                ),
              BlocBuilder<CourseBloc, CourseState>(
                buildWhen: (previous, current) {
                  final wasSaving =
                      previous is CourseLoadSuccess &&
                      previous.operation == CourseOperation.saving;
                  final isSaving =
                      current is CourseLoadSuccess &&
                      current.operation == CourseOperation.saving;
                  return wasSaving != isSaving;
                },
                builder: (context, state) {
                  final isSaving =
                      state is CourseLoadSuccess &&
                      state.operation == CourseOperation.saving;
                  return FilledButton(
                    onPressed: isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF7845F9),
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(isSaving ? 'Saving…' : 'Save'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
