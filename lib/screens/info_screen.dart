
import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Alur & Persyaratan'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Color(0xFFFFEB3B),
            tabs: [
              Tab(text: 'Alur Pengaduan'),
              Tab(text: 'Persyaratan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildStepCard(
                  '1',
                  'Buka Menu Kirim Pengaduan',
                  'Pilih tab "Kirim Aduan" di menu bagian bawah aplikasi Si Raje Kampong.',
                ),
                _buildStepCard(
                  '2',
                  'Isi Identitas Pengirim',
                  'Wajib mengisi Nama, Jenis Kelamin, Alamat Domisili, Nomor Telepon/WA aktif, Pekerjaan, serta mengunggah Foto KTP/SIM.',
                ),
                _buildStepCard(
                  '3',
                  'Pilih Maksud & Tujuan',
                  'Pilih tujuan pengaduan kepada Pimpinan DPRD (Ketua/Wakil Ketua) atau Anggota DPRD serta Bidang Urusan terkait.',
                ),
                _buildStepCard(
                  '4',
                  'Uraikan Substansi Permasalahan',
                  'Tuliskan uraian permasalahan atau aspirasi secara jelas dan lengkap. Anda juga dapat melampirkan foto pendukung.',
                ),
                _buildStepCard(
                  '5',
                  'Simpan Kode Tiket & Pantau Progres',
                  'Setelah dikirim, sistem akan menerbitkan Kode Tiket (ASP-...) dan mengirimkan konfirmasi via WhatsApp. Gunakan kode tiket di menu "Cek Tiket" untuk memantau balasan DPRD.',
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hal-Hal Yang Harus Diperhatikan Dalam Penyampaian Aspirasi/Pengaduan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF00695C),
                          ),
                        ),
                        Divider(height: 24),
                        Text(
                          'I. Identitas Pengirim\n'
                          'Wajib menyertakan Nama, Jenis Kelamin, Alamat Domisili, Nomor HP/WA aktif, Pekerjaan, dan Foto KTP/SIM (Maksimal 5 MB).\n\n'
                          'II. Maksud dan Tujuan\n'
                          '• Pimpinan DPRD yang terdiri dari Ketua dan Wakil Ketua.\n'
                          '• Anggota DPRD sesuai nama dan jabatan.\n\n'
                          'III. Substansi Permasalahan\n'
                          'Isian esai berupa uraian permasalahan atau aspirasi yang disampaikan secara jelas dan dapat dipertanggungjawabkan.\n\n'
                          'IV. Nomor Tiket Bukti Pengaduan\n'
                          'Setelah pengaduan dikirim akan muncul nomor tiket bukti pengaduan yang dapat dicek di menu "Cek Tiket". Petugas penerima pengaduan akan mengupdate balasan atau jawaban dari lembaga.',
                          style: TextStyle(fontSize: 14, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(String nomor, String judul, String deskripsi) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF00796B),
          foregroundColor: Colors.white,
          child: Text(
            nomor,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(deskripsi, style: const TextStyle(height: 1.4)),
        ),
      ),
    );
  }
}
