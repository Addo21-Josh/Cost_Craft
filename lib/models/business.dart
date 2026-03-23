import 'package:hive/hive.dart';

part 'business.g.dart';

@HiveType(typeId: 0)
class Business extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String type;

  @HiveField(3)
  DateTime createdDate;

  Business({
    required this.id,
    required this.name,
    required this.type,
    required this.createdDate,
  });
}