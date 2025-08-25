import 'package:flutter/material.dart';
import 'package:flutter_dynamic_icon_plus/flutter_dynamic_icon_plus.dart';
import 'dart:math' as math;

class IconChangerScreen extends StatefulWidget {
  @override
  _IconChangerScreenState createState() => _IconChangerScreenState();
}

class _IconChangerScreenState extends State<IconChangerScreen>
    with TickerProviderStateMixin {
  String _currentIcon = 'default';
  int _selectedIndex = 0;

  late AnimationController _bounceController;
  late AnimationController _rotateController;
  late AnimationController _scaleController;
  late AnimationController _backgroundController;
  late AnimationController _particleController;

  late Animation<double> _bounceAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _backgroundAnimation;
  late Animation<double> _particleAnimation;

  final List<String> _iconData = [
    'assets/icon1.png',
    'assets/icon2.png',
    'assets/icon3.png',
  ];

  final List<IconData> _iconsData = [
    Icons.whatshot, 
    Icons.shield,   
    Icons.flight,   
  ];

  final List<Color> _iconColors = [
    Colors.red,
    Colors.black87,
    Colors.white,
  ];

  final List<String> _iconNames = ['Red', 'Bomb', 'Matilda'];
  final List<String> _iconKeys = ['icon1', 'icon2', 'icon3'];

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _rotateController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _particleController = AnimationController(
      duration: Duration(milliseconds: 3000),
      vsync: this,
    );

    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));

    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _rotateController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _backgroundAnimation = ColorTween(
      begin: Colors.blue.shade100,
      end: Colors.orange.shade100,
    ).animate(_backgroundController);

    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _particleController,
      curve: Curves.easeOut,
    ));

    _scaleController.forward();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _rotateController.dispose();
    _scaleController.dispose();
    _backgroundController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _changeIcon(String newIcon, int index) async {
    setState(() => _selectedIndex = index);

    _bounceController.forward();
    _rotateController.forward();
    _backgroundController.forward();
    _particleController.forward();

    try {
      if (await FlutterDynamicIconPlus.supportsAlternateIcons) {
        await FlutterDynamicIconPlus.setAlternateIconName(
          iconName: newIcon,
          blacklistBrands: ['Redmi', 'Huawei'],
          blacklistManufactures: ['Xiaomi'],
          blacklistModels: ['Redmi 200A'],
        );
        setState(() => _currentIcon = newIcon);

        // _showSuccessDialog();
      } else {
        _showErrorDialog("Alternate icons not supported on this device");
      }
    } catch (e) {
      _showErrorDialog("Failed to change icon: $e");
    }

    Future.delayed(Duration(milliseconds: 2000), () {
      _bounceController.reset();
      _rotateController.reset();
      _backgroundController.reset();
      _particleController.reset();
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [Colors.green.shade300, Colors.green.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: 500),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Success!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'App icon changed successfully!\nMinimize the app to see the new icon.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Awesome!'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildParticle(double size, Color color, double offsetX, double offsetY) {
    return AnimatedBuilder(
      animation: _particleAnimation,
      builder: (context, child) {
        return Positioned(
          left: offsetX + (_particleAnimation.value * 50),
          top: offsetY + (_particleAnimation.value * 30),
          child: Opacity(
            opacity: 1.0 - _particleAnimation.value,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _backgroundAnimation,
      builder: (context, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _backgroundAnimation.value ?? Colors.blue.shade100,
                  Colors.yellow.shade100,
                  Colors.orange.shade100,
                ],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  ...[
                    _buildParticle(8, Colors.orange, 50, 100),
                    _buildParticle(6, Colors.red, 300, 150),
                    _buildParticle(10, Colors.yellow, 150, 200),
                    _buildParticle(5, Colors.blue, 250, 80),
                    _buildParticle(7, Colors.green, 100, 300),
                  ],

                  Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              'Angry Birds',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade700,
                                shadows: [
                                  Shadow(
                                    offset: Offset(2, 2),
                                    blurRadius: 4,
                                    color: Colors.black26,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Dynamic App Launcher Icon Changer',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 2,
                        child: Center(
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_bounceAnimation, _rotateAnimation, _scaleAnimation]),
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimation.value * (1.0 + _bounceAnimation.value * 0.3),
                                child: Transform.rotate(
                                  angle: _rotateAnimation.value,
                                  child: Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          _iconColors[_selectedIndex].withOpacity(0.8),
                                          _iconColors[_selectedIndex],
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _iconColors[_selectedIndex].withOpacity(0.4),
                                          blurRadius: 20,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 4),
                                      ),
                                      child: ClipOval(
                                        child: Image.asset(
                                          _iconData[_selectedIndex],
                                          height: 80,
                                          width: 80,
                                          // color: _selectedIndex == 2 ? Colors.black : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Column(
                          children: [
                            Text(
                              'Currently Selected',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              _iconNames[_selectedIndex],
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _iconColors[_selectedIndex],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(3, (index) {
                              return GestureDetector(
                                onTap: () => _changeIcon(_iconKeys[index], index),
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _iconColors[index],
                                    border: Border.all(
                                      color: _selectedIndex == index
                                          ? Colors.white
                                          : Colors.transparent,
                                      width: 4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _iconColors[index].withOpacity(0.3),
                                        blurRadius: 15,
                                        spreadRadius: _selectedIndex == index ? 3 : 1,
                                      ),
                                    ],
                                  ),
                                  child:  Icon(
                                    _iconsData[index],
                                    color: index == 2 ? Colors.black : Colors.white,
                                    size: 35,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),

                      Container(
                        margin: EdgeInsets.all(20),
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.orange.shade300, width: 2),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.info_outline, color: Colors.orange.shade600),
                                SizedBox(width: 8),
                                Text(
                                  'How it works',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange.shade600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                                  '1. Tap on any bird to change the app icon\n'
                                  '2. Minimize the app to see the new icon\n'
                                  '3. The icon will appear on your home screen!',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}