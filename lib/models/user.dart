import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 7)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String password; // In a real app, this would be hashed

  @HiveField(3)
  String fullName;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime lastLogin;

  @HiveField(6)
  String? selectedBusinessId;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.fullName,
    required this.createdAt,
    required this.lastLogin,
    this.selectedBusinessId,
  });
}