import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class EmergencyHelpPage extends StatefulWidget {
  const EmergencyHelpPage({super.key});

  @override
  State<EmergencyHelpPage> createState() => _EmergencyHelpPageState();
}

class _EmergencyHelpPageState extends State<EmergencyHelpPage> {
  int _checklistMode = 0; // 0 = Ada Ular, 1 = Tergigit Ular

  final List<bool> _encounterChecked = List<bool>.filled(5, false);
  final List<bool> _biteChecked = List<bool>.filled(5, false);

  static const List<String> _encounterSteps = [
    'Jaga jarak aman minimal 2 meter dan jangan panik atau membuat gerakan mendadak.',
    'Amankan anak-anak dan hewan peliharaan ke ruangan tertutup yang jauh dari lokasi ular.',
    'Jangan mencoba memukul, memprovokasi, atau menangkap ular sendiri tanpa alat standar.',
    'Pantau arah pergerakan ular dari jarak aman agar petugas mudah menemukan lokasinya.',
    'Hubungi petugas Damkar (113) atau pawang/relawan reptil terlatih untuk evakuasi.',
  ];

  static const List<String> _biteSteps = [
    'Tenangkan korban dan usahakan tetap diam (kepanikan mempercepat penyebaran bisa).',
    'Lakukan imobilisasi area gigitan dengan bidai/kayu penyangga agar tidak banyak bergerak.',
    'Lepaskan cincin, jam tangan, gelang, atau pakaian ketat sebelum area membengkak.',
    'Jangan menyayat luka, menghisap darah, mengikat kencang tourniquet, atau mengompres es.',
    'Segera bawa ke IGD rumah sakit terdekat atau hubungi PSC 119 untuk ketersediaan SABU.',
  ];

  void _copyNumber(String number, String title) {
    Clipboard.setData(ClipboardData(text: number));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nomor $number ($title) disalin ke clipboard.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Pusat Bantuan & Darurat'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmergencyBanner(),
            const SizedBox(height: 18),
            _buildSectionTitle('Kontak Layanan Darurat'),
            const SizedBox(height: 10),
            _buildHotlineCard(
              number: '113',
              title: 'Pemadam Kebakaran (Damkar)',
              subtitle: 'Evakuasi ular masuk rumah, plafon, saluran air, atau pekarangan.',
              color: const Color(0xFFEA580C),
              icon: Icons.local_fire_department_rounded,
            ),
            const SizedBox(height: 10),
            _buildHotlineCard(
              number: '119',
              title: 'PSC Kemenkes / Ambulans Darurat',
              subtitle: 'Penanganan medis darurat gigitan ular & informasi IGD rujukan SABU.',
              color: AppTheme.dangerRed,
              icon: Icons.medical_services_rounded,
            ),
            const SizedBox(height: 10),
            _buildHotlineCard(
              number: '112',
              title: 'Layanan Darurat Nasional',
              subtitle: 'Panggilan darurat terpadu 24 jam bebas pulsa di seluruh Indonesia.',
              color: AppTheme.infoBlue,
              icon: Icons.support_agent_rounded,
            ),
            const SizedBox(height: 22),
            _buildChecklistSection(),
            const SizedBox(height: 22),
            _buildPreventionSection(),
            const SizedBox(height: 22),
            _buildAboutAppCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 16.5,
        fontWeight: FontWeight.w800,
        color: AppTheme.textPrimaryDark,
      ),
    );
  }

  Widget _buildEmergencyBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9F1239), AppTheme.dangerRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.dangerRed.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Siaga Menghadapi Ular',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Panduan cepat evakuasi ular masuk rumah, kontak darurat resmi, dan checklist pertolongan pertama.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotlineCard({
    required String number,
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.lightBorder),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        number,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: AppTheme.textPrimaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey[600], height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Salin nomor $number',
            onPressed: () => _copyNumber(number, title),
            style: IconButton.styleFrom(
              backgroundColor: color.withValues(alpha: 0.1),
              foregroundColor: color,
            ),
            icon: const Icon(Icons.copy_rounded, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistSection() {
    final steps = _checklistMode == 0 ? _encounterSteps : _biteSteps;
    final states = _checklistMode == 0 ? _encounterChecked : _biteChecked;
    final accentColor = _checklistMode == 0 ? AppTheme.primaryGreen : AppTheme.dangerRed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.lightBorder),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildSectionTitle('Checklist Tindakan Cepat')),
              TextButton(
                onPressed: () {
                  setState(() {
                    for (int i = 0; i < states.length; i++) {
                      states[i] = false;
                    }
                  });
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Reset', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildModeChip(
                  label: 'Ada Ular',
                  selected: _checklistMode == 0,
                  color: AppTheme.primaryGreen,
                  onTap: () => setState(() => _checklistMode = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildModeChip(
                  label: 'Tergigit Ular',
                  selected: _checklistMode == 1,
                  color: AppTheme.dangerRed,
                  onTap: () => setState(() => _checklistMode = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(steps.length, (i) {
            final checked = states[i];
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => states[i] = !checked),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: checked ? accentColor : Colors.grey[400],
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        steps[i],
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: checked ? Colors.grey[500] : AppTheme.textPrimaryDark,
                          decoration: checked ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildModeChip({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : AppTheme.lightBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : AppTheme.lightBorder),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? color : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildPreventionSection() {
    const tips = [
      (
        icon: Icons.door_front_door_outlined,
        title: 'Tutup Celah & Saluran Air',
        desc: 'Pasang karet penahan celah bawah pintu dan saringan rapat pada lubang pembuangan air.',
      ),
      (
        icon: Icons.yard_outlined,
        title: 'Pangkas Semak & Rumput Tinggi',
        desc: 'Jaga pekarangan tetap bersih serta hindari tumpukan kayu, genteng, atau barang bekas lembap.',
      ),
      (
        icon: Icons.pest_control_rodent_outlined,
        title: 'Kendalikan Populasi Tikus & Katak',
        desc: 'Tikus dan katak adalah mangsa utama ular; menjaga kebersihan dapur mencegah ular masuk mencari makan.',
      ),
      (
        icon: Icons.flashlight_on_outlined,
        title: 'Gunakan Senter di Malam Hari',
        desc: 'Selalu pakai senter dan alas kaki tertutup saat berjalan di kebun atau area gelap malam hari.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Pencegahan Ular Masuk Rumah'),
        const SizedBox(height: 10),
        ...tips.map(
          (t) => Container(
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
                  child: Icon(t.icon, size: 19, color: AppTheme.primaryGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: AppTheme.textPrimaryDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        t.desc,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutAppCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shield_rounded, color: AppTheme.primaryDark, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppConstants.appName} v${AppConstants.appVersion}',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: AppTheme.textPrimaryDark,
                      ),
                    ),
                    Text(
                      '${AppConstants.courseName} • ${AppConstants.campusName}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: AppTheme.lightBorder),
          Text(
            'Aplikasi ini membantu skrining cepat status ular (Berbisa / Tidak Berbisa / Bukan Ular) dari foto. Hasil pemindaian bersifat pendampingan awal — tetap utamakan keselamatan dan hubungi tenaga medis/petugas berwenang saat kondisi berisiko.',
            style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.45),
          ),
        ],
      ),
    );
  }
}
