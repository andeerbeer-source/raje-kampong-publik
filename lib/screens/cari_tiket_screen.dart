
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'form_pengaduan_screen.dart';

class CariTiketScreen extends StatefulWidget {
  final String? initialKode;

  const CariTiketScreen({super.key, this.initialKode});

  @override
  State<CariTiketScreen> createState() => _CariTiketScreenState();
}

class _CariTiketScreenState extends State<CariTiketScreen> {
  final TextEditingController _kodeCtrl = TextEditingController();
  Map<String, dynamic>? _hasilData;
  List<String> _riwayatTiket = [];
  bool _loading = false;
  bool _deleting = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
    final kode = widget.initialKode?.trim() ?? '';
    if (kode.isNotEmpty) {
      _kodeCtrl.text = kode;
      _cariTiket(kode);
    }
  }

  @override
  void didUpdateWidget(covariant CariTiketScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final kode = widget.initialKode?.trim() ?? '';
    if (kode.isNotEmpty && kode != oldWidget.initialKode) {
      _kodeCtrl.text = kode;
      _cariTiket(kode);
    }
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatRiwayat() async {
    final list = await ApiService.ambilRiwayatTiket();
    if (mounted) setState(() => _riwayatTiket = list);
  }

  Future<void> _cariTiket(String kode) async {
    final query = kode.trim();
    if (query.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      final data = await ApiService.cariPengaduan(query);
      await _muatRiwayat();
      if (!mounted) return;
      setState(() {
        _hasilData = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasilData = null;
        _errorMsg = e.toString().replaceAll('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _bukaEdit() async {
    final data = _hasilData;
    if (data == null) return;
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPengaduanScreen(existingData: data),
      ),
    );
    if (updated == true && mounted) {
      final kode = (data['kode'] ?? '').toString();
      if (kode.isNotEmpty) _cariTiket(kode);
    }
  }

  Future<void> _konfirmasiHapus() async {
    final data = _hasilData;
    if (data == null || _deleting) return;
    final kode = (data['kode'] ?? '').toString();

    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengaduan?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus pengaduan dengan tiket $kode? Data yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;
    final id = int.tryParse((data['id'] ?? '').toString());
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID pengaduan tidak valid.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _deleting = true);
    try {
      final msg = await ApiService.hapusPengaduan(id, kode);
      await _muatRiwayat();
      if (!mounted) return;
      setState(() {
        _hasilData = null;
        _kodeCtrl.clear();
        _errorMsg = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Status Pengaduan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Masukkan Kode Tiket Pengaduan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _kodeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _cariTiket,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: ASP-20261128-XXXXXX',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                        ),
                        onPressed: _loading ? null : () => _cariTiket(_kodeCtrl.text),
                        child: const Text('Cari'),
                      ),
                    ],
                  ),
                  if (_riwayatTiket.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Riwayat Tiket Anda:',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _riwayatTiket.map((kode) {
                        return ActionChip(
                          label: Text(kode, style: const TextStyle(fontSize: 12)),
                          onPressed: _loading
                              ? null
                              : () {
                                  _kodeCtrl.text = kode;
                                  _cariTiket(kode);
                                },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(),
              ),
            ),
          if (_errorMsg != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ),
            ),
          if (_hasilData != null && !_loading) ...[
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00796B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Tiket: ${_hasilData!['kode'] ?? '-'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _detailItem('Nama Pengirim', _hasilData!['nama_pengirim']),
                    _detailItem('Jenis Kelamin', _hasilData!['jenis_kelamin']),
                    _detailItem('Alamat', _hasilData!['alamat']),
                    _detailItem('No. Telepon', _hasilData!['telepon']),
                    _detailItem('Pekerjaan', _hasilData!['pekerjaan']),
                    _detailItem('Ditujukan Kepada', _hasilData!['nama_tujuan'] ?? '-'),
                    _detailItem('Bidang Urusan', _hasilData!['nama_bidang'] ?? '-'),
                    _detailItem('Tanggal Pengaduan', _hasilData!['tgl_pengaduan']),
                    const Divider(),
                    const Text(
                      'Isi Pengaduan / Aspirasi:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text((_hasilData!['isi'] ?? '-').toString()),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Jawaban / Tindak Lanjut:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.lightBlue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.lightBlue.shade200),
                      ),
                      child: Text(
                        (_hasilData!['jawaban'] != null &&
                                _hasilData!['jawaban'].toString().trim().isNotEmpty)
                            ? _hasilData!['jawaban'].toString()
                            : 'Tanggapan akan segera kami proses, harap menunggu konfirmasi selanjutnya.',
                      ),
                    ),
                    if (_hasilData!['photo_full_url'] != null &&
                        _hasilData!['photo_full_url'].toString().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Lampiran Foto:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _hasilData!['photo_full_url'].toString(),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Text(
                            'Lampiran foto tidak dapat ditampilkan.',
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (_hasilData!['bisa_diedit'] == true)
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade700,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _bukaEdit,
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit Pengaduan'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade700,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _deleting ? null : _konfirmasiHapus,
                              icon: _deleting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.delete),
                              label: const Text('Hapus'),
                            ),
                          ),
                        ],
                      )
                    else
                      const Text(
                        '* Pengaduan yang sudah mendapat tanggapan tidak dapat diubah atau dihapus.',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailItem(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              (value ?? '-').toString(),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
