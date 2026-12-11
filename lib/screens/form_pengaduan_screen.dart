import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

class FormPengaduanScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  final Function(String kodeBaru)? onSuksesKirim;

  const FormPengaduanScreen({
    super.key,
    this.existingData,
    this.onSuksesKirim,
  });

  @override
  State<FormPengaduanScreen> createState() => _FormPengaduanScreenState();
}

class _FormPengaduanScreenState extends State<FormPengaduanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _desaCtrl = TextEditingController();
  final _kecamatanCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _pekerjaanCtrl = TextEditingController();
  final _isiCtrl = TextEditingController();

  String? _jenisKelamin;
  int? _tujuanId;
  int? _bidangId;

  File? _fileKtp;
  File? _filePhoto;

  List<dynamic> _listTujuan = [];
  List<dynamic> _listBidang = [];
  bool _loadingReferensi = true;
  bool _submitting = false;

  bool get isEditMode => widget.existingData != null;

  @override
  void initState() {
    super.initState();
    _isiDataAwalJikaEdit();
    _muatReferensi();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nikCtrl.dispose();
    _alamatCtrl.dispose();
    _desaCtrl.dispose();
    _kecamatanCtrl.dispose();
    _teleponCtrl.dispose();
    _pekerjaanCtrl.dispose();
    _isiCtrl.dispose();
    super.dispose();
  }

  void _isiDataAwalJikaEdit() {
    if (!isEditMode) return;
    final d = widget.existingData!;
    _namaCtrl.text = (d['nama_pengirim'] ?? '').toString();
    _nikCtrl.text = (d['nik'] ?? '').toString();
    _alamatCtrl.text = (d['alamat'] ?? '').toString();
    _desaCtrl.text = (d['desa'] ?? '').toString();
    _kecamatanCtrl.text = (d['kecamatan'] ?? '').toString();
    _teleponCtrl.text = (d['telepon'] ?? '').toString();
    _pekerjaanCtrl.text = (d['pekerjaan'] ?? '').toString();
    _isiCtrl.text = (d['isi'] ?? '').toString();

    final jk = (d['jenis_kelamin'] ?? '').toString().toLowerCase();
    if (jk == 'pria') _jenisKelamin = 'Pria';
    if (jk == 'wanita') _jenisKelamin = 'Wanita';

    _tujuanId = int.tryParse((d['tujuan_id'] ?? '').toString());
    _bidangId = int.tryParse((d['bidang_id'] ?? '').toString());
  }

  Future<void> _muatReferensi() async {
    try {
      final ref = await ApiService.getReferensi();
      if (!mounted) return;
      setState(() {
        _listTujuan = ref['tujuan'] is List ? ref['tujuan'] : [];
        _listBidang = ref['bidang'] is List ? ref['bidang'] : [];
        _loadingReferensi = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingReferensi = false);
    }
  }

  Future<void> _pilihGambar(bool isKtp) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil Foto dari Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );

    if (picked == null) return;

    final file = File(picked.path);
    final sizeInBytes = await file.length();
    if (sizeInBytes > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ukuran file maksimal 5 MB!')),
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      if (isKtp) {
        _fileKtp = file;
      } else {
        _filePhoto = file;
      }
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (!isEditMode && _fileKtp == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto KTP/SIM wajib diunggah!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    final fields = <String, String>{
      'nama_pengirim': _namaCtrl.text.trim(),
      'nik': _nikCtrl.text.trim(),
      'jenis_kelamin': _jenisKelamin ?? 'Pria',
      'alamat': _alamatCtrl.text.trim(),
      'desa': _desaCtrl.text.trim(),
      'kecamatan': _kecamatanCtrl.text.trim(),
      'telepon': _teleponCtrl.text.trim(),
      'pekerjaan': _pekerjaanCtrl.text.trim(),
      'isi': _isiCtrl.text.trim(),
    };

    if (_tujuanId != null) fields['tujuan_id'] = _tujuanId.toString();
    if (_bidangId != null) fields['bidang_id'] = _bidangId.toString();

    try {
      if (isEditMode) {
        final id = int.tryParse((widget.existingData!['id'] ?? '').toString());
        if (id == null) throw Exception('ID pengaduan tidak valid.');

        final res = await ApiService.updatePengaduan(
          id: id,
          fields: fields,
          fileKtp: _fileKtp,
          filePhoto: _filePhoto,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Berhasil diperbarui')),
        );
        Navigator.pop(context, true);
      } else {
        final res = await ApiService.kirimPengaduan(
          fields: fields,
          fileKtp: _fileKtp!,
          filePhoto: _filePhoto,
        );
        final data = res['data'];
        final kodeBaru = data is Map ? (data['kode'] ?? '').toString() : '';
        if (kodeBaru.isEmpty) {
          throw Exception('Pengaduan terkirim, tetapi kode tiket tidak diterima.');
        }
        if (!mounted) return;

        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Flexible(child: Text('Pengaduan Terkirim')),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simpan kode tiket berikut untuk melacak, mengedit, atau menghapus pengaduan Anda:',
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.teal),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          kodeBaru,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF00695C),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Salin kode tiket',
                        icon: const Icon(Icons.copy, size: 20),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: kodeBaru));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kode tiket disalin!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Lihat Detail Tiket'),
              ),
            ],
          ),
        );

        if (!mounted) return;
        _formKey.currentState!.reset();
        _namaCtrl.clear();
        _nikCtrl.clear();
        _alamatCtrl.clear();
        _desaCtrl.clear();
        _kecamatanCtrl.clear();
        _teleponCtrl.clear();
        _pekerjaanCtrl.clear();
        _isiCtrl.clear();
        setState(() {
          _jenisKelamin = null;
          _tujuanId = null;
          _bidangId = null;
          _fileKtp = null;
          _filePhoto = null;
        });
        widget.onSuksesKirim?.call(kodeBaru);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Pengaduan' : 'Kirim Pengaduan / Aspirasi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildInput(_namaCtrl, 'Nama Pengirim *', required: true),
            _buildInput(_nikCtrl, 'NIK (Opsional)', keyboardType: TextInputType.number),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String>(
                value: _jenisKelamin,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin *',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Pria', child: Text('Pria')),
                  DropdownMenuItem(value: 'Wanita', child: Text('Wanita')),
                ],
                onChanged: (val) => setState(() => _jenisKelamin = val),
                validator: (val) => val == null ? 'Pilih jenis kelamin' : null,
              ),
            ),
            _buildInput(_alamatCtrl, 'Alamat Lengkap *', required: true),
            _buildInput(_desaCtrl, 'Desa / Kelurahan (Opsional)'),
            _buildInput(_kecamatanCtrl, 'Kecamatan (Opsional)'),
            _buildInput(
              _teleponCtrl,
              'Nomor Telepon / WhatsApp *',
              required: true,
              keyboardType: TextInputType.phone,
            ),
            _buildInput(_pekerjaanCtrl, 'Pekerjaan *', required: true),
            _buildInput(
              _isiCtrl,
              'Isi Pengaduan / Aspirasi *',
              required: true,
              maxLines: 5,
            ),
            _buildUploadCard(
              title: isEditMode
                  ? 'Ganti Foto KTP/SIM (Opsional)'
                  : 'Foto KTP/SIM * (Wajib, Maks 5 MB)',
              file: _fileKtp,
              onTap: () => _pilihGambar(true),
            ),
            _buildUploadCard(
              title: 'Lampiran Foto Lainnya (Opsional, Maks 5 MB)',
              file: _filePhoto,
              onTap: () => _pilihGambar(false),
            ),
            if (_loadingReferensi)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: DropdownButtonFormField<int>(
                  value: _listTujuan.any(
                    (e) => int.tryParse((e['id'] ?? '').toString()) == _tujuanId,
                  )
                      ? _tujuanId
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Ditujukan Kepada',
                    border: OutlineInputBorder(),
                  ),
                  items: _listTujuan.map<DropdownMenuItem<int>>((item) {
                    final id = int.tryParse((item['id'] ?? '').toString());
                    return DropdownMenuItem<int>(
                      value: id,
                      child: Text((item['nama_tujuan'] ?? '-').toString()),
                    );
                  }).where((item) => item.value != null).toList(),
                  onChanged: (val) => setState(() => _tujuanId = val),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: DropdownButtonFormField<int>(
                  value: _listBidang.any(
                    (e) => int.tryParse((e['id'] ?? '').toString()) == _bidangId,
                  )
                      ? _bidangId
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Bidang Urusan',
                    border: OutlineInputBorder(),
                  ),
                  items: _listBidang.map<DropdownMenuItem<int>>((item) {
                    final id = int.tryParse((item['id'] ?? '').toString());
                    return DropdownMenuItem<int>(
                      value: id,
                      child: Text((item['nama_bidang'] ?? '-').toString()),
                    );
                  }).where((item) => item.value != null).toList(),
                  onChanged: (val) => setState(() => _bidangId = val),
                ),
              ),
            ],
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  foregroundColor: Colors.white,
                ),
                onPressed: _submitting ? null : _submitForm,
                icon: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _submitting
                      ? 'Mengirim Data...'
                      : (isEditMode ? 'Simpan Perubahan' : 'Simpan Pengaduan'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(
    TextEditingController ctrl,
    String label, {
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          alignLabelWithHint: maxLines > 1,
        ),
        validator: required
            ? (val) => (val == null || val.trim().isEmpty)
                ? '$label wajib diisi'
                : null
            : null,
      ),
    );
  }

  Widget _buildUploadCard({
    required String title,
    required File? file,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            if (file != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.upload_file),
              label: Text(file == null ? 'Pilih / Ambil Foto' : 'Ganti Foto'),
            ),
          ],
        ),
      ),
    );
  }
}
