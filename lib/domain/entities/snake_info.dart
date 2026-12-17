import 'package:equatable/equatable.dart';

class SnakeInfo extends Equatable {
  final int id;
  final String commonName;
  final String scientificName;
  final String category; // 'Berbisa' or 'Tidak Berbisa'
  final String dangerLevel; // 'Sangat Tinggi', 'Tinggi', 'Sedang', 'Rendah'
  final String venomType; // 'Neurotoksik', 'Hemotoksik', 'Sitotoksik', 'Tidak Ada'
  final String visualFeatures;
  final String habitat;
  final String firstAid;
  final String imageAsset;

  const SnakeInfo({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.category,
    required this.dangerLevel,
    required this.venomType,
    required this.visualFeatures,
    required this.habitat,
    required this.firstAid,
    required this.imageAsset,
  });

  bool get isVenomous => category.toLowerCase().contains('berbisa') && !category.toLowerCase().contains('tidak');

  @override
  List<Object?> get props => [
        id,
        commonName,
        scientificName,
        category,
        dangerLevel,
        venomType,
        visualFeatures,
        habitat,
        firstAid,
        imageAsset,
      ];
}
