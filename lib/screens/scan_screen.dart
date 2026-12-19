import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/classifier_service.dart';
import '../services/shelf_life.dart';

class ScanScreen extends StatefulWidget {
  final VoidCallback onClose;
  const ScanScreen({super.key, required this.onClose});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _cam;
  final _clf = ClassifierService();
  XFile? _shot;
  ShelfInfo? _info;
  bool _busy = false, _torch = false, _isInitializing = false;
  bool _cameraNeedsSettings = false, _cameraPermissionDenied = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCam();
  }

  Future<void> _initCam() async {
    if (_isInitializing) return;
    setState(() {
      _isInitializing = true;
      _error = null;
      _cameraNeedsSettings = false;
      _cameraPermissionDenied = false;
    });
    CameraController? controller;
    try {
      var permission = await Permission.camera.status;
      if (permission.isDenied) {
        permission = await Permission.camera.request();
      }
      if (!permission.isGranted) {
        if (!mounted) return;
        setState(() {
          _cameraNeedsSettings =
              permission.isPermanentlyDenied || permission.isRestricted;
          _cameraPermissionDenied = true;
          _error = _cameraNeedsSettings
              ? 'Izin kamera diblokir. Buka pengaturan aplikasi dan izinkan Kamera.'
              : 'Akses kamera belum diizinkan. Tekan "Izinkan Kamera" untuk mencoba lagi.';
        });
        return;
      }

      final cams = await availableCameras();
      if (cams.isEmpty) {
        throw StateError('Tidak ada kamera yang tersedia di perangkat ini.');
      }
      controller = CameraController(cams.first, ResolutionPreset.high,
          enableAudio: false);
      await controller.initialize();
      if (!mounted) return;
      setState(() => _cam = controller);
      controller = null;
    } on CameraException catch (e) {
      if (!mounted) return;
      final permissionError = e.code.toLowerCase().contains('permission');
      setState(() {
        _cameraNeedsSettings = permissionError;
        _cameraPermissionDenied = permissionError;
        _error = permissionError
            ? 'Akses kamera ditolak. Izinkan kamera melalui pengaturan aplikasi.'
            : 'Kamera tidak bisa dibuka: ${e.description ?? e.code}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Kamera tidak bisa dibuka: $e');
    } finally {
      await controller?.dispose();
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _openCameraSettings() async {
    final opened = await openAppSettings();
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan aplikasi tidak dapat dibuka.')),
      );
    }
  }

  @override
  void dispose() {
    _cam?.dispose();
    _clf.dispose();
    super.dispose();
  }

  Future<void> _snap() async {
    if (_cam == null || _busy) return;
    setState(() => _busy = true);
    try {
      final f = await _cam!.takePicture();
      final r = await _clf.classify(File(f.path));
      setState(() {
        _shot = f;
        _info = r == null ? null : ShelfLife.lookup(r.label);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal scan: $e')));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _retake() => setState(() {
        _shot = null;
        _info = null;
      });

  Future<void> _addToList() async {
    final i = _info;
    if (i == null) return;
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    await state.addItem(FoodItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: i.name, amount: 1, unit: 'Buah', category: i.category,
      emoji: i.emoji,
      expiry: DateTime.now().add(Duration(days: i.fridge)),
      createdAt: DateTime.now(), // 🔴 TAMBAHAN
    ));
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Data ${i.name} berhasil masuk ke stok!'),
        backgroundColor: C.teal,
        behavior: SnackBarBehavior.floating,
      ),
    );
    _retake();
    state.generateAi(focus: i.name).then((_) {
      if (!mounted || state.aiError == null) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Resep AI gagal dibuat: ${state.aiError}'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Widget _chip(String t, {double size = 11}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.black54, borderRadius: BorderRadius.circular(16)),
        child: Text(t,
            style: ts(size: size, color: Colors.white, w: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    final c = _cam;
    return Container(
      color: Colors.black,
      child: Stack(fit: StackFit.expand, children: [
        if (_shot != null)
          Image.file(File(_shot!.path), fit: BoxFit.cover)
        else if (c != null && c.value.isInitialized)
          ClipRect(
              child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                      width: c.value.previewSize!.height,
                      height: c.value.previewSize!.width,
                      child: CameraPreview(c))))
        else
          const SizedBox.expand(),
        // frame
        Positioned.fill(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 130, 30, 200),
                child: CustomPaint(painter: _Corners()))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _round(Icons.close, widget.onClose),
                _chip('● MobileNet AI Mode: ON'),
                _round(Icons.bolt, () async {
                  _torch = !_torch;
                  await _cam
                      ?.setFlashMode(_torch ? FlashMode.torch : FlashMode.off);
                }),
              ]),
              const Spacer(),
              if (_info != null) ...[
                _chip('1 ${_info!.name}', size: 13),
                const SizedBox(height: 6),
                _chip('Kadaluarsa: ${_info!.fridge} hari penyimpanan kulkas'),
                const SizedBox(height: 6),
                _chip('${_info!.room} hari penyimpanan suhu ruangan'),
              ] else if (_shot != null)
                _chip('Makanan tidak dikenali, coba Inputasi Manual'),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                GestureDetector(
                    onTap: _retake, child: _chip('Ambil Ulang Foto')),
                GestureDetector(
                  onTap: _snap,
                  child: Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                          color: Colors.white70, shape: BoxShape.circle),
                      child: _busy
                          ? const Padding(
                              padding: EdgeInsets.all(18),
                              child: CircularProgressIndicator(strokeWidth: 3))
                          : null),
                ),
                GestureDetector(
                    onTap: _addToList, child: _chip('Masukkan Daftar')),
              ]),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                GestureDetector(
                    onTap: () => showAddItemSheet(context),
                    child: _chip('Inputasi Manual')),
                const SizedBox(width: 14),
                GestureDetector(
                    onTap: () => showDialog(
                        context: context,
                        builder: (_) => const AlertDialog(
                            title: Text('Panduan Inputasi'),
                            content: Text(
                                '1. Taruh satu makanan di bidang polos.\n2. Pastikan cahaya cukup.\n3. Tekan tombol bulat.\n4. Cek hasil, lalu Masukkan Daftar.'))),
                    child: _chip('Panduan Inputasi')),
              ]),
              const SizedBox(height: 8),
            ]),
          ),
        ),
        if (_shot == null && (c == null || !c.value.isInitialized))
          // Keep permission actions above the full-screen camera controls.
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isInitializing)
                    const CircularProgressIndicator(color: Colors.white)
                  else
                    const Icon(Icons.no_photography,
                        color: Colors.white70, size: 42),
                  const SizedBox(height: 16),
                  Text(
                    _error ?? 'Membuka kamera...',
                    textAlign: TextAlign.center,
                    style: ts(color: Colors.white),
                  ),
                  if (!_isInitializing && _error != null) ...[
                    const SizedBox(height: 16),
                    if (_cameraNeedsSettings)
                      ElevatedButton(
                        onPressed: _openCameraSettings,
                        child: const Text('Buka Pengaturan'),
                      )
                    else if (_cameraPermissionDenied)
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          ElevatedButton(
                            onPressed: _initCam,
                            child: const Text('Izinkan Kamera'),
                          ),
                          TextButton(
                            onPressed: _openCameraSettings,
                            child: const Text('Pengaturan'),
                          ),
                        ],
                      )
                    else
                      ElevatedButton(
                        onPressed: _initCam,
                        child: const Text('Coba Lagi'),
                      ),
                  ],
                ],
              ),
            ),
          ),
      ]),
    );
  }

  Widget _round(IconData i, VoidCallback f) => GestureDetector(
      onTap: f,
      child: CircleAvatar(
          radius: 14,
          backgroundColor: Colors.white,
          child: Icon(i, size: 18, color: C.teal)));
}

class _Corners extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const l = 50.0;
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (s.width, 0.0, -1.0, 1.0),
      (0.0, s.height, 1.0, -1.0),
      (s.width, s.height, -1.0, -1.0)
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), p);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

void showAddItemSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const _AddItemForm(),
  );
}

class _AddItemForm extends StatefulWidget {
  const _AddItemForm();

  @override
  State<_AddItemForm> createState() => _AddItemFormState();
}

class _AddItemFormState extends State<_AddItemForm> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Lain-lain';

  final List<String> _categories = [
    'Sayuran',
    'Buah',
    'Protein',
    'Olahan Susu',
    'Tepung',
    'Karbohidrat',
    'Bumbu',
    'Lain-lain'
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text('Input Manual Stok',
                  style: ts(size: 18, w: FontWeight.w900)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nama Makanan (cth: Telur, Apel)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah (cth: 1, 2, 500)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Kategori',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
              items: _categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedCategory = val!);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: C.teal,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final name = _nameController.text.trim();
                  final amount =
                      int.tryParse(_amountController.text.trim()) ?? 1;

                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Nama makanan tidak boleh kosong!')));
                    return;
                  }

                  await context.read<AppState>().addItem(FoodItem(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        name: name,
                        amount: amount,
                        unit: 'Buah',
                        category: _selectedCategory,
                        emoji: '🍽️',
                        expiry: DateTime.now().add(const Duration(days: 7)),
                        createdAt: DateTime.now(), // 🔴 TAMBAHAN
                      ));

                  if (context.mounted) {
                    Navigator.pop(context);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Data $name berhasil masuk ke stok!'),
                        backgroundColor: C.teal,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                child: const Text('SIMPAN KE STOK',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
