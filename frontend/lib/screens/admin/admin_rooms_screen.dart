import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/room_provider.dart';
import '../../models/room_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/room_card.dart';

class AdminRoomsScreen extends StatelessWidget {
  const AdminRoomsScreen({super.key});

  void _showRoomDialog(BuildContext context, {RoomModel? room}) {
    final numberCtrl = TextEditingController(text: room?.number ?? '');
    final descCtrl = TextEditingController(text: room?.description ?? '');
    final priceCtrl = TextEditingController(
        text: room != null ? room.price.toInt().toString() : '');
    String selectedType = room?.type ?? 'Regular';
    String selectedStatus = room?.status ?? 'tersedia';
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room == null ? 'Tambah Kamar' : 'Edit Kamar',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: numberCtrl,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration:
                      const InputDecoration(labelText: 'Nomor Kamar'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  dropdownColor: AppTheme.bgCard,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(labelText: 'Tipe'),
                  items: ['Regular', 'VIP', 'Deluxe']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedType = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration:
                      const InputDecoration(labelText: 'Harga per Bulan (Rp)'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                if (room != null)
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    dropdownColor: AppTheme.bgCard,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: ['tersedia', 'terisi']
                        .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s == 'tersedia'
                                ? 'Tersedia'
                                : 'Terisi')))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => selectedStatus = v!),
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descCtrl,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                      labelText: 'Deskripsi (opsional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final data = {
                        'room_number': numberCtrl.text,
                        'type': selectedType,
                        'price': int.tryParse(priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
                        'status': selectedStatus,
                        'description': descCtrl.text,
                      };
                      bool ok;
                      if (room == null) {
                        ok = await context
                            .read<RoomProvider>()
                            .createRoom(data);
                      } else {
                        ok = await context
                            .read<RoomProvider>()
                            .updateRoom(room.id, data);
                      }
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'Kamar berhasil disimpan'
                              : 'Gagal menyimpan kamar'),
                          backgroundColor:
                              ok ? AppTheme.success : AppTheme.error,
                        ));
                      }
                    },
                    child: Text(room == null ? 'Tambah' : 'Simpan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<RoomProvider>().fetchRooms(),
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: Consumer<RoomProvider>(
          builder: (_, rooms, __) => Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showRoomDialog(context),
              backgroundColor: AppTheme.primary,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Kamar'),
            ),
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Text(
                      'Manajemen Kamar',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RoomCard(
                          room: rooms.rooms[i],
                          isAdmin: true,
                          onEdit: () =>
                              _showRoomDialog(context, room: rooms.rooms[i]),
                          onDelete: () async {
                            final ok = await context
                                .read<RoomProvider>()
                                .deleteRoom(rooms.rooms[i].id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                content: Text(ok
                                    ? 'Kamar dihapus'
                                    : 'Gagal menghapus'),
                                backgroundColor:
                                    ok ? AppTheme.success : AppTheme.error,
                              ));
                            }
                          },
                        ),
                      ),
                      childCount: rooms.rooms.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

