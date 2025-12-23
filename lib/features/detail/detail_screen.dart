import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../data/models/jig.dart';
import 'detail_controller.dart';

class DetailScreen extends ConsumerStatefulWidget {
  const DetailScreen({super.key, required this.jig});

  final Jig jig;

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  final _qtyController = TextEditingController();
  bool _isAuthorized = false;
  String? _authError;

  static const _exportPassword = '8989'; // TODO: thay bằng cơ chế bảo mật phù hợp

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(detailControllerProvider(widget.jig));
    final notifier = ref.read(detailControllerProvider(widget.jig).notifier);
    final isDisabled = state.jig.quantity == 0 || state.isLoading;
    final isLowStock = state.jig.safetyInventory != null &&
        state.jig.quantity <= state.jig.safetyInventory!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Jig'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Tên Jig', state.jig.name),
            _infoRow('Code Jig', state.jig.code),
            _infoRow('Vị trí', state.jig.location),
            _infoRow(
              'Số lượng tồn',
              state.jig.quantity.toString(),
              highlight: state.jig.quantity == 0 || isLowStock,
            ),
            _infoRow(
                'Tồn an toàn',
                state.jig.safetyInventory != null
                    ? state.jig.safetyInventory.toString()
                    : '-'),
            _infoRow('Ghi chú', state.jig.note ?? '-'),
            _infoRow('Supply', state.jig.vendor ?? '-'),
            if (isLowStock)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  'Cảnh báo: tồn ≤ tồn an toàn',
                  style: TextStyle(color: Colors.orange.shade700),
                ),
              ),
            const SizedBox(height: 12),
            if (state.jig.imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  state.jig.imageBytes!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _imagePlaceholder('Không hiển thị được ảnh'),
                ),
              )
            else if (state.jig.imageUrl != null &&
                state.jig.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  state.jig.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _imagePlaceholder('Không tải được ảnh'),
                ),
              )
            else
              _imagePlaceholder('Ảnh'),
            const SizedBox(height: 16),
            if (!_isAuthorized) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showPasswordDialog,
                  icon: const Icon(Icons.lock_open),
                  label: const Text('Nhập mật khẩu để xuất'),
                ),
              ),
              if (_authError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _authError!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ] else ...[
              TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Nhập số lượng lấy',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isDisabled
                      ? null
                      : () {
                          final qty = int.tryParse(_qtyController.text) ?? -1;
                          notifier.exportQuantity(qty);
                        },
                  child: state.isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(state.jig.quantity == 0 ? 'Jig đã hết' : 'Xuất'),
                ),
              ),
            ],
            if (state.message != null) ...[
              const SizedBox(height: 8),
              Text(
                state.message!,
                style: const TextStyle(color: Colors.green),
              ),
            ],
            if (state.error != null) ...[
              const SizedBox(height: 8),
              Text(
                state.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: highlight ? Colors.red : null,
                fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder(String text) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(text),
    );
  }

  Future<void> _showPasswordDialog() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Nhập mật khẩu'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Mật khẩu xuất',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }


    if (ok == true) {
      if (controller.text == _exportPassword) {
        setState(() {
          _isAuthorized = true;
          _authError = null;
        });
      } else {
        setState(() {
          _authError = 'Mật khẩu không đúng';
        });
      }
    }
  }
}

