import 'package:flutter/material.dart';
import 'package:tirtakencana_app/screens/total_gift_screen.dart';
import 'package:tirtakencana_app/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _shops = [];
  List<Map<String, dynamic>> _customerFilterOptions = [{'CustID': 'all', 'Name': 'Semua Toko'}];
  String? _selectedFilterCustId = 'all'; // Default to "All Customer"

  bool _isLoadingCustomers = true;
  String? _errorMessageCustomers;
  bool _isLoadingFilterOptions = true;
  String? _errorMessageFilterOptions;

  @override
  void initState() {
    super.initState();
    _fetchCustomerFilterOptions();
    _fetchCustomers();
  }

  Future<void> _fetchCustomerFilterOptions() async {
    setState(() {
      _isLoadingFilterOptions = true;
      _errorMessageFilterOptions = null;
    });
    try {
      final options = await _apiService.getCustomersForFilter();
      setState(() {
        _customerFilterOptions = [{'CustID': 'all', 'Name': 'Semua Toko'}, ...options];
        _isLoadingFilterOptions = false;
      });
    } catch (e) {
      setState(() {
        _errorMessageFilterOptions = e.toString();
        _isLoadingFilterOptions = false;
      });
    }
  }

  Future<void> _fetchCustomers({String? custId}) async {
    setState(() {
      _isLoadingCustomers = true;
      _errorMessageCustomers = null;
    });
    try {
      final customers = await _apiService.getCustomers(custId: custId ?? _selectedFilterCustId);
      setState(() {
        _shops = customers;
        _isLoadingCustomers = false;
      });
    } catch (e) {
      setState(() {
        _errorMessageCustomers = e.toString();
        _isLoadingCustomers = false;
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
          'Home',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          // No search icon, replaced by dropdown
        ],
      ),
      body: Column(
        children: [
          // Top buttons and Customer Filter Dropdown
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _isLoadingFilterOptions
                          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                          : _errorMessageFilterOptions != null
                            ? Text('Error loading filter: $_errorMessageFilterOptions')
                            : DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedFilterCustId,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down),
                                elevation: 16,
                                style: const TextStyle(color: Colors.black, fontSize: 16),
                                onChanged: (String? newValue) {
                                  setState(() {
                                    _selectedFilterCustId = newValue;
                                  });
                                  _fetchCustomers(custId: newValue);
                                },
                                items: _customerFilterOptions
                                    .map<DropdownMenuItem<String>>((Map<String, dynamic> customer) {
                                  return DropdownMenuItem<String>(
                                    value: customer['CustID'],
                                    child: Text(customer['Name']),
                                    );
                                  }).toList(),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const TotalGiftScreen()),
                          );
                        },
                        icon: const Icon(Icons.card_giftcard),
                        label: const Text('Total Hadiah'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoadingCustomers
                ? const Center(child: CircularProgressIndicator())
                : _errorMessageCustomers != null
                    ? Center(child: Text('Error: $_errorMessageCustomers\nPlease check your server and network connection.'))
                    : _shops.isEmpty
                        ? const Center(child: Text('No customers found.'))
                        : ListView.builder(
                            itemCount: _shops.length,
                            itemBuilder: (context, index) {
                              final shop = _shops[index];
                              return ShopCard(
                                shop: shop,
                                onTTHStatusChanged: () => _fetchCustomers(custId: _selectedFilterCustId), // Refresh current filtered list
                                apiService: _apiService,
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class ShopCard extends StatelessWidget {
  final Map<String, dynamic> shop;
  final Function onTTHStatusChanged;
  final ApiService apiService;

  const ShopCard({
    super.key,
    required this.shop,
    required this.onTTHStatusChanged,
    required this.apiService,
  });

  @override
  Widget build(BuildContext context) {
    // Rule 5: Grouping by "toko" and showing document list below if more than 1 no. dokumen
    final List<dynamic> tths = shop['tths'] ?? [];
    final List<String> documents = shop['documents']?.cast<String>() ?? []; // Cast to List<String>

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              shop['name'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              shop['address'],
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              shop['status'],
              style: TextStyle(
                fontSize: 14,
                color: _getStatusColor(shop['status']),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  shop['phone'],
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        children: <Widget>[
          // Rule 5: Show documents if more than one
          if (documents.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (documents.length > 1) // Only show "Dokumen:" header if more than one
                    const Text(
                      'Dokumen:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ...documents.map<Widget>((doc) => Padding(
                    padding: EdgeInsets.only(left: documents.length > 1 ? 8.0 : 0.0, top: 4.0),
                    child: Text('- $doc', style: const TextStyle(fontSize: 14)),
                  )).toList(),
                ],
              ),
            ),
          // Display individual TTH status and actions
          if (tths.isNotEmpty)
            ...tths.map<Widget>((tth) {
              final int tthId = tth['ID'];
              final bool isReceived = tth['Received'] == 1;
              final bool isFailed = tth['Received'] == 0 && tth['FailedReason'] != null;
              final bool isNotYetGiven = tth['Received'] == null;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TTH: ${tth['TTOTTPNo']}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          Text(
                            _getTTHStatusText(tth),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _getTTHStatusColor(tth),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Rule 6 & 7: Action buttons
                    Row(
                      children: [
                        // "Terima" button - always enabled if not already received
                        // Also enabled if currently failed (to allow changing back to received)
                        if (!isReceived)
                          ElevatedButton(
                            onPressed: () {
                              _showConfirmationPopup(context, shop['name'], tthId);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              minimumSize: Size.zero, // Remove default min size
                            ),
                            child: const Text('Terima', style: TextStyle(fontSize: 12)),
                          ),
                        const SizedBox(width: 8),
                        // "Tolak" button - enabled if not already received
                        if (!isReceived) // Rule 7: Received = Fix, cannot be changed to failed
                          OutlinedButton(
                            onPressed: () {
                              _showFailedReasonPopup(context, shop['name'], tthId);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              minimumSize: Size.zero, // Remove default min size
                            ),
                            child: const Text('Tolak', style: TextStyle(fontSize: 12)),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Sudah Diterima':
        return Colors.green;
      case 'Gagal Diterima':
        return Colors.red;
      case 'Belum Diberikan':
      default:
        return Colors.orange; // For default and 'Belum Diberikan'
    }
  }

  String _getTTHStatusText(Map<String, dynamic> tth) {
    if (tth['Received'] == 1) {
      return 'Sudah Diterima';
    } else if (tth['Received'] == 0 && tth['FailedReason'] != null) {
      return 'Gagal Diterima (${tth['FailedReason']})';
    } else {
      return 'Belum Diberikan';
    }
  }

  Color _getTTHStatusColor(Map<String, dynamic> tth) {
    if (tth['Received'] == 1) {
      return Colors.green;
    } else if (tth['Received'] == 0 && tth['FailedReason'] != null) {
      return Colors.red;
    } else {
      return Colors.orange;
    }
  }

  // Rule 6: Show confirmation popup for receiving the gift
  // void _showConfirmationPopup(BuildContext context, String shopName, int tthId) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: const Text("Konfirmasi Penerimaan"),
  //         content: Text("Ingin terima hadiah untuk $shopName?"),
  //         actions: <Widget>[
  //           TextButton(
  //             child: const Text("TIDAK", style: TextStyle(color: Colors.red)),
  //             onPressed: () {
  //               Navigator.of(context).pop(); // Close dialog
  //             },
  //           ),
  //           ElevatedButton(
  //             child: const Text("YA, SUDAH TERIMA"),
  //             onPressed: () async {
  //               Navigator.of(context).pop(); // Close dialog
  //               try {
  //                 // Rule 6: If "Terima" = Update field Received (1) and Received Date (Tgl Terima)
  //                 bool success = await apiService.updateTTHStatus(tthId, 'receive');
  //                 if (success) {
  //                   // Store a reference to the ScaffoldMessenger before showing dialog
  //                   final scaffoldMessenger = ScaffoldMessenger.of(context);

  //                   // Then in the dialog completion:
  //                   scaffoldMessenger.showSnackBar(
  //                     SnackBar(content: Text('Hadiah untuk $shopName diterima!')),
  //                   );
  //                   onTTHStatusChanged(); // Refresh home screen data
  //                 } else {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     const SnackBar(content: Text('Gagal memperbarui status TTH.')),
  //                   );
  //                 }
  //               } catch (e) {
  //                 ScaffoldMessenger.of(context).showSnackBar(
  //                   SnackBar(content: Text('Error: $e')),
  //                 );
  //               }
  //             },
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  void _showConfirmationPopup(BuildContext context, String shopName, int tthId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Konfirmasi Penerimaan"),
          content: Text("Ingin terima hadiah untuk $shopName?"),
          actions: <Widget>[
            TextButton(
              child: const Text("TIDAK", style: TextStyle(color: Colors.red)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ElevatedButton(
              child: const Text("YA, SUDAH TERIMA"),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                
                try {
                  bool success = await apiService.updateTTHStatus(tthId, 'receive');
                  
                  // Check if widget is still mounted before using context
                  if (context.mounted) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Hadiah untuk $shopName diterima!')),
                      );
                      onTTHStatusChanged();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Gagal memperbarui status TTH.')),
                      );
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Rule 6: If "Tolak" = Update field Received (0), Received Date (Tgl Tolak), and choose FailedReason
  void _showFailedReasonPopup(BuildContext context, String shopName, int tthId) {
    String? selectedReason; // To hold the selected reason

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Use StatefulBuilder to update dialog UI
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Pilih Alasan Gagal"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  RadioListTile<String>(
                    title: const Text("Pemilik Sibuk"),
                    value: "Pemilik Sibuk",
                    groupValue: selectedReason,
                    onChanged: (String? value) {
                      setState(() {
                        selectedReason = value;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text("Toko Tutup"),
                    value: "Toko Tutup",
                    groupValue: selectedReason,
                    onChanged: (String? value) {
                      setState(() {
                        selectedReason = value;
                      });
                    },
                  ),
                  // Add other options if needed, e.g., "Lain-lain"
                ],
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text("BATAL"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                ElevatedButton(
                  child: const Text("SIMPAN"),
                  onPressed: selectedReason == null
                      ? null // Disable button if no reason is selected
                      : () async {
                    Navigator.of(context).pop(); // Close dialog
                    try {
                      // Rule 6: If "Tolak" = Update field Received (0), Received Date (Tgl Tolak), and choose FailedReason
                      bool success = await apiService.updateTTHStatus(tthId, 'reject', failedReason: selectedReason);
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Hadiah untuk $shopName gagal diterima. Alasan: $selectedReason')),
                        );
                        onTTHStatusChanged(); // Refresh home screen data
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Gagal memperbarui status TTH.')),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}