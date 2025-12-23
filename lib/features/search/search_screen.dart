import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/models/jig.dart';

import '../../core/router/app_router.dart';
import 'search_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with WidgetsBindingObserver, RouteAware {
  static const _maxCodeLength = 50;

  final _codeController = TextEditingController();
  final _scannerController = MobileScannerController(
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _isScanning = true;
  bool _isHandlingScan = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final route = ModalRoute.of(context);
      if (route is PageRoute) {
        routeObserver.subscribe(this, route);
      }
    });
    _scannerController.start();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _codeController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleSearch() async {
    if (_isHandlingScan) return;
    _isHandlingScan = true;
    final notifier = ref.read(searchControllerProvider.notifier);
    final normalized = _clampCode(_codeController.text.trim());
    _codeController.text = normalized;
    Jig? jig;
    try {
      jig = await notifier.searchByCode(normalized);
      if (!mounted) return;
      if (jig != null) {
        await context.push('/detail', extra: jig);
        if (mounted) _restartScanner();
      }
    } finally {
      _isHandlingScan = false;
      if (jig == null && mounted) {
        _restartScanner();
      }
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isHandlingScan) return;
    final barcode = capture.barcodes.isNotEmpty ? capture.barcodes.first : null;
    final raw = barcode?.rawValue;
    if (raw == null || raw.isEmpty) return;
    final clamped = _clampCode(raw);
    if (mounted) {
      setState(() {
        _isScanning = false;
        _codeController.text = clamped;
      });
    }
    ref.read(searchControllerProvider.notifier).setLastScanned(clamped);
    _scannerController.stop();
    _handleSearch();
  }

  String _clampCode(String value) {
    return value.length > _maxCodeLength
        ? value.substring(0, _maxCodeLength)
        : value;
  }

  void _restartScanner() {
    _isHandlingScan = false;
    if (mounted) {
      setState(() {
        _isScanning = true;
      });
    }
    Future<void>.delayed(const Duration(milliseconds: 150), () {
      if (mounted && _isScanning) {
        _scannerController.start();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isScanning) {
      _scannerController.start();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _scannerController.stop();
    }
  }

  @override
  void didPopNext() {
    _restartScanner();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm vật tư'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quét mã QR hoặc nhập code vật tư',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildScannerCard(state.lastScanned),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              maxLength: _maxCodeLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              inputFormatters: [
                LengthLimitingTextInputFormatter(_maxCodeLength),
              ],
              decoration: const InputDecoration(
                labelText: 'Nhập code vật tư',
                hintText: 'VD: VT001',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading ? null : _handleSearch,
                child: state.isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Tìm kiếm'),
              ),
            ),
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

  Widget _buildScannerCard(String? lastScanned) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quét QR'),
            AspectRatio(
              aspectRatio: 1.3,
              child: _isScanning
                  ? MobileScanner(
                      controller: _scannerController,
                      onDetect: _onDetect,
                    )
                  : Container(
                      alignment: Alignment.center,
                      color: Colors.grey.shade200,
                      child: const Text('Bật quét để dùng camera'),
                    ),
            ),
            if (lastScanned != null) ...[
              const SizedBox(height: 8),
              Text('Đã quét: $lastScanned'),
            ],
          ],
        ),
      ),
    );
  }
}

