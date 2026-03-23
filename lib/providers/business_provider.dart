// providers/business_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business.dart';
import '../services/business_service.dart';

final businessProvider = Provider((ref) => BusinessService());

final businessListProvider = StateNotifierProvider<BusinessListNotifier, List<Business>>((ref) {
  final service = ref.read(businessProvider);
  return BusinessListNotifier(service);
});

class BusinessListNotifier extends StateNotifier<List<Business>> {
  final BusinessService _service;

  BusinessListNotifier(this._service) : super([]) {
    if (kDebugMode) {
      print('BusinessListNotifier initialized');
    }
    loadBusinesses();
  }

  void loadBusinesses() {
    if (kDebugMode) {
      print('Loading businesses from service...');
    }
    final businesses = _service.getBusinesses();
    if (kDebugMode) {
      print('Loaded ${businesses.length} businesses');
    }
    state = businesses;
  }

  void addBusiness(Business business) {
    if (kDebugMode) {
      print('Adding business to state: ${business.name}');
    }
    if (kDebugMode) {
      print('Current state length: ${state.length}');
    }
    // Create a new list with the existing businesses plus the new one
    state = [...state, business];
    if (kDebugMode) {
      print('New state length: ${state.length}');
    }
  }

  void removeBusiness(String businessId) {
    state = state.where((b) => b.id != businessId).toList();
  }

  void refresh() {
    if (kDebugMode) {
      print('Refreshing business list...');
    }
    loadBusinesses();
  }
}