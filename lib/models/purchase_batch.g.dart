// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_batch.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PurchaseBatchAdapter extends TypeAdapter<PurchaseBatch> {
  @override
  final int typeId = 2;

  @override
  PurchaseBatch read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PurchaseBatch(
      id: fields[0] as String,
      productId: fields[1] as String,
      quantityBought: fields[2] as double,
      remainingQuantity: fields[3] as double,
      totalCost: fields[4] as double,
      unitCost: fields[5] as double,
      purchaseDate: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PurchaseBatch obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.quantityBought)
      ..writeByte(3)
      ..write(obj.remainingQuantity)
      ..writeByte(4)
      ..write(obj.totalCost)
      ..writeByte(5)
      ..write(obj.unitCost)
      ..writeByte(6)
      ..write(obj.purchaseDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PurchaseBatchAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
