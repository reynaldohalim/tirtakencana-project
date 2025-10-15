import 'package:flutter/material.dart';
import 'package:tirtakencana_app/services/api_service.dart';

class TotalGiftScreen extends StatefulWidget {
  const TotalGiftScreen({super.key});

  @override
  State<TotalGiftScreen> createState() => _TotalGiftScreenState();
}

class _TotalGiftScreenState extends State<TotalGiftScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _totalGifts = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTotalGifts();
  }

  Future<void> _fetchTotalGifts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final gifts = await _apiService.getTotalGifts();
      setState(() {
        _totalGifts = gifts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Total Hadiah',
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text('Error: $_errorMessage\nPlease check your server and network connection.'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rekapitulasi Semua Hadiah:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      if (_totalGifts.isEmpty)
                        const Center(
                          child: Text(
                            'Tidak ada hadiah tersedia.',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _totalGifts.length,
                          itemBuilder: (context, index) {
                            final gift = _totalGifts[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      gift['name'],
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      '${gift['quantity']} ${gift['unit']}',
                                      style: const TextStyle(fontSize: 16, color: Colors.green),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 20),
                      Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ringkasan Total Hadiah',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const Divider(),
                              ..._totalGifts.map((gift) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(gift['name'], style: const TextStyle(fontSize: 15)),
                                        Text('${gift['quantity']} ${gift['unit']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  )).toList(),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
    );
  }
}