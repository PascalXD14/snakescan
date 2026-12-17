import '../../domain/entities/snake_info.dart';

class SnakeInfoModel extends SnakeInfo {
  const SnakeInfoModel({
    required super.id,
    required super.commonName,
    required super.scientificName,
    required super.category,
    required super.dangerLevel,
    required super.venomType,
    required super.visualFeatures,
    required super.habitat,
    required super.firstAid,
    required super.imageAsset,
  });

  factory SnakeInfoModel.fromMap(Map<String, dynamic> map) {
    return SnakeInfoModel(
      id: map['id'] as int,
      commonName: map['nama_umum'] as String,
      scientificName: map['nama_ilmiah'] as String? ?? '',
      category: map['kategori'] as String,
      dangerLevel: map['tingkat_bahaya'] as String? ?? 'Sedang',
      venomType: map['jenis_bisa'] as String? ?? 'Tidak Ada',
      visualFeatures: map['ciri_visual'] as String,
      habitat: map['habitat'] as String? ?? 'Hutan & Perkebunan',
      firstAid: map['penanganan_pertama'] as String,
      imageAsset: map['image_asset'] as String? ?? 'assets/images/sample_venomous_6.jpg',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_umum': commonName,
      'nama_ilmiah': scientificName,
      'kategori': category,
      'tingkat_bahaya': dangerLevel,
      'jenis_bisa': venomType,
      'ciri_visual': visualFeatures,
      'habitat': habitat,
      'penanganan_pertama': firstAid,
      'image_asset': imageAsset,
    };
  }
}
