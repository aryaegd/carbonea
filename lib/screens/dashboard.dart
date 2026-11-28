import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/data_manager.dart';
import 'package:flutter_application_1/widgets/dashboard/total-carbon.dart';
import 'package:flutter_application_1/widgets/dashboard/header.dart';
import 'package:flutter_application_1/widgets/dashboard/health_impact_section.dart';
import 'package:flutter_application_1/widgets/dashboard/leaderboard.dart';
import 'package:flutter_application_1/widgets/dashboard/weekly-challenge.dart';
import '../widgets/dashboard/RankDisplay.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late Future<Map<String, dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = DataManager.readData(); // Inisialisasi awal
    _reloadData(); // Memuat ulang data dari sumber
  }

  Future<void> _reloadData() async {
    await DataManager
        .resetData(); // Reset data dengan menyalin ulang dari asset
    setState(() {
      _dataFuture = DataManager.readData(); // Membaca data terbaru
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          FutureBuilder<Map<String, dynamic>>(
            future: _dataFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading data: ${snapshot.error}',
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _reloadData,
                child: const SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 40),
                      HeaderSection(),

                      SizedBox(height: 20),
                      Co2PreventionSection(),

                      SizedBox(height: 20),
                      RankDisplay(),

                      SizedBox(height: 20),
                      HealthImpactSection(),

                      SizedBox(height: 20),
                      WeeklyChallengesSection(),

                      SizedBox(height: 20),
                      LeaderboardSection(),

                      SizedBox(height: 70), // Padding bawah
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
