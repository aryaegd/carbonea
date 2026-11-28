import 'package:flutter/material.dart';
import 'ActivityScreen.dart';
import '../utils/data_manager.dart'; // Tetap menggunakan DataManager
import '../utils/data_loader.dart'; // Menambahkan import DataLoader
import '../widgets/dashboard/FloatingFooter.dart';
import 'dashboard.dart';

class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  _MainContainerState createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _currentTab = 0; // Active tab: 0 = Dashboard, 1 = Activity
  Map<String, dynamic> _data = {}; // Data JSON yang akan dimuat

  @override
  void initState() {
    super.initState();
    _loadData(); // Muat data dari DataManager atau DataLoader saat aplikasi pertama kali dibuka
  }

  // Fungsi untuk memuat data dari DataManager atau DataLoader
  Future<void> _loadData() async {
    try {
      final data =
          await DataManager.readData(); // Baca data menggunakan DataManager

      // Debug: Log the fetched data
      print('Fetched data from DataManager: $data');

      // Jika data ada, gunakan data tersebut
      if (data.isNotEmpty) {
        if (data.containsKey('dailyHistory')) {
          setState(() {
            _data = data; // Menyimpan data ke dalam state
          });
        } else {
          setState(() {
            _data = data;
            print('dailyHistory key is missing, using available data');
          });
        }
      } else {
        // Jika DataManager tidak ada, coba gunakan DataLoader
        final dataFromLoader = await DataLoader.loadData();
        setState(() {
          _data = dataFromLoader; // Gunakan data dari DataLoader
        });
        print('Fallback to DataLoader, loaded data: $dataFromLoader');
      }
    } catch (e) {
      setState(() {
        _data = {}; // Mengosongkan data jika terjadi error saat memuat data
      });
      // Debug: Log error saat memuat data
      print('Error loading data: $e');
    }
  }

  void _onDashboardTap() {
    setState(() {
      _currentTab = 0;
    });
  }

  void _onActivityTap() {
    setState(() {
      _currentTab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _data.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : Stack(
              children: [
                IndexedStack(
                  index: _currentTab,
                  children: [
                    const Dashboard(), // Dashboard tetap ada
                    StartActivityScreen(
                        data: _data), // Pass data ke StartActivityScreen
                  ],
                ),
                FloatingFooter(
                  onDashboardTap: _onDashboardTap,
                  onActivityTap: _onActivityTap,
                  activeColor: const Color.fromARGB(255, 179, 255, 0),
                ),
              ],
            ),
    );
  }
}
