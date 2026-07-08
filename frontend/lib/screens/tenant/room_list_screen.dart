import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/room_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/room_card.dart';

class RoomListScreen extends StatefulWidget {
  const RoomListScreen({super.key});

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  String _selectedFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<RoomProvider>().fetchRooms(),
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: Consumer<RoomProvider>(
          builder: (_, rooms, __) {
            final filteredRooms = rooms.rooms.where((r) {
              if (_selectedFilter == 'Tersedia') return r.status == 'tersedia';
              if (_selectedFilter == 'Regular') return r.type.toLowerCase() == 'regular';
              if (_selectedFilter == 'VIP') return r.type.toLowerCase() == 'vip';
              return true;
            }).toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Kamar',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${filteredRooms.length} kamar ditemukan',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        // Filter chips
                        Wrap(
                          spacing: 8,
                          children: [
                            _FilterChip(
                                label: 'Semua',
                                selected: _selectedFilter == 'Semua',
                                onTap: () => setState(() => _selectedFilter = 'Semua')),
                            _FilterChip(
                                label: 'Tersedia',
                                selected: _selectedFilter == 'Tersedia',
                                onTap: () => setState(() => _selectedFilter = 'Tersedia')),
                            _FilterChip(
                                label: 'Regular',
                                selected: _selectedFilter == 'Regular',
                                onTap: () => setState(() => _selectedFilter = 'Regular')),
                            _FilterChip(
                                label: 'VIP',
                                selected: _selectedFilter == 'VIP',
                                onTap: () => setState(() => _selectedFilter = 'VIP')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (rooms.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filteredRooms.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.hotel_outlined,
                              size: 64, color: AppTheme.textMuted),
                          SizedBox(height: 16),
                          Text('Tidak ada kamar',
                              style: TextStyle(color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RoomCard(
                            room: filteredRooms[i],
                            showBookButton: filteredRooms[i].isAvailable,
                          ),
                        ),
                        childCount: filteredRooms.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.bgCardLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

