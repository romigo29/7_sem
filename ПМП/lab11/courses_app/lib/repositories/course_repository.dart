import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/catalog_models.dart';
import '../services/analytics_service.dart';

class CourseSnapshot {
  const CourseSnapshot({
    required this.currentUser,
    required this.courses,
    required this.favoriteCourseIds,
  });

  final AppUser currentUser;
  final List<Course> courses;
  final Set<int> favoriteCourseIds;
}

class CourseRepository {
  CourseRepository({
    required this.userUid,
    this.userEmail,
    this._firestore,
    this._analytics,
  });

  final String userUid;
  final String? userEmail;
  final FirebaseFirestore? _firestore;
  final AnalyticsService? _analytics;
  void Function(Object)? _reportError;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _profile =>
      _db.collection('users').doc(userUid);

  DocumentReference<Map<String, dynamic>> get _favorites =>
      _db.collection('favorites').doc(userUid);

  Stream<CourseSnapshot> watch() {
    late StreamController<CourseSnapshot> controller;
    final subscriptions = <StreamSubscription<dynamic>>[];
    Map<String, dynamic>? profile;
    DocumentSnapshot<Map<String, dynamic>>? favorites;
    QuerySnapshot<Map<String, dynamic>>? courses;
    var creatingProfile = false;
    var cancelled = false;

    void reportError(Object error) {
      if (!cancelled) controller.addError(error);
    }

    void publish() {
      final profileData = profile;
      final courseDocs = courses?.docs;
      final favoritesDoc = favorites;
      if (cancelled ||
          profileData == null ||
          courseDocs == null ||
          favoritesDoc == null) {
        return;
      }
      try {
        final user = AppUser.fromFirestore(userUid, profileData);
        final courseList =
            courseDocs
                .map((doc) => Course.fromFirestore(doc.id, doc.data()))
                .toList()
              ..sort((left, right) => left.id.compareTo(right.id));
        final ids =
            favoritesDoc.data()?['courseIds'] as List<dynamic>? ?? const [];
        controller.add(
          CourseSnapshot(
            currentUser: user,
            courses: List.unmodifiable(courseList),
            favoriteCourseIds: Set.unmodifiable(
              ids.map((id) => (id as num).toInt()),
            ),
          ),
        );
      } catch (error) {
        reportError(error);
      }
    }

    Future<void> createProfile() async {
      creatingProfile = true;
      try {
        await _db.runTransaction((transaction) async {
          if (!(await transaction.get(_profile)).exists) {
            transaction.set(_profile, {
              'name': userEmail ?? 'User',
              'email': userEmail ?? '',
              'role': 'user',
            });
          }
        });
      } catch (error) {
        reportError(error);
      } finally {
        creatingProfile = false;
      }
    }

    controller = StreamController<CourseSnapshot>(
      onListen: () {
        _reportError = reportError;
        subscriptions.add(
          _profile.snapshots(includeMetadataChanges: true).listen((value) {
            profile = value.data();
            if (!value.exists &&
                !value.metadata.isFromCache &&
                !creatingProfile) {
              unawaited(createProfile());
            }
            publish();
          }, onError: reportError),
        );
        subscriptions.add(
          _db.collection('courses').snapshots().listen((value) {
            courses = value;
            publish();
          }, onError: reportError),
        );
        subscriptions.add(
          _favorites.snapshots().listen((value) {
            favorites = value;
            publish();
          }, onError: reportError),
        );
      },
      onCancel: () async {
        cancelled = true;
        _reportError = null;
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      },
    );
    return controller.stream;
  }

  Future<void> _enqueue(
    Future<void> write, {
    required String event,
    required int courseId,
  }) async {
    unawaited(
      write.then<void>(
        (_) =>
            _analytics?.record(event, parameters: {'course_id': '$courseId'}),
        onError: (Object error) {
          _reportError?.call(error);
        },
      ),
    );
  }

  Future<void> toggleFavorite(int courseId, {required bool remove}) => _enqueue(
    _favorites.set({
      'courseIds': remove
          ? FieldValue.arrayRemove([courseId])
          : FieldValue.arrayUnion([courseId]),
    }, SetOptions(merge: true)),
    event: remove ? 'favorite_removed' : 'favorite_added',
    courseId: courseId,
  );

  Future<void> saveCourse(Course course, {required bool isNew}) => _enqueue(
    _db.collection('courses').doc('${course.id}').set(course.toFirestore()),
    event: isNew ? 'course_created' : 'course_updated',
    courseId: course.id,
  );

  Future<void> deleteCourse(int courseId) => _enqueue(
    _db.collection('courses').doc('$courseId').delete(),
    event: 'course_deleted',
    courseId: courseId,
  );
}
