import 'package:flutter/material.dart';
import 'package:tugas_api_berita/models/ApiService.dart'; // pastikan file ini ada

void main() {
  runApp(const Appberita());
}

class Appberita extends StatelessWidget {
  const Appberita({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Kategori',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TampilanBerita(),
    );
  }
}

class TampilanBerita extends StatefulWidget {
  const TampilanBerita({super.key});

  @override
  State<TampilanBerita> createState() => _TampilanBeritaState();
}

class _TampilanBeritaState extends State<TampilanBerita> {
  late Future<List<Artikel>> _articlesFuture;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTopButton = false;

  @override
  void initState() {
    super.initState();
    _loadArticles();

    // Deteksi scroll untuk menampilkan/menghilangkan tombol kembali ke atas
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showScrollToTopButton) {
        setState(() {
          _showScrollToTopButton = true;
        });
      } else if (_scrollController.offset <= 300 && _showScrollToTopButton) {
        setState(() {
          _showScrollToTopButton = false;
        });
      }
    });
  }

  void _loadArticles() {
    // Memanggil service; gunakan nama class sesuai file ApiService.dart kamu
    _articlesFuture = Apiservice().fetchArticles();
  }

  Future<void> _refreshArticles() async {
    // Pull-to-refresh: panggil ulang API dan tunggu selesai
    setState(() {
      _loadArticles();
    });
    // tunggu hasil future selesai (agar indikator refresh berhenti tepat waktu)
    try {
      await _articlesFuture;
    } catch (_) {
      // biarkan error ditangani oleh FutureBuilder (tidak perlu rethrow di sini)
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kategori Menu"),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshArticles,
        child: FutureBuilder<List<Artikel>>(
          future: _articlesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error : ${snapshot.error}"));
            } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              final article = snapshot.data!;

              return ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: article.length,
                itemBuilder: (context, index) {
                  final berita = article[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: ListTile(
                        leading: _buildLeadingImage(berita.gambar),
                        title: Text(berita.kategori),
                        subtitle: Text(
                          berita.deskripsi ?? '-',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  );
                },
              );
            } else {
              return const Center(child: Text("Tidak ada berita"));
            }
          },
        ),
      ),
      floatingActionButton: _showScrollToTopButton
          ? FloatingActionButton(
              onPressed: _scrollToTop,
              child: const Icon(Icons.arrow_upward),
              tooltip: 'Kembali ke atas',
            )
          : null,
    );
  }

  Widget _buildLeadingImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return const SizedBox(
        width: 72,
        height: 72,
        child: Icon(Icons.image_not_supported, size: 36),
      );
    }

    return SizedBox(
      width: 72,
      height: 72,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(child: Icon(Icons.broken_image));
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
