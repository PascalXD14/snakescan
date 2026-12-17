import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/prediction_result.dart';
import '../blocs/history/history_bloc.dart';
import '../blocs/history/history_event.dart';
import '../blocs/history/history_state.dart';
import 'result_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(LoadHistoryEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Riwayat Identifikasi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.dns_rounded),
            tooltip: 'Atur URL Hosting',
            onPressed: () => _showServerConfigDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_sync_rounded),
            tooltip: 'Sinkronisasi dengan Server',
            onPressed: () {
              context.read<HistoryBloc>().add(SyncWithServerEvent());
            },
          ),
          PopupMenuButton<String>(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (val) {
              if (val == 'clear') {
                _showClearAllDialog(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep_rounded, color: AppTheme.dangerRed, size: 20),
                    SizedBox(width: 8),
                    Text('Hapus Semua Riwayat'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: BlocConsumer<HistoryBloc, HistoryState>(
        listener: (context, state) {
          if (state is HistoryLoaded && state.syncMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.syncMessage!)),
            );
          }
        },
        builder: (context, state) {
          if (state is HistoryLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen),
            );
          }

          if (state is HistoryError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 52, color: AppTheme.dangerRed),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => context.read<HistoryBloc>().add(LoadHistoryEvent()),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HistoryLoaded) {
            final totalCount = state.allItems.length;
            final venomousCount = state.allItems.where((e) => e.isVenomous).length;
            final safeCount = state.allItems.where((e) => !e.isVenomous && !e.isUnknown).length;

            return Column(
              children: [
                if (totalCount > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(
                      children: [
                        _buildStatPill('Total', totalCount, AppTheme.textPrimaryDark),
                        const SizedBox(width: 8),
                        _buildStatPill('Berbisa', venomousCount, AppTheme.dangerRed),
                        const SizedBox(width: 8),
                        _buildStatPill('Aman', safeCount, AppTheme.safeGreen),
                      ],
                    ),
                  ),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.lightBorder),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => context.read<HistoryBloc>().add(SearchHistoryEvent(query: val)),
                      decoration: InputDecoration(
                        hintText: 'Cari riwayat hasil scan...',
                        hintStyle: TextStyle(fontSize: 13.5, color: Colors.grey[500]),
                        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.primaryGreen),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<HistoryBloc>().add(const SearchHistoryEvent(query: ''));
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      ),
                    ),
                  ),
                ),

                // Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Row(
                    children: [
                      _buildFilterChip('Semua', null, state.activeCategoryFilter),
                      const SizedBox(width: 8),
                      _buildFilterChip('Berbisa', 'Berbisa', state.activeCategoryFilter),
                      const SizedBox(width: 8),
                      _buildFilterChip('Tidak Berbisa', 'Tidak Berbisa', state.activeCategoryFilter),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // History Items List
                Expanded(
                  child: state.filteredItems.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                          itemCount: state.filteredItems.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = state.filteredItems[index];
                            return _buildHistoryCard(context, item);
                          },
                        ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatPill(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.lightSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.lightBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.grey[600]),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? category, String? activeCategory) {
    final isSelected = activeCategory == category;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      backgroundColor: AppTheme.lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      side: BorderSide(color: isSelected ? AppTheme.primaryGreen : AppTheme.lightBorder),
      onSelected: (_) {
        context.read<HistoryBloc>().add(FilterCategoryEvent(category: category));
      },
      selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryGreen : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12.5,
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, PredictionResult item) {
    final isUnknown = item.isUnknown;
    final isVenomous = item.isVenomous;
    final isLowConfidence = item.isLowConfidence;
    final dateStr = DateFormat('dd MMM yyyy • HH:mm').format(item.createdAt);
    final statusColor = isUnknown
        ? AppTheme.warningAmber
        : (isVenomous ? AppTheme.dangerRed : AppTheme.safeGreen);

    Widget thumbnailWidget;
    if (item.imagePath.startsWith('assets/')) {
      thumbnailWidget = Image.asset(item.imagePath, fit: BoxFit.cover);
    } else if (!kIsWeb && File(item.imagePath).existsSync()) {
      thumbnailWidget = Image.file(File(item.imagePath), fit: BoxFit.cover);
    } else {
      thumbnailWidget = Container(
        color: Colors.grey.withValues(alpha: 0.16),
        child: const Icon(Icons.image_outlined, color: Colors.grey),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.lightBorder),
        boxShadow: AppTheme.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResultPage(
                  result: item,
                  isAsset: item.imagePath.startsWith('assets/'),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 74,
                    height: 74,
                    child: thumbnailWidget,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isUnknown
                                  ? 'Objek Bukan Ular'
                                  : (isVenomous ? 'Ular Berbisa' : 'Tidak Berbisa'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: statusColor,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (isLowConfidence ? AppTheme.warningAmber : statusColor)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              item.formattedConfidence,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                                color: isLowConfidence ? AppTheme.warningAmber : statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dateStr,
                        style: TextStyle(fontSize: 11.5, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.lightBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.modelVersion,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 10, color: Colors.grey[700], fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            item.isSynced ? Icons.cloud_done_rounded : Icons.smartphone_rounded,
                            size: 13,
                            color: item.isSynced ? AppTheme.infoBlue : Colors.grey[500],
                          ),
                          const SizedBox(width: 3),
                          Text(
                            item.isSynced ? 'Synced' : 'Lokal',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: item.isSynced ? AppTheme.infoBlue : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded, size: 20, color: Colors.grey[400]),
                  tooltip: 'Hapus riwayat ini',
                  onPressed: () {
                    if (item.id != null) {
                      context.read<HistoryBloc>().add(DeleteHistoryItemEvent(id: item.id!));
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history_toggle_off_rounded, size: 48, color: AppTheme.primaryGreen),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum Ada Riwayat Scan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimaryDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Foto ular yang Anda identifikasi akan tersimpan otomatis di perangkat ini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Colors.grey[600], height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  void _showServerConfigDialog(BuildContext context) {
    final historyBloc = context.read<HistoryBloc>();
    final currentState = historyBloc.state;
    final initialUrl = currentState is HistoryLoaded && currentState.serverUrl.isNotEmpty
        ? currentState.serverUrl
        : AppConstants.defaultApiUrl;
    final controller = TextEditingController(text: initialUrl);

    showDialog(
      context: context,
      builder: (ctx) => BlocBuilder<HistoryBloc, HistoryState>(
        bloc: historyBloc,
        builder: (ctx, state) {
          final loaded = state is HistoryLoaded ? state : null;
          final isTesting = loaded?.isTestingServer ?? false;
          final statusOk = loaded?.serverTestOk ?? false;
          final statusMsg = loaded?.serverTestMessage;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              'URL Backend Hosting',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Masukkan URL folder backend yang sudah di-hosting dan terhubung ke MySQL (default: https://gntrfrds.web.id/ai).',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.4),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: 'https://gntrfrds.web.id/ai',
                    labelText: 'Server URL',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                if (statusMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    statusMsg,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: statusOk ? AppTheme.safeGreen : AppTheme.dangerRed,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: isTesting
                    ? null
                    : () {
                        controller.text = AppConstants.defaultApiUrl;
                      },
                child: const Text('Default'),
              ),
              TextButton(
                onPressed: isTesting ? null : () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: isTesting
                    ? null
                    : () {
                        historyBloc.add(
                          TestAndSaveServerUrlEvent(url: controller.text.trim()),
                        );
                      },
                child: Text(isTesting ? 'Menguji...' : 'Tes & Simpan'),
              ),
            ],
          );
        },
      ),
    ).then((_) => controller.dispose());
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text('Semua catatan scan dan hasil prediksi lokal akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              context.read<HistoryBloc>().add(ClearAllHistoryEvent());
              Navigator.pop(ctx);
            },
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );
  }
}
