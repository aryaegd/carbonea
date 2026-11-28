import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Model Voucher
class Voucher {
  final String id;
  final String imagePath;
  final double points;
  final String name;
  final String description;
  final bool isActive;

  Voucher({
    required this.id,
    required this.imagePath,
    required this.points,
    required this.name,
    this.description = '',
    this.isActive = true,
  });

  factory Voucher.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Voucher(
      id: doc.id,
      imagePath: data['path'] ?? '',
      points: (data['points'] ?? 0).toDouble(),
      name: data['name'] ?? 'Unnamed Voucher',
      description: data['description'] ?? '',
      isActive: data['is_active'] ?? true,
    );
  }
}

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  _RewardsScreenState createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Stream untuk mendapatkan data points user
  Stream<double> getUserPoints() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value(0.0);

    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return 0.0;
          return (snapshot.data()?['total_points'] ?? 0.0).toDouble();
        });
  }

  // Stream untuk mendapatkan daftar voucher
  Stream<List<Voucher>> getVouchers() {
    return _firestore
        .collection('vouchers')
        .where('is_active', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Voucher.fromFirestore(doc))
            .toList());
  }

  void _showConfirmationDialog(Voucher voucher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Redeem'),
        content: Text(
            'Are you sure you want to redeem ${voucher.name} for ${voucher.points.toStringAsFixed(0)} points?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _redeemVoucher(voucher);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  String _generateRedemptionCode() {
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    return 'RDM${random.substring(random.length - 6)}';
  }

  Future<void> _redeemVoucher(Voucher voucher) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login first!'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      // Get current user points
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();
      // Konversi points ke double
      double currentPoints = (userDoc.data() as Map<String, dynamic>)['total_points']?.toDouble() ?? 0.0;

      if (currentPoints < voucher.points) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Not enough points to redeem this voucher!'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      // Start a batch write
      WriteBatch batch = _firestore.batch();

      // Update user points
      DocumentReference userRef = _firestore.collection('users').doc(userId);
      batch.update(userRef, {
        'total_points': FieldValue.increment(-voucher.points)
      });

      // Add redemption record
      DocumentReference voucherRef = _firestore.collection('vouchers').doc(voucher.id);
      DocumentReference redemptionRef = voucherRef.collection('redeemed_by').doc();
      
      String redemptionCode = _generateRedemptionCode();
      
      batch.set(redemptionRef, {
        'user_id': userId,
        'status': 'redeemed',
        'redeemed_at': FieldValue.serverTimestamp(),
        'points_used': voucher.points,
        'voucher_name': voucher.name,
        'redemption_code': redemptionCode,
      });

      // Commit the batch
      await batch.commit();

      // Show success popup
      _showSuccessPopup(redemptionCode);

    } catch (e) {
      print('Error redeeming voucher: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to redeem voucher: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  //  mengecek status redeem voucher
  Stream<List<bool>> checkRedeemedVouchers(List<Voucher> vouchers) {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value(List.filled(vouchers.length, false));

    return Stream.fromFuture(Future.wait(
      vouchers.map((voucher) => _firestore
          .collection('vouchers')
          .doc(voucher.id)
          .collection('redeemed_by')
          .where('user_id', isEqualTo: userId)
          .get()
          .then((snapshot) => snapshot.docs.isNotEmpty))
    ));
  }

  void _showSuccessPopup(String redemptionCode) {
    _controller.forward(from: 0);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 179, 255, 0),
              borderRadius: BorderRadius.circular(20),
            ),
            width: MediaQuery.of(context).size.width * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 60),
                const SizedBox(height: 20),
                const Text(
                  'Success!',
                  style: TextStyle(
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontFamily: 'Inter',
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your voucher has been redeemed successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontFamily: 'Inter',
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Redemption Code: $redemptionCode',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 10),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rewards',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Colors.black),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 179, 255, 0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Column(
                  children: [
                    const Text(
                      'You have collected:',
                      style: TextStyle(
                        color: Color.fromARGB(179, 0, 0, 0),
                        fontFamily: 'Inter',
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    StreamBuilder<double>(
                      stream: getUserPoints(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        double points = snapshot.data ?? 0.0;
                        return Text(
                          points.toStringAsFixed(0),
                          style: const TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                            fontFamily: 'Inter',
                            fontSize: 80,
                            fontWeight: FontWeight.w900,
                            height: 0.8,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'points',
                      style: TextStyle(
                        color: Color.fromARGB(179, 0, 0, 0),
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Available Vouchers',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<Voucher>>(
                stream: getVouchers(),
                builder: (context, voucherSnapshot) {
                  if (voucherSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (voucherSnapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading vouchers',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  final vouchers = voucherSnapshot.data ?? [];

                  if (vouchers.isEmpty) {
                    return const Center(
                      child: Text(
                        'No vouchers available',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  return StreamBuilder<List<bool>>(
                    stream: checkRedeemedVouchers(vouchers),
                    builder: (context, redeemedSnapshot) {
                      if (redeemedSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final redeemedStatus = redeemedSnapshot.data ?? List.filled(vouchers.length, false);
                      
                      // Pisahkan voucher yang tersedia dan yang sudah diredem
                      final availableVouchers = <Voucher>[];
                      final redeemedVouchers = <Voucher>[];
                      
                      for (var i = 0; i < vouchers.length; i++) {
                        if (redeemedStatus[i]) {
                          redeemedVouchers.add(vouchers[i]);
                        } else {
                          availableVouchers.add(vouchers[i]);
                        }
                      }

                      return ListView(
                        children: [
                          // Available Vouchers
                          ...availableVouchers.map((voucher) {
                            return Column(
                              children: [
                                _buildVoucherItem(voucher, false),
                                const SizedBox(height: 20),
                              ],
                            );
                          }).toList(),

                          // Redeemed Vouchers Section
                          if (redeemedVouchers.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Text(
                              'Redeemed Vouchers',
                              style: TextStyle(
                                color: Colors.grey,
                                fontFamily: 'Inter',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ...redeemedVouchers.map((voucher) {
                              return Column(
                                children: [
                                  _buildVoucherItem(voucher, true),
                                  const SizedBox(height: 20),
                                ],
                              );
                            }).toList(),
                          ],
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherItem(Voucher voucher, bool isRedeemed) {
    return Opacity(
      opacity: isRedeemed ? 0.5 : 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.asset(
                'assets/images/${voucher.imagePath}',
                height: 150,
                fit: BoxFit.cover,
              ),
              if (isRedeemed)
                Container(
                  height: 150,
                  width: double.infinity,
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(
                    child: Text(
                      'REDEEMED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${voucher.points.toStringAsFixed(0)} points',
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton(
                onPressed: isRedeemed ? null : () => _showConfirmationDialog(voucher),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isRedeemed ? Colors.grey : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: Text(
                  isRedeemed ? 'Redeemed' : 'Redeem',
                  style: TextStyle(
                    color: isRedeemed ? Colors.white54 : Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}