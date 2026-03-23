// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_usage.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ManualUsageAdapter extends TypeAdapter<ManualUsage> {
  @override
  final int typeId = 6;

  @override
  ManualUsage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ManualUsage(
      productId: fields[0] as String,
      quantityUsed: fields[1] as double,
      reason: fields[2] as String,
      date: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ManualUsage obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.quantityUsed)
      ..writeByte(2)
      ..write(obj.reason)
      ..writeByte(3)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ManualUsageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
