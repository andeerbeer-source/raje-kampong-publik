import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class BerandaScreen extends StatefulWidget {
  final Function(String? kode) onCariTiket;
  final VoidCallback onKirimBaru;
  final VoidCallback onBukaInfo;

  const BerandaScreen({
    super.key,
    required this.onCariTiket,
    required this.onKirimBaru,
    required this.onBukaInfo,
  });

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final TextEditingController _cariCtrl = TextEditingController();

  Future<void> _bukaUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka tautan')),
        );
      }
    }
  }

  @override
  void dispose() {
    _cariCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Si Raje Kampong',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER BANNER
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00695C), Color(0xFF009688)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                children: [
                  Text(
                    'RAJE KAMPONG',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    '(Rakyat Jage Kampong)',
                    style: TextStyle(
                      color: Color(0xFFFFEB3B),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Bersama Wakil Rakyat Menjage Kampong On-Line\nDPRD Kabupaten Belitung Timur',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // KOTAK PENCARIAN TIKET CEPAT
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lacak Status Pengaduan / Aspirasi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF00695C),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _cariCtrl,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    hintText: 'Masukkan ID / Kode Tiket...',
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onSubmitted: (value) {
                                    widget.onCariTiket(value.trim());
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD32F2F),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                ),
                                onPressed: () {
                                  final kode = _cariCtrl.text.trim();
                                  widget.onCariTiket(
                                    kode.isEmpty ? null : kode,
                                  );
                                },
                                icon: const Icon(Icons.search, size: 18),
                                label: const Text('CARI'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // TOMBOL AKSI UTAMA
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00796B),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: widget.onKirimBaru,
                          icon: const Icon(Icons.edit_document),
                          label: const Text('Kirim Pengaduan'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF00796B),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Color(0xFF00796B)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: widget.onBukaInfo,
                          icon: const Icon(Icons.rule),
                          label: const Text('Alur & Syarat'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // VIDEO TUTORIAL CARD
                  Card(
                    color: Colors.teal.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.red,
                        child: Icon(Icons.play_arrow, color: Colors.white),
                      ),
                      title: const Text(
                        'Video Tutorial Raje Kampong',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Panduan penggunaan Set DPRD Beltim',
                      ),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () => _bukaUrl(
                        'https://rajekampong.dprd.beltim.go.id/beranda',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // INFORMASI REPRESENTASI, ASPIRASI & PENGADUAN
                  _buildInfoBox(
                    'Fungsi Representasi',
                    'Pasal 72 huruf g dan Pasal 81 huruf j UU No. 17 Tahun 2014 tentang MD3 serta Keputusan DPRD Kabupaten Belitung Timur menyatakan bahwa DPRD bertugas menyerap, menghimpun, menampung, dan menindaklanjuti aspirasi masyarakat.',
                  ),
                  _buildInfoBox(
                    'Aspirasi',
                    'Aspirasi adalah keinginan kuat dari masyarakat yang disampaikan kepada DPRD dalam bentuk pernyataan sikap, pendapat, harapan, kritikan, masukan, dan saran terkait tugas, fungsi, dan kewenangan DPRD.',
                  ),
                  _buildInfoBox(
                    'Pengaduan',
                    'Pengaduan adalah ungkapan rasa tidak senang, ketidakpuasan, atau keluhan yang disampaikan kepada DPRD atas suatu permasalahan terkait fungsi pengawasan pelaksanaan Perda, APBD, dan kebijakan Pemerintah Daerah.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF00695C),
              ),
            ),
            const Divider(),
            Text(
              content,
              textAlign: TextAlign.justify,
              style: const TextStyle(fontSize: 13.5, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
