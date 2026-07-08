import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/payment_model.dart';
import '../providers/payment_provider.dart';
import '../theme/app_theme.dart';
import '../services/api_client.dart';

class PaymentCard extends StatefulWidget {
  final PaymentModel payment;
  final bool showUploadButton;
  final bool showVerifyButton;

  const PaymentCard({
    super.key,
    required this.payment,
    this.showUploadButton = false,
    this.showVerifyButton = false,
  });

  @override
  State<PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends State<PaymentCard> {
  bool _isUploading = false;
  bool _isVerifying = false;

  Color get _statusColor =>
      widget.payment.isPaid ? AppTheme.success : AppTheme.warning;
  String get _statusLabel => widget.payment.isPaid ? 'Lunas' : 'Belum Lunas';

  Future<void> _uploadProof(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (picked == null) return;
    if (!context.mounted) return;

    setState(() => _isUploading = true);
    try {
      // readAsBytes() works on BOTH web (Chrome) and mobile
      final bytes = await picked.readAsBytes();
      final fileName = picked.name.isNotEmpty ? picked.name : 'payment_proof.jpg';

      final ok = await context
          .read<PaymentProvider>()
          .uploadProof(widget.payment.id, fileName, bytes);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok
              ? '✅ Bukti pembayaran berhasil diupload!'
              : '❌ Gagal upload bukti. Pastikan ukuran file kurang dari 4MB.'),
          backgroundColor: ok ? AppTheme.success : AppTheme.error,
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('❌ Terjadi kesalahan saat memilih gambar.'),
          backgroundColor: AppTheme.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _verify(BuildContext context) async {
    setState(() => _isVerifying = true);
    final ok =
        await context.read<PaymentProvider>().verifyPayment(widget.payment.id);
    if (mounted) setState(() => _isVerifying = false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? '✅ Pembayaran diverifikasi!' : '❌ Gagal verifikasi'),
        backgroundColor: ok ? AppTheme.success : AppTheme.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _statusColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tagihan ${widget.payment.billingMonth}',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (widget.payment.booking?.room != null)
                    Text(
                      'Kamar ${widget.payment.booking!.room!.number}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                      color: _statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currency.format(widget.payment.amount),
            style: const TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          if (widget.payment.hasProof) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.image_outlined,
                    size: 14, color: AppTheme.success),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => _showProof(context),
                  child: const Text(
                    'Bukti pembayaran tersedia → Lihat',
                    style: TextStyle(
                        color: AppTheme.success,
                        fontSize: 12,
                        decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ],
          if (widget.showUploadButton && !widget.payment.isPaid) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isUploading ? null : () => _uploadProof(context),
                icon: _isUploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.upload_rounded, size: 18),
                label: Text(widget.payment.hasProof
                    ? 'Ganti Bukti Bayar'
                    : (_isUploading ? 'Mengupload...' : 'Upload Bukti Bayar')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
          if (widget.showVerifyButton && !widget.payment.isPaid && widget.payment.hasProof) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isVerifying ? null : () => _verify(context),
                icon: _isVerifying
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Icon(Icons.verified_outlined, size: 18),
                label: Text(_isVerifying ? 'Memverifikasi...' : 'Tandai Lunas'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showProof(BuildContext context) {
    final imageUrl =
        '${ApiClient.baseUrl}/files/${widget.payment.paymentProof}?t=${DateTime.now().millisecondsSinceEpoch}';
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bukti Pembayaran',
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close,
                        color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _NetworkImageBytes(imageUrl: imageUrl),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NetworkImageBytes extends StatefulWidget {
  final String imageUrl;
  const _NetworkImageBytes({required this.imageUrl});

  @override
  State<_NetworkImageBytes> createState() => _NetworkImageBytesState();
}

class _NetworkImageBytesState extends State<_NetworkImageBytes> {
  Uint8List? _bytes;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchImage();
  }

  Future<void> _fetchImage() async {
    try {
      final response = await Dio().get(
        widget.imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      if (mounted) {
        setState(() {
          _bytes = Uint8List.fromList(response.data);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _errorMsg = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMsg != null) {
      return Container(
        height: 200,
        color: AppTheme.bgCardLight,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text('Error: $_errorMsg\nURL: ${widget.imageUrl}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
          ),
        ),
      );
    }
    if (_bytes == null) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Image.memory(
      _bytes!,
      fit: BoxFit.contain,
    );
  }
}

