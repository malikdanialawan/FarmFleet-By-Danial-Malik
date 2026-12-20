import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/admin/domain/report.dart';

class ReportRepository {
  ReportRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reportsRef =>
      _firestore.collection('reports');

  Future<Report> create({
    required ReportType type,
    required String targetId,
    required String reporterId,
    required String reason,
  }) async {
    final docRef = _reportsRef.doc();
    final report = Report(
      id: docRef.id,
      type: type,
      targetId: targetId,
      reporterId: reporterId,
      reason: reason.trim(),
      status: ReportStatus.open,
    );
    await docRef.set(report.toMap(forCreate: true));
    return report;
  }

  /// Admin-only paginated list of reports (`allow read: if isAdmin()`).
  Future<Paged<Report>> listForAdmin({
    ReportStatus? status,
    ReportType? type,
    Paged<Report>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _reportsRef;
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Report>(
        query: query,
        fromDoc: Report.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Report>(
      query: query,
      previous: previousPage,
      fromDoc: Report.fromFirestore,
    );
  }

  /// Admin-only moderation action update.
  Future<void> updateStatusByAdmin({
    required String reportId,
    required ReportStatus status,
  }) async {
    await _reportsRef.doc(reportId).update(<String, dynamic>{
      'status': status.name,
    });
  }
}
