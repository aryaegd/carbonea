import 'package:flutter/material.dart';

class FloatingFooter extends StatefulWidget {
  final Function onDashboardTap;
  final Function onActivityTap;
  final Color activeColor;
  final double height; // Customizable height for the footer
  final double bottom; // Customizable bottom position
  final double left; // Customizable left position
  final double right; // Customizable right position
  final double iconSize; // Customizable size for the icons
  final double footerWidth; // Customizable width for the footer (optional)

  const FloatingFooter({
    super.key,
    required this.onDashboardTap,
    required this.onActivityTap,
    required this.activeColor,
    this.height = 60.0, // Default height
    this.bottom = 30.0, // Default bottom position
    this.left = 20.0, // Default left position
    this.right = 20.0, // Default right position
    this.iconSize = 20.0, // Default icon size
    this.footerWidth = 300.0, // Default footer width
  });

  @override
  _FloatingFooterState createState() => _FloatingFooterState();
}

class _FloatingFooterState extends State<FloatingFooter> {
  // Menyimpan tombol mana yang terakhir ditekan (0: Dashboard, 1: Activity)
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: widget.bottom,
      left: widget.left,
      right: widget.right,
      child: Container(
        height: widget.height,
        width: widget.footerWidth, // Use customizable width here
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background for the active button
            Positioned(
              left: _activeIndex == 0
                  ? 0
                  : MediaQuery.of(context).size.width * 0.5 - 40,
              right: _activeIndex == 1
                  ? 0
                  : MediaQuery.of(context).size.width * 0.5 - 40,
              child: Container(
                width: widget.footerWidth / 2 - 40, // Adjust width dynamically
                height: 50,
                decoration: BoxDecoration(
                  color: widget.activeColor,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Dashboard Button
                _buildFooterItem(
                  label: 'Dashboard',
                  isActive: _activeIndex == 0,
                  onTap: () {
                    setState(() {
                      _activeIndex = 0; // Update active index to Dashboard
                    });
                    widget.onDashboardTap(); // Trigger action from parent
                  },
                  icon: Icons.home,
                  activeColor: widget.activeColor,
                  textColor: const Color.fromARGB(255, 255, 255, 255),
                  iconSize: widget.iconSize,
                ),
                // Activity Button
                _buildFooterItem(
                  label: 'Activity',
                  isActive: _activeIndex == 1,
                  onTap: () {
                    setState(() {
                      _activeIndex = 1; // Update active index to Activity
                    });
                    widget.onActivityTap(); // Trigger action from parent
                  },
                  icon: Icons.directions_run,
                  activeColor: widget.activeColor,
                  textColor: Colors.white,
                  iconSize: widget.iconSize,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterItem({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required IconData icon,
    required Color activeColor,
    required Color textColor,
    required double iconSize,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: iconSize,
                color: isActive
                    ? const Color.fromARGB(255, 0, 0, 0)
                    : Colors.grey.shade500,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color:
                      isActive ? const Color.fromARGB(255, 0, 0, 0) : textColor,
                  fontSize: 16,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
