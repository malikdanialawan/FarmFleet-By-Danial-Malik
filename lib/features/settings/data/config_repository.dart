import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';

class ConfigRepository {
  ConfigRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _configRef =>
      _firestore.collection('config');

  Future<AppConfigDoc> getAppConfig() async {
    final doc = await _configRef.doc('app').get();
    if (!doc.exists) {
      return const AppConfigDoc();
    }
    return AppConfigDoc.fromFirestore(doc);
  }

  Future<CategoriesConfig> getCategoriesConfig() async {
    final doc = await _configRef.doc('categories').get();
    if (!doc.exists) {
      return const CategoriesConfig();
    }
    return CategoriesConfig.fromFirestore(doc);
  }

  Future<PaymentConfig> getPaymentConfig() async {
    final doc = await _configRef.doc('payment').get();
    if (!doc.exists) {
      return const PaymentConfig();
    }
    return PaymentConfig.fromFirestore(doc);
  }

  Future<PlansConfig> getPlansConfig() async {
    final doc = await _configRef.doc('plans').get();
    if (!doc.exists) {
      return const PlansConfig();
    }
    return PlansConfig.fromFirestore(doc);
  }

  Future<SeasonsConfig> getSeasonsConfig() async {
    final doc = await _configRef.doc('seasons').get();
    if (!doc.exists) {
      return const SeasonsConfig();
    }
    return SeasonsConfig.fromFirestore(doc);
  }

  // Admin-only write helpers (`allow write: if isAdmin()`).
  Future<void> setAppConfig(AppConfigDoc config) async {
    await _configRef.doc('app').set(config.toMap());
  }

  Future<void> setCategoriesConfig(CategoriesConfig config) async {
    await _configRef.doc('categories').set(config.toMap());
  }

  Future<void> setPaymentConfig(PaymentConfig config) async {
    await _configRef.doc('payment').set(config.toMap());
  }

  Future<void> setPlansConfig(PlansConfig config) async {
    await _configRef.doc('plans').set(config.toMap());
  }

  Future<void> setSeasonsConfig(SeasonsConfig config) async {
    await _configRef.doc('seasons').set(config.toMap());
  }
}
