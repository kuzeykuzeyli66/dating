import 'package:equatable/equatable.dart';

/// Location Model - Backend countries/cities/districts tabloları ile eşleşir
class Country extends Equatable {
  final int id;
  final String name;
  final String? nameEn;
  final String code;

  const Country({
    required this.id,
    required this.name,
    this.nameEn,
    required this.code,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      id: json['id'] as int,
      name: json['name'] as String,
      nameEn: json['name_en'] as String?,
      code: json['code'] as String,
    );
  }

  @override
  List<Object?> get props => [id, name, nameEn, code];
}

class City extends Equatable {
  final int id;
  final String name;
  final String? nameEn;

  const City({
    required this.id,
    required this.name,
    this.nameEn,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] as int,
      name: json['name'] as String,
      nameEn: json['name_en'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, nameEn];
}

class District extends Equatable {
  final int id;
  final String name;
  final String? nameEn;

  const District({
    required this.id,
    required this.name,
    this.nameEn,
  });

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      id: json['id'] as int,
      name: json['name'] as String,
      nameEn: json['name_en'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, nameEn];
}
