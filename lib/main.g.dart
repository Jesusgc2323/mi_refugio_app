// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'main.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LugarAdapter extends TypeAdapter<Lugar> {
  @override
  final int typeId = 0;

  @override
  Lugar read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Lugar(
      nombre: fields[0] as String,
      comentarios: (fields[1] as List).cast<String>(),
      ratingsRuido: (fields[2] as List).cast<int>(),
      ratingsLuces: (fields[3] as List).cast<int>(),
      ratingsGente: (fields[4] as List).cast<int>(),
      latitud: fields[5] as double,
      longitud: fields[6] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Lugar obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.nombre)
      ..writeByte(1)
      ..write(obj.comentarios)
      ..writeByte(2)
      ..write(obj.ratingsRuido)
      ..writeByte(3)
      ..write(obj.ratingsLuces)
      ..writeByte(4)
      ..write(obj.ratingsGente)
      ..writeByte(5)
      ..write(obj.latitud)
      ..writeByte(6)
      ..write(obj.longitud);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LugarAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
