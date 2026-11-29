
import 'package:flutter/material.dart';

import '../project/project_model.dart';
import '../project/project_service.dart';
import '../project/project_detail_screen.dart';

class SavedProjectScreen extends StatefulWidget {
  const SavedProjectScreen({super.key});

  @override
  State<SavedProjectScreen> createState() => _SavedProjectScreenState();
}

class _SavedProjectScreenState extends State<SavedProjectScreen> {
  final ProjectService _service = ProjectService();

  final Color _navy = const Color(0xFF172B4D);
  final Color _blue = const Color(0xFF2878D0);
  final Color _background = const Color(0xFFF5F7FA);

  List<Project> _savedProjects = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSavedProjects();
  }

  // Mengambil proyek tersimpan dari Supabase
  Future<void> _loadSavedProjects() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final projects = await _service.getSavedProjects();

      if (!mounted) return;

      setState(() {
        _savedProjects = projects;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Menghapus proyek dari daftar tersimpan
  Future<void> _removeSaved(Project project) async {
    try {
      await _service.setSaved(project.id, false);

      if (!mounted) return;

      setState(() {
        _savedProjects.removeWhere((item) => item.id == project.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Proyek berhasil dihapus dari daftar tersimpan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus proyek: $e'),
        ),
      );
    }
  }

  // Membuka detail proyek
  Future<void> _openDetail(Project project) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProjectDetailScreen(
          projectId: project.id,
        ),
      ),
    );

    if (mounted) {
      _loadSavedProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: _navy,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Proyek Tersimpan',
          style: TextStyle(
            color: _navy,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: _blue,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal memuat proyek tersimpan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadSavedProjects,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_savedProjects.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadSavedProjects,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.25,
            ),
            Icon(
              Icons.bookmark_border,
              size: 75,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Belum Ada Proyek Tersimpan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 35),
              child: Text(
                'Proyek yang kamu simpan melalui ikon love akan muncul di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSavedProjects,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_savedProjects.length} Proyek Tersimpan',
            style: TextStyle(
              color: _navy,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ..._savedProjects.map(
            (project) => _buildProjectCard(project),
          ),
        ],
      ),
    );
  }

  // Kartu proyek
  Widget _buildProjectCard(Project project) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar proyek
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(14),
            ),
            child: Stack(
              children: [
                SizedBox(
                  height: 165,
                  width: double.infinity,
                  child: project.imageUrl != null &&
                          project.imageUrl!.isNotEmpty
                      ? Image.network(
                          project.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _imagePlaceholder();
                          },
                        )
                      : _imagePlaceholder(),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Hapus dari tersimpan',
                      onPressed: () => _removeSaved(project),
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Informasi proyek
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  style: TextStyle(
                    color: _navy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),

                if (project.code.isNotEmpty)
                  _buildInfoRow(
                    Icons.confirmation_number_outlined,
                    project.code,
                  ),

                if (project.district != null &&
                    project.district!.isNotEmpty)
                  _buildInfoRow(
                    Icons.location_on_outlined,
                    project.district!,
                  ),

                if (project.categoryName != null &&
                    project.categoryName!.isNotEmpty)
                  _buildInfoRow(
                    Icons.category_outlined,
                    project.categoryName!,
                  ),

                _buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Tahun ${project.fiscalYear}',
                ),

                if (project.budget != null)
                  _buildInfoRow(
                    Icons.account_balance_wallet_outlined,
                    formatRupiah(project.budget!),
                  ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _openDetail(project),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Lihat Detail Proyek',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFE8EDF3),
      width: double.infinity,
      height: 165,
      child: const Icon(
        Icons.image_outlined,
        size: 50,
        color: Colors.grey,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
