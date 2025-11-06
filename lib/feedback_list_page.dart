import 'package:flutter/material.dart';
import 'model/feedback_item.dart';
import 'feedback_detail_page.dart';

class FeedbackListPage extends StatefulWidget {
  final List<FeedbackItem> feedbackList;

  const FeedbackListPage({super.key, required this.feedbackList});

  @override
  State<FeedbackListPage> createState() => _FeedbackListPageState();
}

class _FeedbackListPageState extends State<FeedbackListPage> {
  late List<FeedbackItem> _feedbackList;

  @override
  void initState() {
    super.initState();
    _feedbackList = widget.feedbackList;
  }

  // Fungsi untuk mendapatkan ikon berdasarkan jenis feedback
  IconData _getIconByType(String jenis) {
    switch (jenis) {
      case 'Apresiasi':
        return Icons.thumb_up;
      case 'Saran':
        return Icons.lightbulb_outline;
      case 'Keluhan':
        return Icons.report_problem;
      default:
        return Icons.feedback;
    }
  }

  // Fungsi untuk mendapatkan warna berdasarkan jenis feedback
  Color _getColorByType(String jenis) {
    switch (jenis) {
      case 'Apresiasi':
        return Colors.green;
      case 'Saran':
        return Colors.blue;
      case 'Keluhan':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Fungsi untuk menghapus feedback
  void _deleteFeedback(int index) {
    setState(() {
      _feedbackList.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feedback berhasil dihapus'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Kembalikan list yang sudah diupdate ke halaman sebelumnya
        Navigator.pop(context, _feedbackList);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Daftar Feedback'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: Chip(
                  label: Text('${_feedbackList.length} Feedback'),
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        body: _feedbackList.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox,
                size: 100,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada feedback',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: _feedbackList.length,
          itemBuilder: (context, index) {
            final feedback = _feedbackList[index];
            final color = _getColorByType(feedback.jenisFeedback);
            final icon = _getIconByType(feedback.jenisFeedback);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.2),
                  child: Icon(icon, color: color),
                ),
                title: Text(
                  feedback.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(feedback.fakultas),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Kepuasan: ${feedback.nilaiKepuasan.round()}/5',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    feedback.jenisFeedback,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FeedbackDetailPage(
                        feedback: feedback,
                        onDelete: () {
                          _deleteFeedback(index);
                        },
                      ),
                    ),
                  );
                  // Jika ada hasil dari detail page (misalnya setelah delete)
                  if (result != null && result == true) {
                    // Refresh list jika diperlukan
                    setState(() {});
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}