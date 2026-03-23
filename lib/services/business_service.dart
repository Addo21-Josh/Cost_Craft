// services/business_service.dart
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/business.dart';

class BusinessService {
  final uuid = const Uuid();

  Business addBusiness(String name, String type) {
    final box = HiveBoxes.getBusinessBox();
    if (kDebugMode) {
      print('Adding business to Hive box: $name');
    }

    final business = Business(
      id: uuid.v4(),
      name: name,
      type: type,
      createdDate: DateTime.now(),
    );

    // Use put() instead of add() to store with your custom ID
    box.put(business.id, business);

    // Verify it was saved
    final saved = box.get(business.id);
    if (kDebugMode) {
      print('Business saved successfully: ${saved != null}');
    }
    if (kDebugMode) {
      print('Total businesses in box: ${box.length}');
    }

    return business;
  }

  List<Business> getBusinesses() {
    final box = HiveBoxes.getBusinessBox();
    final businesses = box.values.toList();
    if (kDebugMode) {
      print('Getting businesses from Hive box: found ${businesses.length}');
    }
    return businesses;
  }

  void deleteBusiness(Business business) {
    HiveBoxes.getBusinessBox().delete(business.id);
  }
}