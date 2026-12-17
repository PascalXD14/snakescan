import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/snake_info.dart';
import '../blocs/education/education_bloc.dart';
import '../blocs/education/education_event.dart';
import '../blocs/education/education_state.dart';

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final eduBloc = context.read<EducationBloc>();
    if (eduBloc.state is EducationInitial) {
      eduBloc.add(LoadEducationEvent());
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Edukasi & P3K'),
      ),
      body: Column(
        children: [
          // Modern Segmented Pill TabBar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE4EBF1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppTheme.lightSurface,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: AppTheme.primaryDark,
                unselectedLabelColor: Colors.grey[600],
                labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 12.5),
                tabs: const [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_stories_rounded, size: 17),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text('Katalog Ular', maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.health_and_safety_rounded, size: 17),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text('P3K & Mitos', maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSnakeCatalogTab(),
                _buildFirstAidTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSnakeCatalogTab() {
    return BlocBuilder<EducationBloc, EducationState>(
      builder: (context, state) {
        if (state is EducationLoading || state is EducationInitial) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryGreen),
          );
        }

        if (state is EducationError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: AppTheme.dangerRed),
                  const SizedBox(height: 12),
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<EducationBloc>().add(LoadEducationEvent()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Muat Ulang'),
                  ),
                ],
              ),
            ),
          );
        }

        final loaded = state as EducationLoaded;
        final filtered = loaded.filteredSnakes;

        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: Row(
                children: [
                  _buildCategoryChip('Semua (${loaded.allSnakes.length})', null, loaded.activeCategory),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Berbisa (${loaded.venomousCount})', 'Berbisa', loaded.activeCategory),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Tidak Berbisa (${loaded.nonVenomousCount})', 'Tidak Berbisa', loaded.activeCategory),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildSnakeInfoCard(filtered[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryChip(String label, String? category, String? activeCategory) {
    final isSelected = activeCategory == category;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      backgroundColor: AppTheme.lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      side: BorderSide(color: isSelected ? AppTheme.primaryGreen : AppTheme.lightBorder),
      onSelected: (_) {
        context.read<EducationBloc>().add(FilterEducationCategoryEvent(category: category));
      },
      selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryGreen : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
    );
  }

  Widget _buildSnakeInfoCard(SnakeInfo snake) {
    final isVenomous = snake.isVenomous;
    final accentColor = isVenomous ? AppTheme.dangerRed : AppTheme.safeGreen;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.lightBorder),
        boxShadow: AppTheme.softShadow,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 62,
              height: 62,
              child: Image.asset(
                snake.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey.withValues(alpha: 0.18),
                  child: const Icon(Icons.pest_control, color: Colors.grey),
                ),
              ),
            ),
          ),
          title: Text(
            snake.commonName,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
              color: AppTheme.textPrimaryDark,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                snake.scientificName,
                style: TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      snake.category,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.lightBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      snake.dangerLevel.split('(').first.trim(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: AppTheme.lightBorder),
                  const SizedBox(height: 4),
                  _buildDetailRow('Tipe Bisa', snake.venomType),
                  const SizedBox(height: 10),
                  _buildDetailRow('Habitat', snake.habitat),
                  const SizedBox(height: 10),
                  _buildDetailRow('Ciri Visual & Morfologi', snake.visualFeatures),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accentColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.medical_services_rounded, size: 16, color: accentColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Prosedur Penanganan Bila Digigit',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                  color: accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          snake.firstAid,
                          style: TextStyle(fontSize: 12, height: 1.45, color: Colors.grey[850]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: Colors.grey[500]),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppTheme.textPrimaryDark),
        ),
      ],
    );
  }

  Widget _buildFirstAidTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFBE123C), AppTheme.dangerRed],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.dangerRed.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PANGGILAN DARURAT 24 JAM',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ambulans / Kemenkes: 119\nPemadam Kebakaran (Animal Rescue): 113',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Perbedaan Morfologi Visual',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimaryDark,
            ),
          ),
          const SizedBox(height: 12),

          _buildComparisonCard(
            title: '1. Bentuk Pupil Mata',
            venomousText: 'Pupil elips vertikal seperti mata kucing (sebagian besar Viper) atau bulat pekat (Kobra/Weling).',
            nonVenomousText: 'Pupil bulat melingkar besar (Piton, Ular Jali, Ular Cecak).',
            icon: Icons.remove_red_eye_rounded,
          ),
          const SizedBox(height: 12),

          _buildComparisonCard(
            title: '2. Bentuk Kepala & Leher',
            venomousText: 'Bentuk kepala melebar membentuk segitiga tegas karena menyimpan kantung kelenjar bisa di pipi belakang.',
            nonVenomousText: 'Bentuk kepala cenderung oval bulat dan menyatu kontinyu dengan leher/badan.',
            icon: Icons.change_history_rounded,
          ),
          const SizedBox(height: 12),

          _buildComparisonCard(
            title: '3. Bekas Luka Gigitan',
            venomousText: 'Memiliki 2 titik tusukan taring (fang marks) yang dalam dan berdarah secara terpisah.',
            nonVenomousText: 'Deretan gigi-gigi kecil berbentuk parabola tapal kuda tanpa dua titik tusukan dominan.',
            icon: Icons.healing_rounded,
          ),

          const SizedBox(height: 24),

          Text(
            'Prosedur P3K (Standar WHO)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimaryDark,
            ),
          ),
          const SizedBox(height: 12),

          _buildActionCard(
            isPositive: true,
            title: 'YANG WAJIB DILAKUKAN (DO)',
            points: [
              'TETAP TENANG: Kepanikan memicu peningkatan denyut jantung yang mempercepat sirkulasi bisa ke seluruh tubuh.',
              'IMOBILISASI TOTAL: Balut tungkai yang digigit dengan bidai (kayu/bambu) dan perban elastis agar sendi tidak bergerak sama sekali.',
              'POSISIKAN LEBIH RENDAH: Jaga posisi anggota tubuh yang tergigit lebih rendah atau sejajar dengan posisi jantung.',
              'LEPASKAN AKSESORIS: Segera lepas cincin, gelang, sepatu sebelum pembengkakan jaringan dimulai.',
              'SEGERA KE IGD RS: Evakuasi menggunakan kendaraan tanpa membiarkan korban berjalan kaki.',
            ],
          ),

          const SizedBox(height: 14),

          _buildActionCard(
            isPositive: false,
            title: 'MITOS BERBAHAYA (DON\'T)',
            points: [
              'DILARANG MENGHISAP BISA: Menghisap darah/bisa ular dengan mulut atau alat suntik tidak efektif dan berisiko meracuni penolong.',
              'DILARANG MENYAYAT LUKA: Mengiris luka dengan pisau/silet hanya merusak pembuluh darah besar dan memicu infeksi parah.',
              'DILARANG IKAT MATI (TOURNIQUET): Mengikat kencang dengan tali dapat mematikan aliran darah arteri dan memicu amputasi.',
              'DILARANG ES BATU / BAHAN KIMIA: Mengompres es batu merusak jaringan lokal yang sedang mengalami peradangan.',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard({
    required String title,
    required String venomousText,
    required String nonVenomousText,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.lightBorder),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.primaryGreen, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppTheme.dangerBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Berbisa',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: AppTheme.dangerRed),
                      ),
                      const SizedBox(height: 4),
                      Text(venomousText, style: const TextStyle(fontSize: 11.5, height: 1.4, color: Colors.black87)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppTheme.safeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tidak Berbisa',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: AppTheme.safeGreen),
                      ),
                      const SizedBox(height: 4),
                      Text(nonVenomousText, style: const TextStyle(fontSize: 11.5, height: 1.4, color: Colors.black87)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required bool isPositive,
    required String title,
    required List<String> points,
  }) {
    final color = isPositive ? AppTheme.safeGreen : AppTheme.dangerRed;
    final bg = isPositive ? AppTheme.safeBg : AppTheme.dangerBg;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isPositive ? Icons.check_circle_rounded : Icons.cancel_rounded, color: color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 13.5, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: points.map((p) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Icon(Icons.circle, size: 6, color: color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        p,
                        style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
