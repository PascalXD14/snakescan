import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/prediction_result.dart';
import '../../domain/entities/snake_info.dart';
import '../blocs/education/education_bloc.dart';
import '../blocs/education/education_event.dart';
import '../blocs/education/education_state.dart';
import '../widgets/custom_badge.dart';

class ResultPage extends StatefulWidget {
  final PredictionResult result;
  final bool isAsset;

  const ResultPage({
    super.key,
    required this.result,
    this.isAsset = false,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  List<SnakeInfo> _candidateSpecies = const [];
  SnakeInfo? _selectedSpecies;
  bool _hasExactSpeciesMatch = false;

  @override
  void initState() {
    super.initState();
    final eduBloc = context.read<EducationBloc>();
    if (eduBloc.state is EducationLoaded) {
      _initSpeciesMatch((eduBloc.state as EducationLoaded).allSnakes);
    } else if (eduBloc.state is EducationInitial) {
      eduBloc.add(LoadEducationEvent());
    }
  }

  void _initSpeciesMatch(List<SnakeInfo> allSnakes) {
    if (allSnakes.isEmpty) return;
    final isVenomous = widget.result.isVenomous;
    _candidateSpecies = allSnakes.where((s) => s.isVenomous == isVenomous).toList();
    if (_candidateSpecies.isEmpty) {
      _candidateSpecies = allSnakes;
    }

    final pathLower = widget.result.imagePath.toLowerCase();
    SnakeInfo? matched;

    for (final s in _candidateSpecies) {
      if (s.imageAsset == widget.result.imagePath) {
        matched = s;
        break;
      }
    }

    if (matched == null) {
      if (pathLower.contains('python') || pathLower.contains('sanca')) {
        matched = _findById(5);
      } else if (pathLower.contains('kobra') || pathLower.contains('cobra') || pathLower.contains('naja')) {
        matched = _findById(1);
      } else if (pathLower.contains('viper') || pathLower.contains('trimeresurus')) {
        matched = _findById(2);
      } else if (pathLower.contains('weling') || pathLower.contains('candidus')) {
        matched = _findById(3);
      } else if (pathLower.contains('welang') || pathLower.contains('fasciatus')) {
        matched = _findById(4);
      } else if (pathLower.contains('jali') || pathLower.contains('koros') || pathLower.contains('ptyas')) {
        matched = _findById(6);
      } else if (pathLower.contains('pucuk') || pathLower.contains('ahaetulla')) {
        matched = _findById(7);
      } else if (pathLower.contains('pipa') || pathLower.contains('cylindrophis')) {
        matched = _findById(8);
      }
    }

    _hasExactSpeciesMatch = matched != null;
    // Jangan otomatis memilih Kobra Jawa / Sanca Kembang saat scan kamera/galeri,
    // karena model hanya mengklasifikasikan kategori Berbisa vs Tidak Berbisa.
    _selectedSpecies = matched;
  }

  SnakeInfo? _findById(int id) {
    for (final s in _candidateSpecies) {
      if (s.id == id) return s;
    }
    return null;
  }

  PredictionResult get result => widget.result;
  bool get isAsset => widget.isAsset;

  Widget _buildImageHeader(BuildContext context) {
    Widget imageWidget;
    if (isAsset || result.imagePath.startsWith('assets/')) {
      imageWidget = Image.asset(
        result.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFF1E293B),
          child: const Center(child: Icon(Icons.broken_image, size: 60, color: Colors.white54)),
        ),
      );
    } else if (!kIsWeb && File(result.imagePath).existsSync()) {
      imageWidget = Image.file(
        File(result.imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFF1E293B),
          child: const Center(child: Icon(Icons.broken_image, size: 60, color: Colors.white54)),
        ),
      );
    } else {
      imageWidget = Container(
        color: const Color(0xFF1E293B),
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 60, color: Colors.white54),
        ),
      );
    }

    return SizedBox(
      height: 310,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          imageWidget,
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.48),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircleGlassButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: const Text(
                        'Hasil Analisis AI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  _buildCircleGlassButton(
                    icon: Icons.share_rounded,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ringkasan hasil disalin untuk dibagikan.')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 36,
            left: 20,
            right: 20,
            child: Align(
              alignment: Alignment.centerLeft,
              child: ResultStatusBadge(
                isVenomous: result.isVenomous,
                isLowConfidence: result.isLowConfidence,
                isUnknown: result.isUnknown,
                confidence: result.confidence,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleGlassButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.42),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUnknown = result.isUnknown;
    final isVenomous = result.isVenomous;
    final isLowConfidence = result.isLowConfidence;
    final statusColor = isUnknown
        ? AppTheme.warningAmber
        : (isVenomous ? AppTheme.dangerRed : AppTheme.safeGreen);

    return BlocListener<EducationBloc, EducationState>(
      listener: (context, eduState) {
        if (eduState is EducationLoaded && _candidateSpecies.isEmpty) {
          setState(() {
            _initSpeciesMatch(eduState.allSnakes);
          });
        }
      },
      child: Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImageHeader(context),
                  Transform.translate(
                    offset: const Offset(0, -22),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.lightBg,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Main Summary Card
                          _buildSummaryCard(isUnknown, isVenomous, isLowConfidence, statusColor),
                          const SizedBox(height: 16),

                          // Low confidence warning
                          if (isLowConfidence) ...[
                            _buildLowConfidenceWarning(),
                            const SizedBox(height: 16),
                          ],

                          // Recommendation & Protocol Card
                          _buildActionProtocolCard(isUnknown, isVenomous, statusColor),
                          const SizedBox(height: 24),

                          if (!isUnknown) ...[
                            _buildSpeciesSpecificationSection(isVenomous),
                            const SizedBox(height: 24),
                            _buildAnatomySection(isVenomous),
                          ] else ...[
                            _buildFeatureTile(
                              icon: Icons.center_focus_strong_rounded,
                              title: 'Tips Pengambilan Foto Ular',
                              subtitle:
                                  'Jika foto yang Anda unggah sebenarnya adalah ular, pastikan ular terlihat cukup besar di tengah bingkai, tidak terhalang semak lebat, dan fokus jelas.',
                            ),
                            _buildFeatureTile(
                              icon: Icons.bubble_chart_outlined,
                              title: 'Deteksi Out-of-Distribution (OOD)',
                              subtitle:
                                  'Fitur visual gambar ini berada di luar distribusi data latih ular CNN-PSO, sehingga sistem menolak mengklasifikasikannya sebagai ular berbisa atau tidak berbisa.',
                            ),
                          ],
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomActionBar(context),
        ],
      ),
      ),
    );
  }

  Widget _buildSummaryCard(
    bool isUnknown,
    bool isVenomous,
    bool isLowConfidence,
    Color statusColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.lightBorder),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUnknown
                          ? 'Objek Bukan Ular'
                          : (isVenomous ? 'Ular Berbisa' : 'Ular Tidak Berbisa'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.lightBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.lightBorder),
                      ),
                      child: Text(
                        result.modelVersion,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    Text(
                      result.formattedConfidence,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                    Text(
                      isUnknown ? 'Non-Ular' : 'Keyakinan',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUnknown ? 'Keyakinan Objek Bukan Ular' : 'Tingkat Kepercayaan Model',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]),
              ),
              Text(
                result.formattedConfidence,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: statusColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: result.confidence,
              minHeight: 10,
              backgroundColor: const Color(0xFFE9EFF5),
              valueColor: AlwaysStoppedAnimation<Color>(
                isLowConfidence ? AppTheme.warningAmber : statusColor,
              ),
            ),
          ),
          if (result.notes != null && result.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.lightBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                result.notes!,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLowConfidenceWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.warningBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.warningAmber.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.warningAmber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.warning_amber_rounded, color: AppTheme.warningAmber, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tidak Yakin — Arahkan Kamera Lebih Dekat',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: AppTheme.warningAmber,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nilai probabilitas tertinggi di bawah 60%. Arahkan kamera lebih dekat dan pastikan objek berada jelas di tengah frame.',
                  style: TextStyle(fontSize: 12, color: Colors.brown[800], height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionProtocolCard(bool isUnknown, bool isVenomous, Color statusColor) {
    final cardColor = isUnknown
        ? AppTheme.warningAmber
        : (isVenomous ? AppTheme.dangerRed : AppTheme.primaryGreen);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cardColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isUnknown
                      ? Icons.hide_image_outlined
                      : (isVenomous ? Icons.health_and_safety_rounded : Icons.verified_rounded),
                  color: cardColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isUnknown
                      ? 'Objek Tidak Terdeteksi sebagai Ular'
                      : (isVenomous ? 'Protokol Keamanan Darurat' : 'Panduan Penanganan Aman'),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: cardColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            result.recommendation,
            style: TextStyle(fontSize: 13, height: 1.5, color: Colors.grey[850]),
          ),
        ],
      ),
    );
  }

  Widget _buildAnatomySection(bool isVenomous) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ciri Visual & Morfologi Umum',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimaryDark,
          ),
        ),
        const SizedBox(height: 12),
        _buildFeatureTile(
          icon: Icons.remove_red_eye_rounded,
          title: 'Bentuk Pupil & Mata',
          subtitle: isVenomous
              ? 'Banyak ular berbisa tinggi (seperti Viper) memiliki pupil elips vertikal seperti mata kucing & sensor panas.'
              : 'Kebanyakan ular non-berbisa memiliki pupil bulat besar dan mata lebih proporsional.',
        ),
        _buildFeatureTile(
          icon: Icons.change_history_rounded,
          title: 'Morfologi Kepala',
          subtitle: isVenomous
              ? 'Bentuk kepala sering melebar atau segitiga tegas terpisah dari leher yang ramping (lokasi kelenjar bisa).'
              : 'Bentuk kepala cenderung oval membulat dan menyatu mulus dengan leher/badan silindris.',
        ),
        _buildFeatureTile(
          icon: Icons.shield_outlined,
          title: 'Disclaimer Ilmiah',
          subtitle:
              'SnakeScan adalah alat bantu skrining citra berbasis CNN-PSO untuk membedakan status berbisa/tidak berbisa, bukan penentu spesies tunggal atau pengganti ahli herpetologi. Selalu jaga jarak aman!',
        ),
      ],
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.lightBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: AppTheme.primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppTheme.textPrimaryDark),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeciesSpecificationSection(bool isVenomous) {
    final accentColor = isVenomous ? AppTheme.dangerRed : AppTheme.safeGreen;
    final selected = _selectedSpecies;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _hasExactSpeciesMatch
              ? 'Jenis & Spesifikasi Sampel Terkait'
              : 'Contoh Spesies Kategori ${isVenomous ? "Berbisa" : "Tidak Berbisa"}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimaryDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _hasExactSpeciesMatch
              ? 'Spesifikasi lengkap spesies yang cocok dengan sampel uji:'
              : 'AI hanya menentukan status berbisa / tidak berbisa (bukan nama 1 spesies), karena banyak jenis ular yang mirip. Ketuk salah satu spesies di bawah untuk melihat ciri & P3K-nya:',
          style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.4),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _candidateSpecies.map((species) {
              final isSelected = selected?.id == species.id;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      if (!_hasExactSpeciesMatch && isSelected) {
                        _selectedSpecies = null;
                      } else {
                        _selectedSpecies = species;
                      }
                    });
                  },
                  child: Container(
                    width: 170,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.08)
                          : AppTheme.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? accentColor : AppTheme.lightBorder,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            species.imageAsset,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 44,
                              height: 44,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported, size: 18, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                species.commonName.split('/').first.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? accentColor : AppTheme.textPrimaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                species.scientificName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (selected != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.lightSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentColor.withValues(alpha: 0.25)),
              boxShadow: AppTheme.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        selected.imageAsset,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 64,
                          height: 64,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported, color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selected.commonName,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                              color: AppTheme.textPrimaryDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            selected.scientificName,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 12.5,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_hasExactSpeciesMatch)
                      IconButton(
                        tooltip: 'Tutup detail',
                        onPressed: () => setState(() => _selectedSpecies = null),
                        icon: Icon(Icons.close_rounded, size: 20, color: Colors.grey[600]),
                      ),
                  ],
                ),
                const Divider(height: 24, color: AppTheme.lightBorder),
                _buildSpecRow(
                  icon: Icons.warning_amber_rounded,
                  label: 'Tingkat Bahaya',
                  value: selected.dangerLevel,
                  valueColor: accentColor,
                ),
                _buildSpecRow(
                  icon: Icons.science_outlined,
                  label: 'Jenis Bisa',
                  value: selected.venomType,
                ),
                _buildSpecRow(
                  icon: Icons.visibility_outlined,
                  label: 'Ciri Visual & Morfologi',
                  value: selected.visualFeatures,
                ),
                _buildSpecRow(
                  icon: Icons.forest_outlined,
                  label: 'Habitat',
                  value: selected.habitat,
                ),
                _buildSpecRow(
                  icon: Icons.medical_services_outlined,
                  label: 'Penanganan Pertama (P3K)',
                  value: selected.firstAid,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSpecRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: valueColor ?? AppTheme.primaryGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: valueColor != null ? FontWeight.w700 : FontWeight.w500,
                    color: valueColor ?? AppTheme.textPrimaryDark,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppTheme.lightSurface,
        border: Border(top: BorderSide(color: AppTheme.lightBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: const Text('Scan Ulang', maxLines: 1, overflow: TextOverflow.ellipsis),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textPrimaryDark,
                  side: const BorderSide(color: AppTheme.lightBorder, width: 1.4),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle_rounded, size: 18),
                label: const Text('Selesai', maxLines: 1, overflow: TextOverflow.ellipsis),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
