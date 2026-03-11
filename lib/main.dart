import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart'; 

class AppData {
  // Existing learning style state
  static final ValueNotifier<String?> learningStyle = ValueNotifier<String?>(null);
  
  // NEW SHOP STATE: Start the user with 150 Learning Stars
  static final ValueNotifier<int> learningStars = ValueNotifier<int>(150);
  
  // NEW SHOP STATE: Keep track of purchased item IDs
  static final ValueNotifier<List<String>> ownedItems = ValueNotifier<List<String>>([]);

  // SHOP EQUIP
  static ValueNotifier<String> equippedAvatar = ValueNotifier('default');
  static ValueNotifier<String> equippedBadge = ValueNotifier('none');
  static ValueNotifier<bool> isDarkMode = ValueNotifier(false);

  // EDIT PROFILE
  static final ValueNotifier<String> userName = ValueNotifier<String>("Student Name");
  static final ValueNotifier<String> userGmail = ValueNotifier<String>("student@gmail.com");
  static final ValueNotifier<String> userAvatar = ValueNotifier<String>("assets/default_avatar.png"); 
  static final ValueNotifier<String> userGrade = ValueNotifier<String>("Grade 5");
  static final ValueNotifier<String> userAge = ValueNotifier<String>("10 Years Old");
  static final ValueNotifier<String> userSchool = ValueNotifier<String>("Lincoln Elementary");
  
  
  static final ValueNotifier<Map<String, bool>> taskProgress = ValueNotifier<Map<String, bool>>({
    'orbit_game': false,      
    'fraction_game': false,    
    'diy_science': false,      // NEW: Science Experiment
    'dance_100': false,        // NEW: Dance to 100

  }); 

  // ---> ADD THIS LINE HERE <---
  // This stores the list of posts for your feed
  static final ValueNotifier<List<Map<String, String>>> communityPosts = ValueNotifier<List<Map<String, String>>>([
    {'author': 'Teacher Sarah', 'content': 'Welcome to the community! Share what you learned today.'},
  ]);
}

// ========================================================================= //
// REWARD SYSTEM HELPER
// ========================================================================= //
void awardLearningStars(BuildContext context, int amount, String reason) {
  // 1. Actually add the stars to the global memory!
  AppData.learningStars.value += amount;

  // 2. Show the pop-up dialog
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            const Icon(Icons.stars, color: Colors.amber, size: 60),
            const SizedBox(height: 10),
            Text(
              '+$amount Stars!',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
          ],
        ),
        content: Text(
          'Great job! You earned $amount Learning Stars for $reason.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF35155D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: const Text('Awesome!'),
          ),
        ],
      );
    },
  );
}

// ========================================================================= //
// TASK COMPLETION HELPER
// ========================================================================= //
void markTaskComplete(BuildContext context, String taskId, String taskName) {
  final currentProgress = AppData.taskProgress.value;

  // Prevent infinite stars if they already beat it
  if (currentProgress[taskId] == true) return; 

  // Check it off the list
  final updatedProgress = Map<String, bool>.from(currentProgress);
  updatedProgress[taskId] = true;
  AppData.taskProgress.value = updatedProgress;

  // Trigger the reward function above!
  awardLearningStars(context, 20, taskName);
}

// ========================================================================= //
// SHOP DATA MODEL
// ========================================================================= //
class ShopItem {
  final String id;
  final String name;
  final String description;
  final int price;
  final IconData icon;
  final Color color;

  ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.color,
  });
}

// ========================================================================= //
// SHOP PAGE WIDGET
// ========================================================================= //
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  // Inventory of items available in the shop
  final List<ShopItem> _inventory = [
    ShopItem(id: 'badge_scholar', name: 'Scholar Badge', description: 'Show off your dedication!', price: 50, icon: Icons.school, color: Colors.blue),
    ShopItem(id: 'badge_genius', name: 'Genius Badge', description: 'For top-tier thinkers.', price: 100, icon: Icons.lightbulb, color: Colors.amber),
    ShopItem(id: 'theme_dark', name: 'Dark Theme Unlock', description: 'Unlock the sleek dark mode UI.', price: 200, icon: Icons.nightlight_round, color: Colors.black87),
    ShopItem(id: 'avatar_robot', name: 'Robot Avatar', description: 'A futuristic profile picture.', price: 150, icon: Icons.smart_toy, color: Colors.teal),
    ShopItem(id: 'ticket_skip', name: 'Skip Ticket Unlock', description: 'Permanently unlock the ability to skip 1 question per quiz.', price: 20, icon: Icons.fast_forward, color: Colors.green),
    ShopItem(id: 'crown_gold', name: 'Golden Crown', description: 'The ultimate flex item.', price: 500, icon: Icons.military_tech, color: const Color(0xFFD4AF37)),
  ];

  void _purchaseItem(ShopItem item, int currentStars, List<String> currentOwned) {
    if (currentStars >= item.price) {
      AppData.learningStars.value = currentStars - item.price;
      final updatedList = List<String>.from(currentOwned)..add(item.id);
      AppData.ownedItems.value = updatedList;
      _showSnackBar('Successfully purchased ${item.name}! You can now use it.');
    } else {
      _showSnackBar('Not enough Learning Stars!');
    }
  }

  // NEW: Logic to actually use the items!
  void _useItem(ShopItem item) {
    if (item.id.startsWith('badge_') || item.id == 'crown_gold') {
      AppData.equippedBadge.value = item.id;
      _showSnackBar('Equipped ${item.name}!');
    } else if (item.id == 'avatar_robot') {
      AppData.equippedAvatar.value = item.id;
      _showSnackBar('Equipped Robot Avatar!');
    } else if (item.id == 'theme_dark') {
      AppData.isDarkMode.value = !AppData.isDarkMode.value;
      _showSnackBar(AppData.isDarkMode.value ? 'Dark Mode Activated!' : 'Light Mode Activated!');
    } else if (item.id == 'ticket_skip') {
      _showSnackBar('Skip Ticket is active! You will see a skip button in quizzes.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFF35155D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rewards Shop', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF35155D),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: AppData.learningStars,
            builder: (context, stars, child) {
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text('$stars', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 16)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      // We listen to everything so the UI updates instantly when we equip something
      body: ValueListenableBuilder<int>(
        valueListenable: AppData.learningStars,
        builder: (context, stars, child) {
          return ValueListenableBuilder<List<String>>(
            valueListenable: AppData.ownedItems,
            builder: (context, ownedItems, child) {
              return ValueListenableBuilder<String>(
                valueListenable: AppData.equippedBadge,
                builder: (context, equippedBadge, child) {
                  return ValueListenableBuilder<String>(
                    valueListenable: AppData.equippedAvatar,
                    builder: (context, equippedAvatar, child) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: AppData.isDarkMode,
                        builder: (context, isDarkMode, child) {
                          
                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.70,
                            ),
                            itemCount: _inventory.length,
                            itemBuilder: (context, index) {
                              final item = _inventory[index];
                              final isOwned = ownedItems.contains(item.id);
                              final canAfford = stars >= item.price;
                              
                              // Check if this specific item is currently equipped
                              bool isEquipped = (item.id == equippedBadge) || 
                                                (item.id == equippedAvatar) || 
                                                (item.id == 'theme_dark' && isDarkMode);

                              // Determine button text and action
                              String buttonText = 'Buy';
                              if (isOwned) {
                                if (item.id == 'ticket_skip') {
                                  buttonText = 'Unlocked';
                                } else if (item.id == 'theme_dark') buttonText = isDarkMode ? 'Turn Off' : 'Turn On';
                                else buttonText = isEquipped ? 'Equipped' : 'Equip';
                              } else if (!canAfford) {
                                buttonText = 'Need Stars';
                              }

                              return Card(
                                elevation: isEquipped ? 8 : 4,
                                shadowColor: Colors.black12,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: isEquipped ? BorderSide(color: item.color, width: 2) : BorderSide.none, // Highlights equipped items!
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(color: item.color.withOpacity(0.1), shape: BoxShape.circle),
                                        child: Icon(item.icon, size: 40, color: item.color),
                                      ),
                                      Column(
                                        children: [
                                          Text(item.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 4),
                                          Text(item.description, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.grey.shade600), maxLines: 2, overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          if (!isOwned) Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.star, size: 14, color: Colors.amber),
                                              const SizedBox(width: 4),
                                              Text('${item.price}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                            ],
                                          ) else const SizedBox(height: 14), // Keeps spacing even
                                          
                                          const SizedBox(height: 8),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              // If not owned, buy it. If owned, use it!
                                              onPressed: isOwned 
                                                ? (item.id == 'ticket_skip' ? null : () => _useItem(item)) 
                                                : (canAfford ? () => _purchaseItem(item, stars, ownedItems) : null),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: isOwned 
                                                    ? (isEquipped ? Colors.green : Colors.blueAccent) 
                                                    : (canAfford ? const Color(0xFF35155D) : Colors.red.shade300),
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              ),
                                              child: Text(buttonText, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      );
                    }
                  );
                }
              );
            },
          );
        },
      ),
    );
  }
}

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SplashScreen(), // <--- Start here!
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return MaterialApp(
      title: 'Flutter Application',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: veryLightLavender,
        colorScheme: ColorScheme.fromSeed(
          seedColor: richPurple,
          primary: richPurple,
          surface: Colors.white,
        ),
      ),
      home: const MainMenuPage(),
    );
  }
}

class MainMenuPage extends StatefulWidget {
  const MainMenuPage({super.key});

  @override
  State<MainMenuPage> createState() => _MainMenuPageState();
}

class _MainMenuPageState extends State<MainMenuPage> {
  int _selectedIndex = 0;

  // widget holder for our 4 main pages
  final List<Widget> _pages = [
    const _MenuPage(),       // Index 0: Home/Menu
    const CameraPage(),      // Index 1: Camera
    const ProgressPage(),    // Index 2: Progress
    const ShopPage(),        // Index 3: Shop
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            selectedItemColor: richPurple,
            unselectedItemColor: Colors.black45,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            elevation: 0,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.home_rounded, 0, _selectedIndex),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.camera_alt_rounded, 1, _selectedIndex),
                label: 'Camera',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.bar_chart_rounded, 2, _selectedIndex),
                label: 'Progress',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.storefront_rounded, 3, _selectedIndex),
                label: 'Shop',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData iconData, int index, int selectedIndex) {
    bool isSelected = index == selectedIndex;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: isSelected
          ? BoxDecoration(
              color: const Color(0xFFEAE2FF),
              borderRadius: BorderRadius.circular(20),
            )
          : const BoxDecoration(color: Colors.transparent),
      child: Icon(iconData, size: isSelected ? 26 : 24),
    );
  }
}

class _MenuPage extends StatelessWidget {
  const _MenuPage();

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () => Scaffold.of(context).openDrawer(),
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 24),
                ),
              ),
            );
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: InkWell(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddPostPage()));
              },
              borderRadius: BorderRadius.circular(50),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                ),
                child: const Icon(Icons.add, color: richPurple, size: 24),
              ),
            ),
          )
        ],
      ),
      drawer: _buildAppDrawer(context, richPurple, veryLightLavender),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Personalized Greeting Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome back,', style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 4),
                ValueListenableBuilder<String>(
                  valueListenable: AppData.userName,
                  builder: (context, name, _) {
                    return Text(
                      name.isNotEmpty ? name : 'Student!',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    );
                  }
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          
          // Main Scrollable Content
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: veryLightLavender,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(36), topRight: Radius.circular(36)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(36), topRight: Radius.circular(36)),
                child: ValueListenableBuilder<String?>(
                  valueListenable: AppData.learningStyle,
                  builder: (context, learningStyle, child) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildAdaptiveBanner(context, richPurple, learningStyle),
                          const SizedBox(height: 28),
                          
                          Row(
                            children: [
                              _buildLargeStudyCard(
                                context, 
                                Icons.menu_book_rounded, 
                                'Learn', 
                                const [Color(0xFF6A11CB), Color(0xFF2575FC)], // Deep Blue/Purple Gradient
                                () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const LearnPage())),
                              ),
                              const SizedBox(width: 16),
                              _buildLargeStudyCard(
                                context, 
                                Icons.play_circle_fill_rounded, 
                                'Videos', 
                                const [Color(0xFFFF8008), Color(0xFFFFC837)], // Warm Orange/Yellow Gradient
                                () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideosPage(userMI: AppData.learningStyle.value ?? ''))),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 32),
                          _buildSectionTitle('Recommendations For You', richPurple),
                          const SizedBox(height: 16),
                          _buildAdaptiveRecommendations(context, richPurple, learningStyle),
                          const SizedBox(height: 20), // Bottom padding
                        ],
                      ),
                    );
                  }
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdaptiveBanner(BuildContext context, Color color, String? currentStyle) {
    if (currentStyle != null) {
      IconData miIcon = Icons.visibility;
      if (currentStyle == 'Auditory') miIcon = Icons.headphones;
      if (currentStyle == 'Kinesthetic') miIcon = Icons.sports_handball;

      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF35155D), Color(0xFF5A2A9A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(miIcon, color: Colors.white, size: 36),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$currentStyle Learner', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Content optimized for your style!', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
              tooltip: 'Retake Test',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MultipleIntelligenceTest())),
            )
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF00C6FF), Color(0xFF0072FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Discover Your Style!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Take the test to personalize your app.', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0072FF),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MultipleIntelligenceTest())),
            child: const Text('Test Now', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeStudyCard(BuildContext context, IconData icon, String label, List<Color> gradientColors, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: gradientColors[0].withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 6)),
            ],
          ),
          child: Stack(
            children: [
              // Decorative background icon
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(icon, size: 100, color: Colors.white.withValues(alpha: 0.2)),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), shape: BoxShape.circle),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(label, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.grey.shade800, letterSpacing: 0.3));
  }

  Widget _buildAdaptiveRecommendations(BuildContext context, Color color, String? style) {
    List<Map<String, dynamic>> items = [];

    if (style == 'Visual') {
      items = [
        {'title': 'Memory Match', 'icon': Icons.grid_view_rounded, 'color': Colors.blue},
        {'title': 'Shadow Match', 'icon': Icons.brightness_medium_rounded, 'color': Colors.indigo},
        {'title': 'Pixel Art', 'icon': Icons.palette_rounded, 'color': Colors.pink},
        {'title': 'Patterns', 'icon': Icons.extension_rounded, 'color': Colors.orange},
      ];
    } else if (style == 'Auditory') {
      items = [
        {'title': 'Animal Sounds', 'icon': Icons.pets_rounded, 'color': Colors.green},
        {'title': 'Music Maker', 'icon': Icons.music_note_rounded, 'color': Colors.purple},
        {'title': 'Planet Facts', 'icon': Icons.headphones_rounded, 'color': Colors.blue},
        {'title': 'Storytime', 'icon': Icons.record_voice_over_rounded, 'color': Colors.red},
      ];
    } else if (style == 'Kinesthetic') {
      items = [
        {'title': 'Orbit Game', 'icon': Icons.sports_esports_rounded, 'color': Colors.deepOrange},
        {'title': 'Fractions', 'icon': Icons.touch_app_rounded, 'color': Colors.teal},
        {'title': 'Science DIY', 'icon': Icons.science_rounded, 'color': Colors.cyan},
        {'title': 'Dance to 100', 'icon': Icons.directions_run_rounded, 'color': Colors.pinkAccent},
      ];
    } else {
      items = [
        {'title': 'Intro to Science', 'icon': Icons.science_rounded, 'color': Colors.teal},
        {'title': 'Basic Math', 'icon': Icons.calculate_rounded, 'color': Colors.blue},
        {'title': 'Reading 101', 'icon': Icons.menu_book_rounded, 'color': Colors.orange},
        {'title': 'Art Basics', 'icon': Icons.palette_rounded, 'color': Colors.pink},
      ];
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: items.length,
      itemBuilder: (_, index) {
        final itemColor = items[index]['color'] as Color;
        
        return GestureDetector(
          onTap: () {
            // Your exact original routing logic
            String fullTitle = items[index]['title'];
            if (style == 'Visual') {
              fullTitle = ['Game: Memory Match', 'Interactive: Shadow Match', 'Creative: Pixel Art Studio', 'Puzzle: Pattern Predictor'][index];
            } else if (style == 'Auditory') fullTitle = ['Game: Animal Sounds', 'Game: Music Maker', 'Podcast: Planet Facts', 'Audio: Storytime'][index];
            else if (style == 'Kinesthetic') fullTitle = ['Interactive: Orbit Game', 'Drag & Drop Fractions', 'DIY: Science Experiment', 'Dance: Count to 100'][index];

            if (fullTitle == 'Interactive: Orbit Game') {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const OrbitGamePage()));
            } else if (fullTitle == 'Drag & Drop Fractions') Navigator.push(context, MaterialPageRoute(builder: (_) => const FractionGamePage()));
            else if (fullTitle == 'DIY: Science Experiment') Navigator.push(context, MaterialPageRoute(builder: (_) => const DIYScienceExperimentPage()));
            else if (fullTitle == 'Dance: Count to 100') Navigator.push(context, MaterialPageRoute(builder: (_) => const DanceTo100Page()));
            else if (fullTitle == 'Game: Animal Sounds') Navigator.push(context, MaterialPageRoute(builder: (_) => const AnimalSoundsGamePage()));
            else if (fullTitle == 'Game: Music Maker') Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicMakerGamePage()));
            else if (fullTitle == 'Podcast: Planet Facts') Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanetFactsPodcastPage()));
            else if (fullTitle == 'Audio: Storytime') Navigator.push(context, MaterialPageRoute(builder: (_) => const StorytimeAudioPage()));
            else if (fullTitle == 'Game: Memory Match') Navigator.push(context, MaterialPageRoute(builder: (_) => const MemoryMatchGamePage()));
            else if (fullTitle == 'Interactive: Shadow Match') Navigator.push(context, MaterialPageRoute(builder: (_) => const ShadowMatchGamePage()));
            else if (fullTitle == 'Creative: Pixel Art Studio') Navigator.push(context, MaterialPageRoute(builder: (_) => const PixelArtGamePage()));
            else if (fullTitle == 'Puzzle: Pattern Predictor') Navigator.push(context, MaterialPageRoute(builder: (_) => const PatternPredictorGamePage()));
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: itemColor.withValues(alpha: 0.15), shape: BoxShape.circle),
                  child: Icon(items[index]['icon'], size: 36, color: itemColor),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    items[index]['title'],
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey.shade800),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppDrawer(BuildContext context, Color richPurple, Color veryLightLavender) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topRight: Radius.circular(40), bottomRight: Radius.circular(40))),
      backgroundColor: Colors.white, // Changed to white for a cleaner look
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: veryLightLavender,
                      shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close_rounded, color: richPurple, size: 28),
                ),
              ),
              const SizedBox(height: 40),
              
              _buildDrawerItem(context, Icons.person_outline_rounded, 'Account', richPurple, const AccountPage()),
              _buildDrawerItem(context, Icons.history_edu_rounded, 'Assessment History', richPurple, const AssessmentHistoryPage()),
              _buildDrawerItem(context, Icons.bookmark_outline_rounded, 'Saved Content', richPurple, const SavedContentPage()),
              _buildDrawerItem(context, Icons.book_outlined, 'Parent Guidebook', richPurple, const ParentGuidebookPage()),
              _buildDrawerItem(context, Icons.settings_outlined, 'Settings', richPurple, const SettingsPage()),
              
              const Spacer(),
              const Divider(),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0, top: 12.0),
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 28),
                      const SizedBox(width: 16),
                      Text('Log out', style: TextStyle(color: Colors.red.shade400, fontSize: 18, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String label, Color color, Widget destinationPage) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: InkWell(
        onTap: () {
          Navigator.pop(context); 
          Navigator.push(context, MaterialPageRoute(builder: (context) => destinationPage));
        },
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(color: Colors.grey.shade800, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Camera Page - Coming Soon!', style: TextStyle(fontSize: 24))),
    );
  }
}

// ========================================================================= //
// CHILD'S PROGRESS PAGE
// ========================================================================= //
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Child\'s Progress', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: richPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: OVERALL STATS ---
            const Text(
              'Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: richPurple),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatCard(context, 'Learning Style')),
                const SizedBox(width: 12),
                Expanded(child: _buildStarCard(context)),
              ],
            ),
            const SizedBox(height: 24),

            // --- SECTION 2: SUBJECT PROGRESS (NOW DYNAMIC!) ---
            const Text(
              'Learning Mastery',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: richPurple),
            ),
            const SizedBox(height: 12),
            
            // This listens to the app's memory and updates automatically
            ValueListenableBuilder<Map<String, bool>>(
              valueListenable: AppData.taskProgress,
              builder: (context, progressMap, child) {
                // Math for Kinesthetic
                int kinestheticDone = 0;
                if (progressMap['diy_science'] == true) kinestheticDone++;
                if (progressMap['orbit_game'] == true) kinestheticDone++;
                if (progressMap['fraction_game'] == true) kinestheticDone++;
                double kinestheticProgress = kinestheticDone / 3.0;

                // Math for Auditory
                int auditoryDone = 0;
                if (progressMap['auditory_animal_sounds'] == true) auditoryDone++;
                if (progressMap['auditory_music_maker'] == true) auditoryDone++;
                double auditoryProgress = auditoryDone / 2.0;

                // Math for Visual
                int visualDone = 0;
                if (progressMap['visual_color_match'] == true) visualDone++;
                if (progressMap['visual_shape_draw'] == true) visualDone++;
                double visualProgress = visualDone / 2.0;

                return Column(
                  children: [
                    _buildSubjectProgress('Kinesthetic Mastery', kinestheticProgress, const Color(0xFFE94E77)),
                    _buildSubjectProgress('Auditory Mastery', auditoryProgress, const Color(0xFF4A90E2)),
                    _buildSubjectProgress('Visual Mastery', visualProgress, const Color(0xFFF5A623)),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // --- SECTION 3: RECENT ACTIVITY ---
            const Text(
              'Recent Activity',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: richPurple),
            ),
            const SizedBox(height: 12),
            _buildActivityTile('Passed "The Solar System" Quiz', 'Score: 90%', Icons.check_circle, Colors.green),
            _buildActivityTile('Discovered Learning Style', 'Completed Multiple Intelligence Test', Icons.psychology, Colors.purple),
            _buildActivityTile('Started "Fractions & Decimals"', 'Read 50% of the module', Icons.menu_book, Colors.blue),
          ],
        ),
      ),
    );
  }

  // Widget to display the child's dynamic learning style
  Widget _buildStatCard(BuildContext context, String title) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ValueListenableBuilder<String?>(
              valueListenable: AppData.learningStyle,
              builder: (context, style, child) {
                return Text(
                  style ?? 'Not Tested',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: style == null ? Colors.red : const Color(0xFF35155D),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget to display the child's live Learning Stars balance
  Widget _buildStarCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Learning Stars', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ValueListenableBuilder<int>(
              valueListenable: AppData.learningStars,
              builder: (context, stars, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '$stars',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget to display a progress bar for subjects
  Widget _buildSubjectProgress(String subject, double progress, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${(progress * 100).toInt()}%', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              color: color,
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }

  // Widget to display recent activities
  Widget _buildActivityTile(String title, String subtitle, IconData icon, Color iconColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ),
    );
  }
}

// ========================================================================= //
// FULLY FUNCTIONAL MULTIPLE INTELLIGENCE TEST (SCORED!)
// ========================================================================= //

class MultipleIntelligenceTest extends StatefulWidget {
  const MultipleIntelligenceTest({super.key});

  @override
  State<MultipleIntelligenceTest> createState() => _MultipleIntelligenceTestState();
}

class _MultipleIntelligenceTestState extends State<MultipleIntelligenceTest> {
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  bool _showResults = false;

  // Track Scores behind the scenes!
  int _visualScore = 0;
  int _auditoryScore = 0;
  int _kinestheticScore = 0;
  String _finalResult = "";

  // The Question Bank
  final List<Map<String, dynamic>> _questions = [
    {
      "question": "When learning a new game, what helps you understand it the fastest?",
      "options": [
        {"text": "Watching a tutorial video or reading the rulebook.", "type": "Visual"},
        {"text": "Having someone explain the rules out loud to me.", "type": "Auditory"},
        {"text": "Jumping right in and playing a practice round.", "type": "Kinesthetic"}
      ]
    },
    {
      "question": "If you are trying to memorize a phone number, what do you do?",
      "options": [
        {"text": "I picture the numbers written down in my head.", "type": "Visual"},
        {"text": "I repeat the numbers out loud over and over.", "type": "Auditory"},
        {"text": "I memorize the pattern my fingers make on the keypad.", "type": "Kinesthetic"}
      ]
    },
    {
      "question": "What is your favorite way to spend your free time?",
      "options": [
        {"text": "Drawing, reading, or watching movies.", "type": "Visual"},
        {"text": "Listening to music, podcasts, or talking with friends.", "type": "Auditory"},
        {"text": "Playing sports, building Legos, or dancing.", "type": "Kinesthetic"}
      ]
    },
    {
      "question": "When you are happy or excited, how do you usually show it?",
      "options": [
        {"text": "I smile really big and my eyes light up.", "type": "Visual"},
        {"text": "I shout, cheer, or talk really fast.", "type": "Auditory"},
        {"text": "I jump up and down or run around.", "type": "Kinesthetic"}
      ]
    }
  ];

  void _nextQuestion() {
    if (_selectedOptionIndex == null) return;

    // Add points to the specific category based on their answer
    String selectedType = _questions[_currentQuestionIndex]['options'][_selectedOptionIndex!]['type'];
    if (selectedType == 'Visual') _visualScore++;
    if (selectedType == 'Auditory') _auditoryScore++;
    if (selectedType == 'Kinesthetic') _kinestheticScore++;

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
      });
    } else {
      _calculateResults();
    }
  }

  void _calculateResults() {
    // Find highest score
    if (_visualScore >= _auditoryScore && _visualScore >= _kinestheticScore) {
      _finalResult = 'Visual';
    } else if (_auditoryScore >= _visualScore && _auditoryScore >= _kinestheticScore) {
      _finalResult = 'Auditory';
    } else {
      _finalResult = 'Kinesthetic';
    }

    // UPDATE THE GLOBAL BRAIN!
    AppData.learningStyle.value = _finalResult;

    setState(() {
      _showResults = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Discovery Test', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: veryLightLavender,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: _showResults ? _buildResultsScreen() : _buildQuizScreen(),
        ),
      ),
    );
  }

  Widget _buildQuizScreen() {
    const Color richPurple = Color(0xFF35155D);
    double progress = (_currentQuestionIndex + 1) / _questions.length;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Question ${_currentQuestionIndex + 1} of ${_questions.length}', 
                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
              const Spacer(),
              Text('${(progress * 100).toInt()}%', 
                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: richPurple)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade300,
            valueColor: const AlwaysStoppedAnimation<Color>(richPurple),
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 32),
          Text(
            _questions[_currentQuestionIndex]['question'],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.3),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _questions[_currentQuestionIndex]['options'].length,
              itemBuilder: (context, index) {
                bool isSelected = _selectedOptionIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() { _selectedOptionIndex = index; });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected ? richPurple : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? richPurple : Colors.grey.shade300, width: 2),
                      boxShadow: [if (!isSelected) const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: Text(
                      _questions[_currentQuestionIndex]['options'][index]['text'],
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedOptionIndex != null ? richPurple : Colors.grey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _nextQuestion,
              child: Text(_currentQuestionIndex == _questions.length - 1 ? 'Calculate Result' : 'Next',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    const Color richPurple = Color(0xFF35155D);
    IconData icon = Icons.star;
    String description = "";

    if (_finalResult == 'Visual') {
      icon = Icons.visibility;
      description = "You learn best by seeing things. We have tailored your app to include more videos, diagrams, and reading materials!";
    } else if (_finalResult == 'Auditory') {
      icon = Icons.headphones;
      description = "You learn best by hearing things. We have tailored your app to include more podcasts, audio lessons, and discussions!";
    } else if (_finalResult == 'Kinesthetic') {
      icon = Icons.sports_handball;
      description = "You learn best by doing. We have tailored your app to include interactive games, drag-and-drop puzzles, and physical activities!";
    }

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: const BoxDecoration(color: Color(0xFFEAE2FF), shape: BoxShape.circle),
            child: Icon(icon, size: 80, color: richPurple),
          ),
          const SizedBox(height: 32),
          const Text('You are a', style: TextStyle(fontSize: 20, color: Colors.black54)),
          Text('$_finalResult Learner!', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: richPurple)),
          const SizedBox(height: 16),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: richPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => Navigator.of(context).pop(), // Goes back to menu
              child: const Text('Start Adaptive Learning', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

// ========================================================================= //
// VIDEOS PAGE (DYNAMIC YOUTUBE LINKS & THUMBNAILS)
// ========================================================================= //

class VideosPage extends StatelessWidget {
  final String userMI;

  const VideosPage({super.key, required this.userMI});

  // Notice I added 'videoId' to each of these so we can grab the thumbnail!
  List<Map<String, dynamic>> _getVideoList() {
    if (userMI == 'Visual') {
      return [
        {'title': 'How the Solar System Works', 'sub': 'Science • 4 mins', 'videoId': 'libKVRa01L8'},
        {'title': 'Color Theory Basics', 'sub': 'Art • 5 mins', 'videoId': 'L1CK9bE3H_s'},
        {'title': 'Visualizing Fractions', 'sub': 'Math • 6 mins', 'videoId': 'p33BYf1NDAE'},
      ];
    } else if (userMI == 'Auditory') {
      return [
        {'title': 'The Science of Sound', 'sub': 'Science • 5 mins', 'videoId': '3-xKZKxXuu0'},
        {'title': 'Learn Math Through Music', 'sub': 'Math • 4 mins', 'videoId': '4lJkbs_tG-I'},
        {'title': 'History of Space (Audiobook)', 'sub': 'History • 10 mins', 'videoId': '8bjeEke7icE'},
      ];
    } else if (userMI == 'Kinesthetic') {
      return [
        {'title': 'Dance Along to Math', 'sub': 'Math • 3 mins', 'videoId': '1bPEq_vFGEE'},
        {'title': 'DIY Science Experiments', 'sub': 'Science • 8 mins', 'videoId': 'McVpXiSttnU'},
        {'title': 'Yoga for Kids: Animals', 'sub': 'Physical • 15 mins', 'videoId': 'KAT5NiWHFIU'},
      ];
    } else {
      // Default / Logical fallback
      return [
        {'title': 'Fun Math Puzzles', 'sub': 'Logic • 5 mins', 'videoId': 'OymSpswaIqM'},
        {'title': 'How Computers Work', 'sub': 'Tech • 6 mins', 'videoId': 'O5nskjZ_GoI'},
        {'title': 'Logic Gates Explained', 'sub': 'Tech • 8 mins', 'videoId': 'XroZQZhJ5Xo'},
      ];
    }
  }

  Future<void> _launchYouTube(String videoId) async {
    final Uri url = Uri.parse('https://www.youtube.com/watch?v=$videoId');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);
    
    final videos = _getVideoList();

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        centerTitle: true,
        title: Text('$userMI Videos', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16.0, left: 16.0),
                child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.of(context).pop()),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Text('Recommended for $userMI Learners', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(24.0),
                  itemCount: videos.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final video = videos[index];
                    return _buildVideoCard(
                      title: video['title'],
                      subtitle: video['sub'],
                      videoId: video['videoId'], // Passing the ID to the card!
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoCard({required String title, required String subtitle, required String videoId}) {
    const Color richPurple = Color(0xFF35155D);
    
    // The secret YouTube thumbnail URL!
    final String thumbnailUrl = 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

    return GestureDetector(
      onTap: () => _launchYouTube(videoId), 
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(20), 
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thumbnail Image Area
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // The actual YouTube Thumbnail
                  Image.network(
                    thumbnailUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback just in case the internet is slow or thumbnail fails
                      return Container(height: 180, color: Colors.grey.shade300, child: const Icon(Icons.broken_image, size: 50, color: Colors.grey));
                    },
                  ),
                  // A dark overlay so the play button stands out
                  Container(
                    height: 180,
                    color: Colors.black.withOpacity(0.3),
                  ),
                  // The Play Button Icon
                  const Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
                ],
              ),
            ),
            
            // Text Area
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                        const SizedBox(height: 4),
                        Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Color(0xFFEAE2FF), shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow, color: richPurple),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================================================= //
// LEARN PAGE AND COMPONENTS
// ========================================================================= //

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  double _calculateProgress(Map<String, bool> progressData, List<String> taskKeys) {
    if (taskKeys.isEmpty) return 0.0;
    int completedCount = 0;
    for (String key in taskKeys) {
      if (progressData[key] == true) {
        completedCount++;
      }
    }
    return completedCount / taskKeys.length;
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Learn', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: veryLightLavender, 
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16.0, left: 16.0),
                child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.of(context).pop()),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Text('Available Topics', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              ),
              Expanded(
                child: ValueListenableBuilder<Map<String, bool>>(
                  valueListenable: AppData.taskProgress,
                  builder: (context, progressData, child) {
                    return GridView.count(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.85, 
                      children: [
                        // Topic 1
                        _TopicCard(
                          title: 'The Solar\nSystem',
                          icon: Icons.rocket_launch_rounded,
                          color: Colors.blueAccent,
                          progress: _calculateProgress(progressData, ['solar_video', 'solar_quiz']),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TopicDetailPage(topicTitle: 'The Solar System'))),
                        ),
                        // Topic 2
                        _TopicCard(
                          title: 'Fractions &\nDecimals',
                          icon: Icons.pie_chart_rounded,
                          color: Colors.orangeAccent,
                          progress: _calculateProgress(progressData, ['fraction_video', 'fraction_quiz']),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TopicDetailPage(topicTitle: 'Fraction and Decimals'))),
                        ),
                        // Topic 3
                        _TopicCard(
                          title: 'The Water\nCycle',
                          icon: Icons.water_drop_rounded,
                          color: Colors.cyan,
                          progress: _calculateProgress(progressData, ['water_video', 'water_quiz']),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TopicDetailPage(topicTitle: 'The Water Cycle'))),
                        ),
                        // Topic 4
                        _TopicCard(
                          title: 'Basic\nGeometry',
                          icon: Icons.category_rounded,
                          color: Colors.purpleAccent,
                          progress: _calculateProgress(progressData, ['geometry_video', 'geometry_quiz']),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TopicDetailPage(topicTitle: 'Basic Geometry'))),
                        ),
                        // Topic 5
                        _TopicCard(
                          title: 'The Human\nBody',
                          icon: Icons.accessibility_new_rounded,
                          color: Colors.redAccent,
                          progress: _calculateProgress(progressData, ['body_video', 'body_quiz']),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TopicDetailPage(topicTitle: 'The Human Body'))),
                        ),
                        // Topic 6
                        _TopicCard(
                          title: 'World\nGeography',
                          icon: Icons.public_rounded,
                          color: Colors.green,
                          progress: _calculateProgress(progressData, ['geography_video', 'geography_quiz']),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TopicDetailPage(topicTitle: 'World Geography'))),
                        ),
                      ],
                    );
                  }
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final double progress;
  final VoidCallback onTap; 

  const _TopicCard({required this.title, required this.icon, required this.color, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    int percentage = (progress * 100).round();

    return InkWell(
      onTap: onTap, 
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(24), 
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 32),
              ),
              Text(title, style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold, height: 1.2)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Progress', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
                      Text('$percentage%', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress, 
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// TOPIC DETAIL PAGE
// ========================================================================= //
class TopicDetailPage extends StatelessWidget {
  final String topicTitle;

  const TopicDetailPage({super.key, required this.topicTitle});

  String _getTopicPrefix(String title) {
    switch (title) {
      case 'The Solar System': return 'solar';
      case 'Fraction and Decimals': return 'fraction';
      case 'The Water Cycle': return 'water';
      case 'Basic Geometry': return 'geometry';
      case 'The Human Body': return 'body';
      case 'World Geography': return 'geography';
      default: return 'solar';
    }
  }

  // Real YouTube Educational Videos!
  String _getVideoId(String title) {
    switch (title) {
      case 'The Solar System': return 'libKVRa01L8'; // National Geographic Space
      case 'Fraction and Decimals': return 'p33BYf1NDAE'; // Math Antics
      case 'The Water Cycle': return 'KM-59ljA4Bs'; // SciShow Kids
      case 'Basic Geometry': return '3nLpDmM95Xw'; // Math Antics Geometry
      case 'The Human Body': return 'rgtejsOcpzw'; // Kids Health
      case 'World Geography': return 'qI43E94MhEg'; // 7 Continents
      default: return 'libKVRa01L8';
    }
  }

  Color _getTopicColor(String title) {
    switch (title) {
      case 'The Solar System': return Colors.blueAccent;
      case 'Fraction and Decimals': return Colors.orangeAccent;
      case 'The Water Cycle': return Colors.cyan;
      case 'Basic Geometry': return Colors.purpleAccent;
      case 'The Human Body': return Colors.redAccent;
      case 'World Geography': return Colors.green;
      default: return Colors.blueAccent;
    }
  }

  void _markTaskComplete(String taskKey) {
    final currentData = Map<String, bool>.from(AppData.taskProgress.value);
    currentData[taskKey] = true;
    AppData.taskProgress.value = currentData;
  }

  Future<void> _launchYouTube(String videoId, String prefix) async {
    _markTaskComplete('${prefix}_video');
    final Uri url = Uri.parse('https://www.youtube.com/watch?v=$videoId');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  Widget _buildTopicContent(String title) {
    const TextStyle bodyStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87, height: 1.6);
    const TextStyle headerStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.deepOrange);

    if (title == 'The Solar System') {
      return const Text("I. The Sun\n • The center of the Solar System\n • Source of our light and heat\n\nII. The Eight Planets\n • Inner: Mercury, Venus, Earth, Mars\n • Outer: Jupiter, Saturn, Uranus, Neptune\n\nIII. Earth and the Moon\n • Earth's rotation (day and night)\n • Earth's revolution (seasons)\n • Phases of the Moon", style: bodyStyle);
    } else if (title == 'Fraction and Decimals') {
      return RichText(text: const TextSpan(style: bodyStyle, children: [
        TextSpan(text: "FRACTION\n", style: headerStyle),
        TextSpan(text: "A fraction represents a part of a whole.\n\n"),
        TextSpan(text: "Numerator", style: TextStyle(fontWeight: FontWeight.bold)),
        TextSpan(text: " – the top number (parts taken).\n"),
        TextSpan(text: "Denominator", style: TextStyle(fontWeight: FontWeight.bold)),
        TextSpan(text: " – the bottom number (total equal parts)."),
      ]));
    } else if (title == 'The Water Cycle') {
      return const Text("I. Evaporation\n • The sun heats up water, turning it into vapor.\n\nII. Condensation\n • Water vapor cools as it rises, forming clouds.\n\nIII. Precipitation\n • Water falls back to Earth as rain, snow, or hail.\n\nIV. Collection\n • Water gathers in oceans, ready to start again!", style: bodyStyle);
    } else if (title == 'Basic Geometry') {
      return const Text("I. 2D Shapes (Flat Shapes)\n • Circle: Round, no corners.\n • Triangle: 3 sides.\n • Square: 4 equal sides.\n\nII. 3D Shapes (Solid Shapes)\n • Sphere: Like a ball.\n • Cube: Like a box.\n\nIII. Angles\n • Acute: Less than 90°.\n • Right: Exactly 90°.", style: bodyStyle);
    } else if (title == 'The Human Body') {
      return const Text("I. The Skeleton\n • Gives structure and protects organs (206 bones!).\n\nII. The Muscles\n • Pull on bones to help us move.\n\nIII. Heart & Lungs\n • The heart pumps blood.\n • Lungs bring in oxygen.\n\nIV. The Brain\n • The control center.", style: bodyStyle);
    } else if (title == 'World Geography') {
      return const Text("I. Continents\n • Africa, Antarctica, Asia, Australia, Europe, North America, South America.\n\nII. Oceans\n • Pacific, Atlantic, Indian, Southern, Arctic.\n\nIII. The Equator\n • An imaginary line dividing Northern and Southern Hemispheres.", style: bodyStyle);
    } else {
      return const Text("Content coming soon...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
    }
  }

  // Updated to show YouTube thumbnails automatically!
  Widget _buildActionCard(BuildContext context, String label, IconData icon, Color color, {String? videoId, VoidCallback? onTap}) {
    String? thumbnailUrl = videoId != null ? 'https://img.youtube.com/vi/$videoId/hqdefault.jpg' : null;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white, 
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
            borderRadius: BorderRadius.circular(20)
          ),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,
                    children: [
                      if (thumbnailUrl != null) 
                        Image.network(thumbnailUrl, fit: BoxFit.cover)
                      else 
                        Container(color: color.withOpacity(0.1)),
                        
                      if (thumbnailUrl != null) ...[
                        Container(color: Colors.black.withOpacity(0.3)),
                        const Icon(Icons.play_circle_fill, size: 50, color: Colors.white),
                      ] else 
                        Icon(Icons.quiz_rounded, size: 50, color: color),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 6),
                    Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);
    Color topicColor = _getTopicColor(topicTitle);
    
    String prefix = _getTopicPrefix(topicTitle);
    String videoId = _getVideoId(topicTitle);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Topic Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity, 
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        decoration: BoxDecoration(color: topicColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
                        child: Text(topicTitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ),
                      Padding(padding: const EdgeInsets.all(24.0), child: _buildTopicContent(topicTitle)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // === THE UPDATED ROW === //
                Row(
                  children: [
                    // Video Card
                    _buildActionCard(context, 'Watch Video', Icons.play_arrow_rounded, topicColor, videoId: videoId, onTap: () {
                      _launchYouTube(videoId, prefix);
                    }),
                    const SizedBox(width: 16),
                    
                    // Quiz Card - Smart Routing!
                    _buildActionCard(context, 'Take Quiz', Icons.edit_note_rounded, topicColor, onTap: () {
                      if (topicTitle == 'The Solar System') {
                        // 1. Instantly update progress for the form
                        _markTaskComplete('${prefix}_quiz');
                        
                        // 2. Open YOUR existing WebView page with the required arguments!
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => TestYourKnowledgePage(
                          topicTitle: topicTitle,
                          topicPrefix: prefix,
                          formUrl: 'https://docs.google.com/forms/d/e/1FAIpQLSdDq0zNiaHDeC61t7d7zBSKLU70f0b7lE2c9aoe49IsxwMQ6g/viewform', // Your exact Google Form link
                        )));
                        
                      } else {
                        // 3. For all other topics, open the Interactive Quiz
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => InteractiveQuizPage(
                          topicTitle: topicTitle, 
                          topicPrefix: prefix, 
                          themeColor: topicColor
                        )));
                      }
                    }),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// INTERACTIVE QUIZ PAGE (For the other 5 topics)
// ========================================================================= //
class InteractiveQuizPage extends StatefulWidget {
  final String topicTitle;
  final String topicPrefix;
  final Color themeColor;

  const InteractiveQuizPage({super.key, required this.topicTitle, required this.topicPrefix, required this.themeColor});

  @override
  State<InteractiveQuizPage> createState() => _InteractiveQuizPageState();
}

class _InteractiveQuizPageState extends State<InteractiveQuizPage> {
  int _currentIndex = 0;
  int _score = 0;
  bool _answered = false;
  String _selectedAnswer = '';

  List<Map<String, dynamic>> _getQuestions() {
    switch (widget.topicTitle) {
      case 'Fraction and Decimals':
        return [
          {'q': 'In 3/4, what is the number 3 called?', 'options': ['Denominator', 'Numerator', 'Decimal', 'Whole'], 'answer': 'Numerator'},
          {'q': 'What does 0.75 represent?', 'options': ['75 Tenths', '75 Hundredths', '75 Thousandths', '7.5'], 'answer': '75 Hundredths'},
        ];
      case 'The Water Cycle':
        return [
          {'q': 'What happens during evaporation?', 'options': ['Water turns to gas', 'Gas turns to liquid', 'It rains', 'Snow falls'], 'answer': 'Water turns to gas'},
          {'q': 'Which is a form of precipitation?', 'options': ['Clouds', 'Vapor', 'Rain', 'Sunlight'], 'answer': 'Rain'},
        ];
      case 'Basic Geometry':
        return [
          {'q': 'How many sides does a triangle have?', 'options': ['2', '3', '4', '5'], 'answer': '3'},
          {'q': 'What angle is exactly 90 degrees?', 'options': ['Acute', 'Obtuse', 'Right', 'Straight'], 'answer': 'Right'},
        ];
      case 'The Human Body':
        return [
          {'q': 'Which organ pumps blood?', 'options': ['Lungs', 'Brain', 'Heart', 'Stomach'], 'answer': 'Heart'},
          {'q': 'How many bones does an adult human have?', 'options': ['100', '206', '350', '50'], 'answer': '206'},
        ];
      case 'World Geography':
        return [
          {'q': 'How many continents are there?', 'options': ['5', '6', '7', '8'], 'answer': '7'},
          {'q': 'What imaginary line divides the Earth in half?', 'options': ['Prime Meridian', 'The Equator', 'Tropic of Cancer', 'Time Zone'], 'answer': 'The Equator'},
        ];
      default:
        return [
          {'q': 'Ready to learn?', 'options': ['Yes', 'No', 'Maybe', 'Always'], 'answer': 'Always'}
        ];
    }
  }

  void _checkAnswer(String option, String correctAnswer) {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selectedAnswer = option;
      if (option == correctAnswer) _score++;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      final questions = _getQuestions();
      if (_currentIndex < questions.length - 1) {
        setState(() {
          _currentIndex++;
          _answered = false;
          _selectedAnswer = '';
        });
      } else {
        _showResultsDialog(questions.length);
      }
    });
  }

  void _showResultsDialog(int totalQuestions) {
    if (_score == totalQuestions) {
      final currentData = Map<String, bool>.from(AppData.taskProgress.value);
      currentData['${widget.topicPrefix}_quiz'] = true;
      AppData.taskProgress.value = currentData;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _score == totalQuestions ? 'Perfect Score! 🌟' : 'Good Try! 👍',
          textAlign: TextAlign.center,
          style: TextStyle(color: widget.themeColor, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'You got $_score out of $totalQuestions correct!\n\n${_score == totalQuestions ? 'Your progress bar has been updated!' : 'Try again to get 100% and update your progress!'}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: widget.themeColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () {
                Navigator.of(context).pop(); 
                Navigator.of(context).pop(); 
              },
              child: const Text('Continue', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = _getQuestions();
    final question = questions[_currentIndex];
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: const Color(0xFF35155D),
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Knowledge Check', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(value: (_currentIndex + 1) / questions.length, backgroundColor: Colors.grey.shade300, valueColor: AlwaysStoppedAnimation<Color>(widget.themeColor), minHeight: 10, borderRadius: BorderRadius.circular(10)),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: widget.themeColor.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: Text(question['q'], textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: widget.themeColor)),
                ),
                const SizedBox(height: 32),
                ...List.generate((question['options'] as List).length, (index) {
                  String option = question['options'][index];
                  bool isCorrect = option == question['answer'];
                  bool isSelected = _selectedAnswer == option;
                  Color buttonColor = Colors.white;
                  Color textColor = Colors.black87;
                  if (_answered) {
                    if (isCorrect) { buttonColor = Colors.green; textColor = Colors.white; } 
                    else if (isSelected) { buttonColor = Colors.redAccent; textColor = Colors.white; }
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: InkWell(
                      onTap: () => _checkAnswer(option, question['answer']),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
                        decoration: BoxDecoration(color: buttonColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: _answered ? buttonColor : Colors.grey.shade300, width: 2)),
                        child: Text(option, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// TEST YOUR KNOWLEDGE PAGE (WITH ACTIVE WEBVIEW & PROGRESS TRACKING)
// ========================================================================= // Make sure this is imported at the top!

class TestYourKnowledgePage extends StatefulWidget {
  final String topicTitle;
  final String topicPrefix;
  final String formUrl;

  const TestYourKnowledgePage({
    super.key, 
    required this.topicTitle, 
    required this.topicPrefix,
    required this.formUrl,
  });

  @override
  State<TestYourKnowledgePage> createState() => _TestYourKnowledgePageState();
}

class _TestYourKnowledgePageState extends State<TestYourKnowledgePage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    // --- MAGIC HAPPENS HERE ---
    // Update the progress bar as soon as they open the quiz!
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentData = Map<String, bool>.from(AppData.taskProgress.value);
      currentData['${widget.topicPrefix}_quiz'] = true;
      AppData.taskProgress.value = currentData;
    });

    // Initialize Webview with the dynamic URL passed to it
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (String url) { 
        setState(() { _isLoading = false; }); 
      }))
      ..loadRequest(Uri.parse(widget.formUrl)); 
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);
    const Color formPlaceholderColor = Color(0xFFEAE2FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        centerTitle: true,
        title: Text(widget.topicTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0, bottom: 8.0),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.of(context).pop()),
                    const Expanded(child: Center(child: Text('Test Your Knowledge', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: richPurple)))),
                    const SizedBox(width: 48), 
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(color: formPlaceholderColor, borderRadius: BorderRadius.circular(20)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          WebViewWidget(controller: _controller),
                          if (_isLoading) const Center(child: CircularProgressIndicator(color: richPurple)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// ACCOUNT PAGE (ADAPTIVE WITH LEARNING STYLE BADGE)
// ========================================================================= //

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  // Helper to get the correct Icon and Color for equipped items
  Widget _getEquippedWidget(String itemId, {double size = 24}) {
    switch (itemId) {
      case 'badge_scholar':
        return Icon(Icons.school, color: Colors.blue, size: size);
      case 'badge_genius':
        return Icon(Icons.lightbulb, color: Colors.amber, size: size);
      case 'avatar_robot':
        return Icon(Icons.smart_toy, color: Colors.teal, size: size);
      case 'crown_gold':
        return Icon(Icons.military_tech, color: const Color(0xFFD4AF37), size: size);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                
                // --- AVATAR & CROWN SECTION ---
                Stack(
                  alignment: Alignment.center, // Center the avatar
                  clipBehavior: Clip.none,    // Allow crown to pop out
                  children: [
                    // The Profile Picture Circle
                    ValueListenableBuilder<String>(
                      valueListenable: AppData.equippedAvatar,
                      builder: (context, avatarId, _) {
                        return CircleAvatar(
                          radius: 60,
                          backgroundColor: const Color(0xFFEAE2FF),
                          child: avatarId == 'avatar_robot'
                              ? const Icon(Icons.smart_toy, size: 60, color: Colors.teal)
                              : Icon(Icons.person, size: 60, color: richPurple.withOpacity(0.5)),
                        );
                      }
                    ),

                    // THE FLOATING CROWN (Only shows if equipped)
                    ValueListenableBuilder<String>(
                      valueListenable: AppData.equippedBadge,
                      builder: (context, badgeId, _) {
                        if (badgeId != 'crown_gold') return const SizedBox.shrink();
                        return Positioned(
                          top: -25, // Floats above the head
                          child: _getEquippedWidget('crown_gold', size: 50),
                        );
                      },
                    ),

                    // Camera Icon (Positioned bottom right)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage())),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: richPurple, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    )
                  ],
                ),

                const SizedBox(height: 16),

                // --- NAME & BADGE SECTION ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ValueListenableBuilder<String>(
                      valueListenable: AppData.userName,
                      builder: (context, name, _) {
                        return Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87));
                      },
                    ),
                    const SizedBox(width: 8),
                    // Show the Badge (Scholar/Genius) next to the name
                    ValueListenableBuilder<String>(
                      valueListenable: AppData.equippedBadge,
                      builder: (context, badgeId, _) {
                        if (badgeId == 'crown_gold' || badgeId == 'none') return const SizedBox.shrink();
                        return _getEquippedWidget(badgeId, size: 28);
                      },
                    ),
                  ],
                ),

                ValueListenableBuilder<String>(
                  valueListenable: AppData.userGmail,
                  builder: (context, gmail, _) {
                    return Text(gmail, style: const TextStyle(fontSize: 16, color: Colors.black54));
                  },
                ),
                
                const SizedBox(height: 12),

                ValueListenableBuilder<String?>(
                  valueListenable: AppData.learningStyle,
                  builder: (context, style, child) {
                    if (style == null) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: richPurple, borderRadius: BorderRadius.circular(20)),
                      child: Text('$style Learner', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    );
                  }
                ),

                const SizedBox(height: 32),

                // --- PROFILE DETAILS CARD ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    children: [
                      ValueListenableBuilder<String>(
                        valueListenable: AppData.userGrade,
                        builder: (context, grade, _) => _buildProfileDetailRow(Icons.school_outlined, 'Grade Level', grade, richPurple),
                      ),
                      const Divider(height: 30),
                      ValueListenableBuilder<String>(
                        valueListenable: AppData.userAge,
                        builder: (context, age, _) => _buildProfileDetailRow(Icons.cake_outlined, 'Age', age, richPurple),
                      ),
                      const Divider(height: 30),
                      ValueListenableBuilder<String>(
                        valueListenable: AppData.userSchool,
                        builder: (context, school, _) => _buildProfileDetailRow(Icons.location_on_outlined, 'School', school, richPurple),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: richPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage())),
                    child: const Text('Edit Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileDetailRow(IconData icon, String label, String value, Color iconColor) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 28),
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.black54)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }
}

// ========================================================================= //
// OTHER SIDEBAR / DRAWER SCREENS
// ========================================================================= //

class AssessmentHistoryPage extends StatelessWidget {
  const AssessmentHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Assessment History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildTopicSection('The Solar System', richPurple),
              const SizedBox(height: 24),
              _buildTopicSection('Fraction and Decimals', richPurple),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopicSection(String title, Color themeColor) {
    const Color cardBodyLavender = Color(0xFFEAE2FF);
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(color: themeColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)), child: const Text('0%', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Test Scores', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildTestScoreBadge('Test 1', '0%', cardBodyLavender, themeColor),
                    const SizedBox(width: 12),
                    _buildTestScoreBadge('Test 2', '0%', cardBodyLavender, themeColor),
                    const SizedBox(width: 12),
                    _buildTestScoreBadge('Test 3', '0%', cardBodyLavender, themeColor),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Insights', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 12),
                _buildStrengthStruggleRow(Icons.arrow_upward, 'Strengths:', 'Not enough data yet', Colors.green),
                const SizedBox(height: 12),
                _buildStrengthStruggleRow(Icons.arrow_downward, 'Struggles:', 'Not enough data yet', Colors.orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestScoreBadge(String label, String score, Color bgColor, Color textColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor.withValues(alpha: 0.7))),
            const SizedBox(height: 4),
            Text(score, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildStrengthStruggleRow(IconData icon, String label, String value, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 14)),
        Expanded(child: Text(value, style: const TextStyle(color: Colors.black54, fontSize: 14, fontStyle: FontStyle.italic))),
      ],
    );
  }
}

class SavedContentPage extends StatelessWidget {
  const SavedContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Saved Contents', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: veryLightLavender,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: richPurple)),
                const SizedBox(height: 12),
                _buildEmptyStateCard(richPurple),
                const SizedBox(height: 32),
                const Text('Last Week', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: richPurple)),
                const SizedBox(height: 12),
                _buildEmptyStateCard(richPurple),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard(Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Center(
        child: Text('No items saved in this period.', style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
      ),
    );
  }
}

class ParentGuidebookPage extends StatelessWidget {
  const ParentGuidebookPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Parent Guidebook', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: veryLightLavender,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildParagraph("Welcome to our learning app! This app is designed to support children's learning through fun, interactive activities. It helps students develop different skills while enjoying the learning process."),
                const SizedBox(height: 16),
                _buildSection("The purpose of the app is to:", [
                  "Help children learn in an engaging and interactive way.", 
                  "Support different learning styles and abilities.", 
                  "Encourage creativity, critical thinking, and problem-solving."
                ]),
                _buildSection("The app includes:", [
                  "Interactive learning activities", 
                  "Educational games", 
                  "Visual and audio learning materials", 
                  "Reward or feedback systems to motivate children", 
                  "These features help make learning enjoyable and effective."
                ]),
                _buildSection("Parents can support their child by:", [
                  "Encouraging regular use of the app for learning.", 
                  "Assisting younger children when needed.", 
                  "Monitoring their child's progress and activities."
                ]),
                _buildSection("While the app is designed for learning, it is important to maintain balanced screen time. Parents are encouraged to:", [
                  "Set appropriate time limits.", 
                  "Allow breaks between activities.", 
                  "Encourage other learning activities such as reading and play."
                ]),
                _buildSection("The app is designed to provide a safe learning environment for children. Parents should:", [
                  "Guide their child in using the app responsibly.", 
                  "Ensure that personal information is not shared online.", 
                  "Supervise younger children while using the app."
                ]),
                _buildParagraph("If parents have questions or need assistance, they may contact the app developers or support team for help."),
                const SizedBox(height: 16),
                _buildParagraph("Thank you for supporting your child's learning journey. With your guidance and encouragement, this app can become a helpful tool in developing your child's skills and confidence."),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(text, style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5));
  }

  Widget _buildSection(String title, List<String> bullets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5)),
        const SizedBox(height: 4),
        ...bullets.map((bullet) => Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.5, fontWeight: FontWeight.bold)),
                  Expanded(child: Text(bullet, style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5))),
                ],
              ),
            )),
        const SizedBox(height: 16),
      ],
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(title: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: veryLightLavender, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]),
                child: Column(
                  children: [
                    SwitchListTile(
                      activeThumbColor: richPurple, secondary: const Icon(Icons.notifications_outlined, color: richPurple),
                      title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
                      value: _notificationsEnabled, onChanged: (bool value) { setState(() { _notificationsEnabled = value; }); },
                    ),
                    const Divider(height: 1),
                    _buildSettingsTile(Icons.lock_outline, 'Privacy & Security', richPurple),
                    const Divider(height: 1),
                    _buildSettingsTile(Icons.help_outline, 'Help & Support', richPurple),
                    const Divider(height: 1),
                    _buildSettingsTile(Icons.info_outline, 'About', richPurple),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Center(child: Text('App Version 1.0.0', style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, Color iconColor) {
    return ListTile(leading: Icon(icon, color: iconColor), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey), onTap: () {});
  }
}

// ========================================================================= //
// ORBIT GAME (SOLAR SYSTEM ORDERING)
// ========================================================================= //

class OrbitGamePage extends StatefulWidget {
  const OrbitGamePage({super.key});

  @override
  State<OrbitGamePage> createState() => _OrbitGamePageState();
}

class _OrbitGamePageState extends State<OrbitGamePage> {
  final Map<int, String> _correctOrder = {
    1: 'Mercury', 2: 'Venus', 3: 'Earth', 4: 'Mars',
    5: 'Jupiter', 6: 'Saturn', 7: 'Uranus', 8: 'Neptune'
  };

  // Initial shuffled list
  final List<String> _planets = [
    'Jupiter', 'Mars', 'Neptune', 'Mercury', 'Saturn', 'Earth', 'Uranus', 'Venus'
  ];

  final Map<int, String> _placedPlanets = {};
  bool _gameComplete = false;

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Orbit Game', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: veryLightLavender,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _gameComplete ? "Great Job! The Solar System is correct!" : "Drag the planets to their correct orbit!",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: richPurple),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    // ORBITS (DROP ZONES)
                    Expanded(
                      flex: 2,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: 8,
                        itemBuilder: (context, index) {
                          int orbitNum = index + 1;
                          return DragTarget<String>(
                            builder: (context, candidateData, rejectedData) {
                              String? placedPlanet = _placedPlanets[orbitNum];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                height: 50,
                                decoration: BoxDecoration(
                                  color: placedPlanet != null ? Colors.green.shade100 : Colors.white,
                                  border: Border.all(color: candidateData.isNotEmpty ? Colors.green : Colors.grey.shade300, width: 2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    placedPlanet ?? 'Orbit $orbitNum',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: placedPlanet != null ? Colors.green.shade800 : Colors.grey,
                                    ),
                                  ),
                                ),
                              );
                            },
                            onWillAcceptWithDetails: (data) => _placedPlanets[orbitNum] == null,
                            onAcceptWithDetails: (data) {
                              setState(() {
                                _placedPlanets[orbitNum] = data.data;
                                _planets.remove(data.data);
                                _checkWinCondition();
                              });
                            },
                          );
                        },
                      ),
                    ),
                    // PLANETS (DRAGGABLES)
                    Expanded(
                      flex: 1,
                      child: Container(
                        color: const Color(0xFFEAE2FF),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _planets.length,
                          itemBuilder: (context, index) {
                            return Draggable<String>(
                              data: _planets[index],
                              feedback: Material(
                                color: Colors.transparent,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: richPurple, borderRadius: BorderRadius.circular(8)),
                                  child: Text(_planets[index], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              childWhenDragging: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                height: 40,
                                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                height: 40,
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)]),
                                child: Center(child: Text(_planets[index], style: const TextStyle(fontWeight: FontWeight.bold, color: richPurple))),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_gameComplete)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // ---> REWARD BUTTON <---
                      ValueListenableBuilder<Map<String, bool>>(
                        valueListenable: AppData.taskProgress,
                        builder: (context, progressMap, child) {
                          bool isAlreadyClaimed = progressMap['orbit_game'] == true;

                          return ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green, 
                              disabledBackgroundColor: Colors.grey, 
                              foregroundColor: Colors.white, 
                              disabledForegroundColor: Colors.white, 
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: isAlreadyClaimed 
                                ? null 
                                : () {
                                    markTaskComplete(context, 'orbit_game', 'the Orbit Game');
                                  },
                            icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star),
                            label: Text(
                              isAlreadyClaimed ? 'Reward Claimed!' : 'Claim Reward!', 
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      
                      // ---> ORIGINAL PLAY AGAIN BUTTON <---
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: richPurple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _placedPlanets.clear();
                            _planets.addAll(['Jupiter', 'Mars', 'Neptune', 'Mercury', 'Saturn', 'Earth', 'Uranus', 'Venus']);
                            _gameComplete = false;
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text("Play Again"),
                      ),
                    ],
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }

  void _checkWinCondition() {
    if (_placedPlanets.length == 8) {
      bool allCorrect = true;
      _placedPlanets.forEach((orbit, planet) {
        if (_correctOrder[orbit] != planet) allCorrect = false;
      });

      if (allCorrect) {
        setState(() { _gameComplete = true; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Correct! You ordered the Solar System!"), backgroundColor: Colors.green));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Oops! Some planets are in the wrong orbit. Resetting..."), backgroundColor: Colors.red));
        Future.delayed(const Duration(seconds: 2), () {
           setState(() {
             _placedPlanets.clear();
             _planets.clear();
             _planets.addAll(['Jupiter', 'Mars', 'Neptune', 'Mercury', 'Saturn', 'Earth', 'Uranus', 'Venus']);
           });
        });
      }
    }
  }
}

// ========================================================================= //
// FRACTION GAME (MATCH FRACTION TO PIE)
// ========================================================================= //

class FractionGamePage extends StatefulWidget {
  const FractionGamePage({super.key});

  @override
  State<FractionGamePage> createState() => _FractionGamePageState();
}

class _FractionGamePageState extends State<FractionGamePage> {
  final List<Map<String, dynamic>> _items = [
    {'label': '1/2', 'value': 0.5, 'color': Colors.blue},
    {'label': '1/4', 'value': 0.25, 'color': Colors.red},
    {'label': '3/4', 'value': 0.75, 'color': Colors.orange},
    {'label': '1/3', 'value': 0.33, 'color': Colors.green},
  ];

  final Map<String, bool> _matched = {};

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);
    const Color veryLightLavender = Color(0xFFF7F4FF);

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Fraction Match', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: veryLightLavender,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Text("Drag the fraction to the correct pie chart!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: richPurple)),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    bool isMatched = _matched[item['label']] == true;

                    return DragTarget<String>(
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isMatched ? Colors.green : Colors.grey.shade300, width: 2),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(80, 80),
                                painter: PieChartPainter(percentage: item['value'], color: isMatched ? Colors.green : item['color']),
                              ),
                              const SizedBox(height: 12),
                              if (isMatched)
                                Text(item['label'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green))
                              else
                                const Text("?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey)),
                            ],
                          ),
                        );
                      },
                      onWillAcceptWithDetails: (data) => !isMatched,
                      onAcceptWithDetails: (data) {
                        if (data.data == item['label']) {
                          setState(() { _matched[item['label']] = true; });
                        }
                      },
                    );
                  },
                ),
              ),
              // We check if all 4 items have been successfully matched
              if (_matched.length == _items.length)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  color: const Color(0xFFEAE2FF),
                  child: Column(
                    children: [
                      const Text(
                        "Great Job! All fractions matched!",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: richPurple),
                      ),
                      const SizedBox(height: 16),
                      
                      // ---> REWARD BUTTON <---
                      ValueListenableBuilder<Map<String, bool>>(
                        valueListenable: AppData.taskProgress,
                        builder: (context, progressMap, child) {
                          bool isAlreadyClaimed = progressMap['fraction_game'] == true;

                          return ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green, 
                              disabledBackgroundColor: Colors.grey, 
                              foregroundColor: Colors.white, 
                              disabledForegroundColor: Colors.white, 
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: isAlreadyClaimed 
                                ? null 
                                : () {
                                    markTaskComplete(context, 'fraction_game', 'the Fraction Game');
                                  },
                            icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star),
                            label: Text(
                              isAlreadyClaimed ? 'Reward Claimed!' : 'Claim Reward!', 
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      
                      // ---> PLAY AGAIN BUTTON <---
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: richPurple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _matched.clear(); // Resets the game
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text("Play Again"),
                      ),
                    ],
                  ),
                )
              else
                // If they haven't won yet, show the draggable tray!
                Container(
                  height: 100,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  color: const Color(0xFFEAE2FF),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _items.map((item) {
                      if (_matched[item['label']] == true) return const SizedBox(width: 60);
                      return Draggable<String>(
                        data: item['label'],
                        feedback: Material(
                          color: Colors.transparent,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: richPurple, borderRadius: BorderRadius.circular(8)),
                            child: Text(item['label'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        childWhenDragging: Opacity(opacity: 0.5, child: _buildFractionCard(item['label'])),
                        child: _buildFractionCard(item['label']),
                      );
                    }).toList(),
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFractionCard(String label) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)]),
      child: Center(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87))),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final double percentage;
  final Color color;

  PieChartPainter({required this.percentage, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);

    // Draw background circle
    paint.color = Colors.grey.shade200;
    canvas.drawCircle(center, radius, paint);

    // Draw slice
    paint.color = color;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * percentage, true, paint);
    
    // Draw border
    paint.color = Colors.grey.shade400;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;

}

// ========================================================================= //
// DIY SCIENCE EXPERIMENT PAGE
// ========================================================================= //
class DIYScienceExperimentPage extends StatefulWidget {
  const DIYScienceExperimentPage({super.key});

  @override
  State<DIYScienceExperimentPage> createState() => _DIYScienceExperimentPageState();
}

class _DIYScienceExperimentPageState extends State<DIYScienceExperimentPage> {
  final List<bool> _stepsCompleted = [false, false, false, false];

  void _toggleStep(int index) {
    setState(() {
      _stepsCompleted[index] = !_stepsCompleted[index];
    });
  }

  bool get _isAllCompleted => _stepsCompleted.every((step) => step);

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Baking Soda Volcano', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: richPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(16)),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.deepOrange, size: 32),
                  SizedBox(width: 16),
                  Expanded(child: Text('Adult supervision recommended! Gather your materials and follow the steps physically.', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildStepTile(0, 'Step 1: Gather Materials', 'You need: Baking soda, vinegar, dish soap, and a plastic cup.'),
            _buildStepTile(1, 'Step 2: Prepare the Base', 'Put 2 tablespoons of baking soda and a squirt of dish soap into the cup.'),
            _buildStepTile(2, 'Step 3: Move to a Safe Area', 'Place your cup outside or on a large tray.'),
            _buildStepTile(3, 'Step 4: The Eruption!', 'Pour 1/2 cup of vinegar into the cup and watch it erupt!'),
            const SizedBox(height: 32),
            
            // Only show the "Finish" button if all steps are checked!
            // We use ValueListenableBuilder to check if the reward was already claimed!
            if (_isAllCompleted)
              ValueListenableBuilder<Map<String, bool>>(
                valueListenable: AppData.taskProgress,
                builder: (context, progressMap, child) {
                  // Check if the memory says this is already done
                  bool isAlreadyClaimed = progressMap['diy_science'] == true;

                  return ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, // Normal color
                      disabledBackgroundColor: Colors.grey, // The color when disabled!
                      foregroundColor: Colors.white, // Normal text/icon color
                      disabledForegroundColor: Colors.white, // Text/icon color when disabled
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: isAlreadyClaimed 
                        ? null // If claimed, disable the button
                        : () {
                            markTaskComplete(context, 'diy_science', 'the DIY Science Experiment');
                          },
                    icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star),
                    label: Text(
                      isAlreadyClaimed ? 'Reward Claimed!' : 'Claim Reward!', 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTile(int index, String title, String subtitle) {
    bool isDone = _stepsCompleted[index];
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () => _toggleStep(index),
        leading: Icon(
          isDone ? Icons.check_circle : Icons.circle_outlined,
          color: isDone ? Colors.green : Colors.grey,
          size: 32,
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, decoration: isDone ? TextDecoration.lineThrough : null)),
        subtitle: Text(subtitle),
      ),
    );
  }
}

// ========================================================================= //
// DANCE TO 100 PAGE
// ========================================================================= //
class DanceTo100Page extends StatefulWidget {
  const DanceTo100Page({super.key});

  @override
  State<DanceTo100Page> createState() => _DanceTo100PageState();
}

class _DanceTo100PageState extends State<DanceTo100Page> {
  int _currentCount = 0;

  void _addTen() {
    if (_currentCount < 100) {
      setState(() {
        _currentCount += 10;
      });
      
      // If they hit 100, award them!
      if (_currentCount == 100) {
        Future.delayed(const Duration(milliseconds: 500), () {
          markTaskComplete(context, 'dance_100', 'Dancing to 100');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);

    return Scaffold(
      backgroundColor: const Color(0xFFEAE2FF),
      appBar: AppBar(
        title: const Text('Dance to 100', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: richPurple,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_run, size: 80, color: richPurple),
              const SizedBox(height: 16),
              const Text(
                'Do 10 jumping jacks or dance moves, then tap the button!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 48),
              
              // Big Circular Progress Indicator
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: _currentCount / 100,
                      strokeWidth: 20,
                      backgroundColor: Colors.white,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    '$_currentCount',
                    style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: richPurple),
                  ),
                ],
              ),
              const SizedBox(height: 64),
              
              // The +10 Button
              SizedBox(
                width: 200,
                height: 80,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _currentCount == 100 ? Colors.grey : richPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                  ),
                  onPressed: _currentCount == 100 ? null : _addTen,
                  child: const Text(
                    '+10 Moves!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// ADD POST PAGE
// ========================================================================= //
const Color richPurple = Color(0xFF6A1B9A); 

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  final TextEditingController _contentController = TextEditingController();
  final Color richPurple = const Color(0xFF35155D);

  void _publishPost() {
    if (_contentController.text.trim().isEmpty) return;

    // Create the new post map
    final newPost = {
      'author': 'Student', 
      'content': _contentController.text.trim()
    };

    // Update global state (Insert at the top of the list)
    AppData.communityPosts.value = [newPost, ...AppData.communityPosts.value];

    // Clear input and show success
    _contentController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post Published!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Community', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ---> SECTION 1: CREATE POST AREA <---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _contentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: "What's on your mind?",
                      border: InputBorder.none,
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: richPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _publishPost,
                      child: const Text('Publish', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(thickness: 1, height: 1),

          // ---> SECTION 2: INTEGRATED FEED AREA <---
          Expanded(
            child: ValueListenableBuilder<List<Map<String, String>>>(
              valueListenable: AppData.communityPosts,
              builder: (context, posts, child) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: richPurple.withOpacity(0.1),
                          child: Icon(Icons.person, color: richPurple),
                        ),
                        title: Text(posts[index]['author']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(posts[index]['content']!),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ========================================================================= //
// AUDITORY GAME: MUSIC MAKER (3 ROUNDS - 40 STARS)
// ========================================================================= //
class MusicMakerGamePage extends StatefulWidget {
  const MusicMakerGamePage({super.key});

  @override
  State<MusicMakerGamePage> createState() => _MusicMakerGamePageState();
}

class _MusicMakerGamePageState extends State<MusicMakerGamePage> {
  final Color richPurple = const Color(0xFF35155D);
  final Color veryLightLavender = const Color(0xFFF7F4FF);

  // ---> 3 ROUNDS OF INCREASING DIFFICULTY <---
  final List<List<String>> _rounds = [
    ["Do", "Re", "Mi"],                                  // Round 1: Easy (3 notes)
    ["Do", "Mi", "Sol", "Mi", "Do"],                     // Round 2: Medium (5 notes)
    ["Sol", "Fa", "Mi", "Re", "Do", "Re", "Mi"],         // Round 3: Hard (7 notes)
  ];
  
  int _currentRound = 0;
  final List<String> _playerSequence = [];
  
  String _activeNote = ""; 
  bool _isListening = false; 
  bool _gameWon = false;

  void _playTargetSequence() async {
    setState(() {
      _isListening = false;
      _playerSequence.clear();
    });

    await Future.delayed(const Duration(milliseconds: 500));

    // Plays the melody for the current round
    for (String note in _rounds[_currentRound]) {
      if (!mounted) return;
      
      setState(() { _activeNote = note; });
      await Future.delayed(const Duration(milliseconds: 600)); 
      
      setState(() { _activeNote = ""; });
      await Future.delayed(const Duration(milliseconds: 200)); 
    }

    if (!mounted) return;
    setState(() {
      _isListening = true; // Now it's the player's turn!
    });
  }

  void _onNoteTapped(String note) {
    if (!_isListening || _gameWon) return; 

    setState(() {
      _activeNote = note; 
      _playerSequence.add(note);

      int currentIndex = _playerSequence.length - 1;
      List<String> currentTarget = _rounds[_currentRound];

      // Did they tap the WRONG note?
      if (_playerSequence[currentIndex] != currentTarget[currentIndex]) {
        _playerSequence.clear();
        _isListening = false; // Makes them listen to the melody again
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Oops! Listen closely and try this round again!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.redAccent,
            duration: Duration(seconds: 2),
          ),
        );
      } 
      // Did they complete the current sequence CORRECTLY?
      else if (_playerSequence.length == currentTarget.length) {
        _isListening = false;
        
        // Are there more rounds left?
        if (_currentRound < _rounds.length - 1) {
          _currentRound++;
          _playerSequence.clear();
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
              content: Text('Round $_currentRound Clear! 🎵 Great job!', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          // They beat the final round!
          _gameWon = true;
        }
      }
    });

    // Turn off the key highlight after they tap it
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() { _activeNote = ""; });
    });
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['auditory_music_maker'] = true;
    AppData.taskProgress.value = currentProgress;

    // ---> INCREASED REWARD TO 40 STARS <---
    awardLearningStars(context, 40, "Melody Master!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Melody Match', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: veryLightLavender,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Shows current round at the top
              if (!_gameWon)
                Text(
                  "ROUND ${_currentRound + 1} OF 3",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 2),
                ),
              const SizedBox(height: 8),

              Text(
                _gameWon ? "Perfect Harmony! 🎵" : "Watch the pattern, then repeat it!",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              
              if (!_gameWon)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: richPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isListening ? null : _playTargetSequence,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    _playerSequence.isEmpty && !_isListening ? "Play Melody" : "Your Turn!", 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                ),
              
              const Spacer(),

              // Xylophone Keys
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildKey("Do", Colors.red, 200),
                  _buildKey("Re", Colors.orange, 180),
                  _buildKey("Mi", Colors.yellow.shade700, 160),
                  _buildKey("Fa", Colors.green, 140),
                  _buildKey("Sol", Colors.blue, 120),
                ],
              ),
              const SizedBox(height: 40),

              // Reward Button (Now gives 40 Stars!)
              if (_gameWon)
                ValueListenableBuilder<Map<String, bool>>(
                  valueListenable: AppData.taskProgress,
                  builder: (context, progressMap, child) {
                    bool isAlreadyClaimed = progressMap['auditory_music_maker'] == true;

                    return ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: isAlreadyClaimed ? null : _claimReward,
                      icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, size: 28),
                      label: Text(
                        isAlreadyClaimed ? 'Reward Claimed!' : 'Claim 40 Stars!',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKey(String note, Color baseColor, double height) {
    bool isLitUp = _activeNote == note;
    
    return GestureDetector(
      onTap: () => _onNoteTapped(note),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: isLitUp ? 60 : 50, 
        height: isLitUp ? height + 10 : height, 
        decoration: BoxDecoration(
          color: isLitUp ? baseColor.withOpacity(0.6) : baseColor, 
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
          boxShadow: isLitUp 
              ? [BoxShadow(color: baseColor, blurRadius: 15, spreadRadius: 2)] 
              : [const BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
        ),
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          note,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
    );
  }
}

// ========================================================================= //
// AUDITORY GAME: ANIMAL SOUNDS (WARNINGS FIXED)
// ========================================================================= //
class AnimalSoundsGamePage extends StatefulWidget {
  const AnimalSoundsGamePage({super.key});

  @override
  State<AnimalSoundsGamePage> createState() => _AnimalSoundsGamePageState();
}

class _AnimalSoundsGamePageState extends State<AnimalSoundsGamePage> {
  final Color richPurple = const Color(0xFF35155D);
  final Color veryLightLavender = const Color(0xFFF7F4FF);

  int _currentQuestionIndex = 0;
  bool _gameWon = false; // <-- Notice _score is completely gone now!

  final List<Map<String, dynamic>> _questions = [
    {
      'sound': '"MOO!"',
      'options': [
        {'icon': Icons.pets, 'name': 'Dog', 'correct': false},
        {'icon': Icons.cruelty_free, 'name': 'Cow', 'correct': true},
        {'icon': Icons.bug_report, 'name': 'Bug', 'correct': false},
        {'icon': Icons.flutter_dash, 'name': 'Bird', 'correct': false},
      ]
    },
    {
      'sound': '"QUACK!"',
      'options': [
        {'icon': Icons.flutter_dash, 'name': 'Duck', 'correct': true},
        {'icon': Icons.pets, 'name': 'Cat', 'correct': false},
        {'icon': Icons.pest_control_rodent, 'name': 'Mouse', 'correct': false},
        {'icon': Icons.cruelty_free, 'name': 'Rabbit', 'correct': false},
      ]
    },
    {
      'sound': '"ROAR!"',
      'options': [
        {'icon': Icons.bug_report, 'name': 'Beetle', 'correct': false},
        {'icon': Icons.cruelty_free, 'name': 'Sheep', 'correct': false},
        {'icon': Icons.pets, 'name': 'Lion', 'correct': true},
        {'icon': Icons.flutter_dash, 'name': 'Chicken', 'correct': false},
      ]
    },
  ];

  void _answerQuestion(bool isCorrect) {
    if (isCorrect) {
      setState(() {
        if (_currentQuestionIndex < _questions.length - 1) {
          _currentQuestionIndex++;
        } else {
          _gameWon = true;
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Try again! Listen closely.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), 
          backgroundColor: Colors.redAccent, 
          duration: Duration(seconds: 1)
        ),
      );
    }
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['auditory_animal_sounds'] = true;
    AppData.taskProgress.value = currentProgress;

    // Use your existing reward function
    awardLearningStars(context, 20, "Great Listening!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(
        title: const Text('Animal Sounds', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: veryLightLavender,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _gameWon ? _buildVictoryScreen() : _buildQuizScreen(),
        ),
      ),
    );
  }

  Widget _buildQuizScreen() {
    final currentQ = _questions[_currentQuestionIndex];
    final options = currentQ['options'] as List<Map<String, dynamic>>;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Sound ${_currentQuestionIndex + 1} of ${_questions.length}", style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        const Text("Which animal makes this sound?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 60),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)]),
          child: Text(currentQ['sound'], style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: richPurple)),
        ),
        const SizedBox(height: 40),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 1.2),
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              return InkWell(
                onTap: () => _answerQuestion(option['correct']),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: richPurple.withOpacity(0.2), width: 2)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(option['icon'], size: 48, color: richPurple),
                      const SizedBox(height: 8),
                      Text(option['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVictoryScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.stars, color: Colors.amber, size: 100),
        const SizedBox(height: 24),
        const Text("Perfect Pitch!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        const Text("You matched all the animal sounds correctly.", style: TextStyle(fontSize: 18, color: Colors.grey), textAlign: TextAlign.center),
        const SizedBox(height: 40),
        
        ValueListenableBuilder<Map<String, bool>>(
          valueListenable: AppData.taskProgress,
          builder: (context, progressMap, child) {
            bool isAlreadyClaimed = progressMap['auditory_animal_sounds'] == true;

            return ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: isAlreadyClaimed ? null : _claimReward,
              icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, size: 28),
              label: Text(
                isAlreadyClaimed ? 'Reward Claimed!' : 'Claim 20 Stars!', 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
              ),
            );
          },
        ),
      ],
    );
  }
}

// ========================================================================= //
// AUDITORY ACTIVITY 3: PODCAST PLAYER (FIXED REWARDS & PROGRESSION)
// ========================================================================= //
class PlanetFactsPodcastPage extends StatefulWidget {
  const PlanetFactsPodcastPage({super.key});

  @override
  State<PlanetFactsPodcastPage> createState() => _PlanetFactsPodcastPageState();
}

class _PlanetFactsPodcastPageState extends State<PlanetFactsPodcastPage> {
  final Color richPurple = const Color(0xFF35155D);
  bool _isPlaying = false;
  double _progress = 0.0;
  bool _isFinished = false;
  bool _hasClaimedCurrentReward = false; // <-- NEW: Tracks if they claimed this episode's reward!

  int _currentEpisodeIndex = 0;
  final List<Map<String, String>> _episodes = [
    {
      "title": "Ep 1: Mars, The Red Planet", 
      "fact": "Did you know Mars has the largest volcano in the solar system, Olympus Mons? It's three times taller than Mount Everest!"
    },
    {
      "title": "Ep 2: Venus, The Hottest Planet", 
      "fact": "Venus is so hot it can melt lead! Its thick clouds trap the sun's heat like a giant greenhouse."
    },
    {
      "title": "Ep 3: Jupiter's Great Red Spot", 
      "fact": "Jupiter has a massive storm that has been raging for over 300 years. The storm itself is bigger than Earth!"
    },
    {
      "title": "Ep 4: Saturn's Stunning Rings", 
      "fact": "Saturn's rings aren't solid; they are mostly made of chunks of ice and rock. Some are as small as dust, others as big as mountains!"
    },
    {
      "title": "Ep 5: Neptune's Supersonic Winds", 
      "fact": "Hold onto your hats! Winds on Neptune can reach up to 1,200 miles per hour. That's faster than a fighter jet!"
    },
    {
      "title": "Ep 6: Pluto's Icy Heart", 
      "fact": "Pluto may be a tiny dwarf planet, but it has a massive, beautiful heart-shaped glacier made entirely of nitrogen ice!"
    },
  ];

  void _togglePlay() {
    if (_isFinished) return;
    setState(() { _isPlaying = !_isPlaying; });

    if (_isPlaying) {
      _simulateAudio();
    }
  }

  void _simulateAudio() async {
    while (_isPlaying && _progress < 1.0) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        setState(() {
          _progress += 0.02; // Fills up in about 5 seconds for testing
          if (_progress >= 1.0) {
            _progress = 1.0;
            _isPlaying = false;
            _isFinished = true;
          }
        });
      }
    }
  }

  void _nextEpisode() {
    setState(() {
      _currentEpisodeIndex = (_currentEpisodeIndex + 1) % _episodes.length;
      _progress = 0.0;
      _isPlaying = false;
      _isFinished = false;
      _hasClaimedCurrentReward = false; // <-- NEW: Resets the reward button for the next episode!
    });
  }

  void _claimReward() {
    setState(() {
      _hasClaimedCurrentReward = true; // Grays out the button and reveals the Next button
    });

    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['auditory_planet_facts'] = true;
    AppData.taskProgress.value = currentProgress;
    
    awardLearningStars(context, 10, "Great Listening!");
  }

  @override
  Widget build(BuildContext context) {
    final currentEp = _episodes[_currentEpisodeIndex];

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(title: const Text('Planet Facts', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.headphones, size: 100, color: Color(0xFF35155D)),
              const SizedBox(height: 20),
              
              Text(currentEp["title"]!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFF7F4FF), borderRadius: BorderRadius.circular(16)),
                child: Text(currentEp["fact"]!, style: TextStyle(fontSize: 16, color: Colors.grey.shade800, height: 1.5), textAlign: TextAlign.center),
              ),
              const SizedBox(height: 40),
              
              LinearProgressIndicator(value: _progress, minHeight: 12, backgroundColor: Colors.grey.shade300, color: Colors.orange),
              const SizedBox(height: 20),
              
              GestureDetector(
                onTap: _togglePlay,
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: _isFinished ? Colors.grey : Colors.orange,
                  child: Icon(_isFinished ? Icons.check : (_isPlaying ? Icons.pause : Icons.play_arrow), size: 40, color: Colors.white),
                ),
              ),
              const SizedBox(height: 30),

              if (_isFinished)
                Column(
                  children: [
                    // ---> REWARD BUTTON (NOW GRAYS OUT) <---
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _hasClaimedCurrentReward ? Colors.grey : Colors.green, 
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                      ),
                      onPressed: _hasClaimedCurrentReward ? null : _claimReward,
                      icon: Icon(_hasClaimedCurrentReward ? Icons.check_circle : Icons.star, color: Colors.white),
                      label: Text(
                        _hasClaimedCurrentReward ? 'Reward Claimed!' : 'Claim 15 Stars!', 
                        style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // ---> NEXT EPISODE BUTTON (NOW HIDDEN UNTIL CLAIMED) <---
                    if (_hasClaimedCurrentReward)
                      TextButton.icon(
                        onPressed: _nextEpisode, 
                        icon: const Icon(Icons.skip_next, color: Color(0xFF35155D)), 
                        label: const Text("Listen to Next Episode", style: TextStyle(color: Color(0xFF35155D), fontSize: 16, fontWeight: FontWeight.bold))
                      )
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// AUDITORY ACTIVITY 4: STORYTIME WITH QUIZ (NOW WITH REAL AUDIO!)
// ========================================================================= //
class StorytimeAudioPage extends StatefulWidget {
  const StorytimeAudioPage({super.key});

  @override
  State<StorytimeAudioPage> createState() => _StorytimeAudioPageState();
}

class _StorytimeAudioPageState extends State<StorytimeAudioPage> {
  final Color richPurple = const Color(0xFF35155D);
  bool _isListening = true;
  bool _quizPassed = false;
  
  // ---> TTS SETUP <---
  final FlutterTts flutterTts = FlutterTts();
  bool _isPlaying = false;
  
  final String _storyText = "Timmy the turtle was very small, but he had a bright green shell that sparkled in the sun. One day, he saved a little fish who was stuck in the reeds!";

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    // Tells the app what to do when the story finishes reading
    flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  @override
  void dispose() {
    flutterTts.stop(); // Stops the audio if they leave the page early!
    super.dispose();
  }

  Future<void> _speak() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.2); // Makes it sound a little friendlier/younger
    await flutterTts.setSpeechRate(0.4); // Nice and slow for kids
    
    setState(() => _isPlaying = true);
    await flutterTts.speak(_storyText);
  }

  Future<void> _stop() async {
    setState(() => _isPlaying = false);
    await flutterTts.stop();
  }

  void _finishListening() {
    _stop(); // Make sure audio stops when they go to the quiz
    setState(() { _isListening = false; }); 
  }

  void _answerQuiz(bool isCorrect) {
    if (isCorrect) {
      setState(() { _quizPassed = true; });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not quite! Think back to the story.'), backgroundColor: Colors.redAccent));
    }
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['auditory_storytime'] = true;
    AppData.taskProgress.value = currentProgress;
    awardLearningStars(context, 25, "Story Comprehension!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(title: const Text('Audio Storytime', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xFFF7F4FF), borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _quizPassed ? _buildVictory() : (_isListening ? _buildListening() : _buildQuiz()),
        ),
      ),
    );
  }

  Widget _buildListening() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.menu_book, size: 80, color: Colors.blue),
        const SizedBox(height: 20),
        const Text("The Brave Little Turtle", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]),
          child: Text(
            _storyText,
            style: const TextStyle(fontSize: 18, height: 1.5), textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 30),
        
        // ---> NEW PLAY/STOP BUTTON <---
        GestureDetector(
          onTap: _isPlaying ? _stop : _speak,
          child: CircleAvatar(
            radius: 35,
            backgroundColor: _isPlaying ? Colors.redAccent : Colors.green,
            child: Icon(_isPlaying ? Icons.stop : Icons.volume_up, size: 35, color: Colors.white),
          ),
        ),
        const SizedBox(height: 10),
        Text(_isPlaying ? "Tap to Stop" : "Tap to Read Aloud", style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold)),
        
        const SizedBox(height: 40),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: richPurple, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32)),
          onPressed: _finishListening,
          child: const Text("I Finished Listening!", style: TextStyle(fontSize: 18, color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildQuiz() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Pop Quiz!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange)),
        const SizedBox(height: 20),
        const Text("What color was Timmy's shell?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const SizedBox(height: 40),
        _buildQuizButton("Blue", false),
        const SizedBox(height: 12),
        _buildQuizButton("Green", true),
        const SizedBox(height: 12),
        _buildQuizButton("Red", false),
      ],
    );
  }

  Widget _buildQuizButton(String text, bool isCorrect) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: richPurple, side: const BorderSide(color: Color(0xFF35155D), width: 2)),
        onPressed: () => _answerQuiz(isCorrect),
        child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildVictory() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.stars, color: Colors.amber, size: 100),
        const SizedBox(height: 20),
        const Text("Great Memory!", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 30),
        
        ValueListenableBuilder<Map<String, bool>>(
          valueListenable: AppData.taskProgress,
          builder: (context, progressMap, child) {
            bool isAlreadyClaimed = progressMap['auditory_storytime'] == true;

            return ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: isAlreadyClaimed ? null : _claimReward,
              icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, size: 28),
              label: Text(
                isAlreadyClaimed ? 'Reward Claimed!' : 'Claim 25 Stars!', 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
              ),
            );
          },
        ),
      ],
    );
  }
}

// ========================================================================= //
// VISUAL GAME 1: MEMORY MATCH (HARD MODE - 16 CARDS)
// ========================================================================= //
class MemoryMatchGamePage extends StatefulWidget {
  const MemoryMatchGamePage({super.key});

  @override
  State<MemoryMatchGamePage> createState() => _MemoryMatchGamePageState();
}

class _MemoryMatchGamePageState extends State<MemoryMatchGamePage> {
  final Color vibrantBlue = const Color(0xFF1E88E5);
  final Color lightBlueBg = const Color(0xFFE3F2FD);

  late List<IconData> _cards;
  late List<bool> _cardFlips;
  late List<bool> _cardMatches;
  
  int _previousIndex = -1;
  bool _isProcessing = false;
  bool _gameWon = false;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    // 8 pairs of icons now (16 cards total!)
    List<IconData> icons = [
      Icons.star, Icons.star,
      Icons.favorite, Icons.favorite,
      Icons.wb_sunny, Icons.wb_sunny,
      Icons.directions_car, Icons.directions_car,
      Icons.pets, Icons.pets,
      Icons.flight, Icons.flight,
      Icons.rocket_launch, Icons.rocket_launch,
      Icons.music_note, Icons.music_note,
    ];
    icons.shuffle();

    _cards = icons;
    _cardFlips = List<bool>.filled(16, false);
    _cardMatches = List<bool>.filled(16, false);
    _previousIndex = -1;
    _gameWon = false;
    _isProcessing = false;
  }

  void _onCardTapped(int index) {
    if (_isProcessing || _cardFlips[index] || _cardMatches[index]) return;

    setState(() {
      _cardFlips[index] = true;
    });

    if (_previousIndex == -1) {
      _previousIndex = index;
    } else {
      _isProcessing = true;
      if (_cards[_previousIndex] == _cards[index]) {
        setState(() {
          _cardMatches[_previousIndex] = true;
          _cardMatches[index] = true;
          _previousIndex = -1;
          _isProcessing = false;
        });
        _checkWinCondition();
      } else {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            setState(() {
              _cardFlips[_previousIndex] = false;
              _cardFlips[index] = false;
              _previousIndex = -1;
              _isProcessing = false;
            });
          }
        });
      }
    }
  }

  void _checkWinCondition() {
    if (!_cardMatches.contains(false)) {
      setState(() => _gameWon = true);
    }
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['visual_memory_match'] = true;
    AppData.taskProgress.value = currentProgress;
    awardLearningStars(context, 40, "Memory Master!"); // Increased reward!
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vibrantBlue,
      appBar: AppBar(title: const Text('Memory Match', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true, backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: lightBlueBg, borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _gameWon ? _buildVictoryScreen() : _buildGameBoard(),
        ),
      ),
    );
  }

  Widget _buildGameBoard() {
    return Column(
      children: [
        const Text("Find all 8 matching pairs!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 20),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, // 4 columns now!
              crossAxisSpacing: 10, 
              mainAxisSpacing: 10,
              childAspectRatio: 0.8,
            ),
            itemCount: _cards.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _onCardTapped(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: _cardFlips[index] || _cardMatches[index] ? Colors.white : vibrantBlue,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2))],
                    border: Border.all(color: vibrantBlue, width: 2),
                  ),
                  child: Center(
                    child: _cardFlips[index] || _cardMatches[index]
                        ? Icon(_cards[index], size: 40, color: _cardMatches[index] ? Colors.green : vibrantBlue)
                        : const Icon(Icons.help_outline, size: 30, color: Colors.white54),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVictoryScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.visibility, color: Colors.blue, size: 100),
        const SizedBox(height: 24),
        const Text("Perfect Vision!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 40),
        ValueListenableBuilder<Map<String, bool>>(
          valueListenable: AppData.taskProgress,
          builder: (context, progressMap, child) {
            bool isAlreadyClaimed = progressMap['visual_memory_match'] == true;
            return ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: isAlreadyClaimed ? null : _claimReward,
              icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, size: 28, color: Colors.white),
              label: Text(isAlreadyClaimed ? 'Reward Claimed!' : 'Claim 40 Stars!', style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
            );
          },
        ),
        const SizedBox(height: 20),
        TextButton(onPressed: () => setState(() => _initializeGame()), child: const Text("Play Again", style: TextStyle(fontSize: 18, color: Colors.blue, fontWeight: FontWeight.bold)))
      ],
    );
  }
}

// ========================================================================= //
// VISUAL GAME 2: SHADOW MATCH (HARD MODE - 6 SHAPES)
// ========================================================================= //
class ShadowMatchGamePage extends StatefulWidget {
  const ShadowMatchGamePage({super.key});

  @override
  State<ShadowMatchGamePage> createState() => _ShadowMatchGamePageState();
}

class _ShadowMatchGamePageState extends State<ShadowMatchGamePage> {
  final Color richPurple = const Color(0xFF35155D);
  
  final Map<IconData, Color> _shapes = {
    Icons.star: Colors.amber,
    Icons.favorite: Colors.redAccent,
    Icons.change_history: Colors.green, // Triangle
    Icons.circle: Colors.blue,
    Icons.pets: Colors.brown, // Added paw print
    Icons.rocket_launch: Colors.deepPurple, // Added rocket
  };

  late List<IconData> _targets;
  late List<IconData> _choices;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _targets = _shapes.keys.toList()..shuffle();
    _choices = List.from(_targets)..shuffle();
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['visual_shadow_match'] = true;
    AppData.taskProgress.value = currentProgress;
    awardLearningStars(context, 30, "Shape Master!");
  }

  @override
  Widget build(BuildContext context) {
    bool isGameWon = _score == _shapes.length;

    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(title: const Text('Shadow Match', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xFFF7F4FF), borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(isGameWon ? "Perfect Match!" : "Drag the 6 shapes to their shadows!", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center),
              
              // Shadows using Wrap so they don't overflow
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: _targets.map((icon) {
                  return DragTarget<IconData>(
                    builder: (context, candidateData, rejectedData) {
                      return _choices.contains(icon)
                          ? Icon(icon, size: 70, color: Colors.grey.shade300) 
                          : Icon(icon, size: 70, color: _shapes[icon]); 
                    },
                    onWillAcceptWithDetails: (data) => data.data == icon,
                    onAcceptWithDetails: (data) {
                      setState(() {
                        _choices.remove(data.data);
                        _score++;
                      });
                    },
                  );
                }).toList(),
              ),

              const Divider(thickness: 2, height: 40),

              // Colored Shapes using Wrap
              if (!isGameWon)
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: _choices.map((icon) {
                    return Draggable<IconData>(
                      data: icon,
                      feedback: Material(color: Colors.transparent, child: Icon(icon, size: 80, color: _shapes[icon]?.withOpacity(0.8))),
                      childWhenDragging: Icon(icon, size: 70, color: Colors.grey.shade200),
                      child: Icon(icon, size: 70, color: _shapes[icon]),
                    );
                  }).toList(),
                ),

              if (isGameWon)
                ValueListenableBuilder<Map<String, bool>>(
                  valueListenable: AppData.taskProgress,
                  builder: (context, progressMap, child) {
                    bool isAlreadyClaimed = progressMap['visual_shadow_match'] == true;
                    return ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: isAlreadyClaimed ? null : _claimReward,
                      icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, color: Colors.white),
                      label: Text(isAlreadyClaimed ? 'Reward Claimed!' : 'Claim 30 Stars!', style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// VISUAL GAME 3: PIXEL ART STUDIO (HARD MODE - 12x12 GRID)
// ========================================================================= //
class PixelArtGamePage extends StatefulWidget {
  const PixelArtGamePage({super.key});

  @override
  State<PixelArtGamePage> createState() => _PixelArtGamePageState();
}

class _PixelArtGamePageState extends State<PixelArtGamePage> {
  final Color richPurple = const Color(0xFF35155D);
  final int _gridSize = 12; // Increased to 12x12 (144 pixels!)
  late List<Color> _gridColors;
  Color _selectedColor = Colors.black;
  int _pixelsPainted = 0;

  final List<Color> _palette = [
    Colors.black, Colors.red, Colors.orange, Colors.yellow,
    Colors.green, Colors.blue, Colors.purple, Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    _gridColors = List.filled(_gridSize * _gridSize, Colors.white);
  }

  void _paintPixel(int index) {
    if (_gridColors[index] != _selectedColor) {
      setState(() {
        if (_gridColors[index] == Colors.white && _selectedColor != Colors.white) {
          _pixelsPainted++;
        }
        _gridColors[index] = _selectedColor;
      });
    }
  }

  void _handleDrawing(Offset localPosition, double gridWidth) {
    double cellSize = gridWidth / _gridSize;
    int col = (localPosition.dx / cellSize).floor();
    int row = (localPosition.dy / cellSize).floor();
    if (row >= 0 && row < _gridSize && col >= 0 && col < _gridSize) {
      int index = row * _gridSize + col;
      _paintPixel(index);
    }
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['visual_pixel_art'] = true;
    AppData.taskProgress.value = currentProgress;
    awardLearningStars(context, 35, "Master Artist!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(title: const Text('Pixel Art Studio', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xFFF7F4FF), borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text("Draw a complex picture!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 20),
              
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onPanDown: (details) => _handleDrawing(details.localPosition, constraints.maxWidth),
                        onPanUpdate: (details) => _handleDrawing(details.localPosition, constraints.maxWidth),
                        child: Container(
                          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400, width: 2)),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _gridSize),
                            itemCount: _gridSize * _gridSize,
                            itemBuilder: (context, index) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: _gridColors[index],
                                  border: Border.all(color: Colors.grey.shade200, width: 0.5),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _palette.map((color) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 35, height: 35,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: _selectedColor == color ? Colors.blueAccent : Colors.grey, width: _selectedColor == color ? 3 : 1),
                        boxShadow: _selectedColor == color ? [const BoxShadow(color: Colors.blueAccent, blurRadius: 4)] : [],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 30),

              // Now requires 30 pixels to be painted!
              if (_pixelsPainted >= 30)
                ValueListenableBuilder<Map<String, bool>>(
                  valueListenable: AppData.taskProgress,
                  builder: (context, progressMap, child) {
                    bool isAlreadyClaimed = progressMap['visual_pixel_art'] == true;
                    return ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: isAlreadyClaimed ? null : _claimReward,
                      icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, color: Colors.white),
                      label: Text(isAlreadyClaimed ? 'Reward Claimed!' : 'Finish & Claim 35 Stars!', style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================= //
// VISUAL GAME 4: PATTERN PREDICTOR (HARD MODE - TRICKY PATTERNS)
// ========================================================================= //
class PatternPredictorGamePage extends StatefulWidget {
  const PatternPredictorGamePage({super.key});

  @override
  State<PatternPredictorGamePage> createState() => _PatternPredictorGamePageState();
}

class _PatternPredictorGamePageState extends State<PatternPredictorGamePage> {
  final Color richPurple = const Color(0xFF35155D);
  int _currentRound = 0;
  bool _gameWon = false;

  final List<Map<String, dynamic>> _rounds = [
    {
      // AAB Pattern
      "sequence": [Icons.circle, Icons.circle, Icons.star, Icons.circle, Icons.circle],
      "colors": [Colors.blue, Colors.blue, Colors.amber, Colors.blue, Colors.blue],
      "options": [Icons.star, Icons.circle, Icons.change_history, Icons.favorite],
      "correct": Icons.star,
    },
    {
      // ABC Pattern
      "sequence": [Icons.change_history, Icons.square, Icons.star, Icons.change_history, Icons.square],
      "colors": [Colors.green, Colors.blue, Colors.amber, Colors.green, Colors.blue],
      "options": [Icons.favorite, Icons.change_history, Icons.star, Icons.square],
      "correct": Icons.star,
    },
    {
      // ABB Pattern
      "sequence": [Icons.favorite, Icons.circle, Icons.circle, Icons.favorite, Icons.circle],
      "colors": [Colors.red, Colors.purple, Colors.purple, Colors.red, Colors.purple],
      "options": [Icons.circle, Icons.favorite, Icons.change_history, Icons.square],
      "correct": Icons.circle,
    },
  ];

  void _checkAnswer(IconData selected) {
    if (selected == _rounds[_currentRound]["correct"]) {
      if (_currentRound < _rounds.length - 1) {
        setState(() => _currentRound++);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Correct! Now try this one...'), backgroundColor: Colors.green, duration: Duration(seconds: 1)));
      } else {
        setState(() => _gameWon = true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Oops! Look closely at the pattern.'), backgroundColor: Colors.redAccent, duration: Duration(seconds: 1)));
    }
  }

  void _claimReward() {
    final currentProgress = Map<String, bool>.from(AppData.taskProgress.value);
    currentProgress['visual_pattern_predictor'] = true;
    AppData.taskProgress.value = currentProgress;
    awardLearningStars(context, 45, "Genius Logic!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: richPurple,
      appBar: AppBar(title: const Text('Pattern Predictor', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xFFF7F4FF), borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _gameWon ? _buildVictory() : _buildGame(),
        ),
      ),
    );
  }

  Widget _buildGame() {
    var round = _rounds[_currentRound];
    List<IconData> seq = round["sequence"];
    List<Color> cols = round["colors"];
    List<IconData> opts = round["options"];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Round ${_currentRound + 1} of 3", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 2)),
        const SizedBox(height: 10),
        const Text("What comes next?", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 40),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...List.generate(seq.length, (i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Icon(seq[i], size: 40, color: cols[i]))),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Icon(Icons.help_outline, size: 40, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 60),
        
        // Now has 4 options!
        Wrap(
          spacing: 15,
          runSpacing: 15,
          alignment: WrapAlignment.center,
          children: opts.map((opt) {
            return GestureDetector(
              onTap: () => _checkAnswer(opt),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2))]),
                child: Icon(opt, size: 45, color: richPurple),
              ),
            );
          }).toList(),
        )
      ],
    );
  }

  Widget _buildVictory() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.psychology, color: Colors.orange, size: 100),
        const SizedBox(height: 20),
        const Text("Pattern Master!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 40),
        ValueListenableBuilder<Map<String, bool>>(
          valueListenable: AppData.taskProgress,
          builder: (context, progressMap, child) {
            bool isAlreadyClaimed = progressMap['visual_pattern_predictor'] == true;
            return ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: isAlreadyClaimed ? Colors.grey : Colors.green, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: isAlreadyClaimed ? null : _claimReward,
              icon: Icon(isAlreadyClaimed ? Icons.check_circle : Icons.star, color: Colors.white),
              label: Text(isAlreadyClaimed ? 'Reward Claimed!' : 'Claim 45 Stars!', style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            );
          },
        ),
      ],
    );
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // 1. Create the controllers for the fields
  late TextEditingController _nameController;
  late TextEditingController _gmailController;
  late TextEditingController _gradeController;
  late TextEditingController _ageController;
  late TextEditingController _schoolController;

  @override
  void initState() {
    super.initState();
    // 2. Initialize them with the CURRENT values from AppData
    _nameController = TextEditingController(text: AppData.userName.value);
    _gmailController = TextEditingController(text: AppData.userGmail.value);
    _gradeController = TextEditingController(text: AppData.userGrade.value);
    _ageController = TextEditingController(text: AppData.userAge.value);
    _schoolController = TextEditingController(text: AppData.userSchool.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gmailController.dispose();
    _gradeController.dispose();
    _ageController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    // 3. Save the new values back to AppData
    AppData.userName.value = _nameController.text;
    AppData.userGmail.value = _gmailController.text;
    AppData.userGrade.value = _gradeController.text;
    AppData.userAge.value = _ageController.text;
    AppData.userSchool.value = _schoolController.text;

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile Updated!'), backgroundColor: Colors.green),
    );
  }

  // Simple Avatar Picker Dialog
  void _pickAvatar() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Choose Avatar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Replace these icons with actual image paths if you have assets!
                _avatarOption(Icons.face_retouching_natural, Colors.blue),
                _avatarOption(Icons.face_5, Colors.pink),
                _avatarOption(Icons.face_3, Colors.green),
                _avatarOption(Icons.face_6, Colors.orange),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _avatarOption(IconData icon, Color color) {
    return InkWell(
      onTap: () => Navigator.pop(context), // Logic to save icon/color would go here
      child: CircleAvatar(
        radius: 30,
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 30),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Avatar Edit Section
            GestureDetector(
              onTap: _pickAvatar,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFFEAE2FF),
                    child: Icon(Icons.person, size: 50, color: richPurple),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: richPurple, shape: BoxShape.circle),
                    child: const Icon(Icons.edit, color: Colors.white, size: 16),
                  )
                ],
              ),
            ),
            const SizedBox(height: 30),

            // INPUT FIELDS
            _buildEditField("Full Name", _nameController, Icons.person_outline),
            const SizedBox(height: 16),
            _buildEditField("Gmail Address", _gmailController, Icons.mail_outline),
            const SizedBox(height: 16),
            _buildEditField("Grade Level", _gradeController, Icons.school_outlined),
            const SizedBox(height: 16),
            _buildEditField("Age", _ageController, Icons.cake_outlined),
            const SizedBox(height: 16),
            _buildEditField("School", _schoolController, Icons.location_on_outlined),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: richPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _saveProfile,
                child: const Text("Save Changes", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF35155D)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF35155D), width: 2),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Wait 3 seconds then go to Login
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (context) => const LoginPage())
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF35155D), // Your richPurple
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          // Inside your SplashScreen build method, change the Column children to this:
          children: [
            // --- UPDATED LOGO CONTAINER ---
            Container(
              width: 180, // Increased from 120 to 180
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white, // White background makes the logo visible
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20), // Space between logo and white edge
              child: Image.asset(
                'assets/Omnipar.png',
                fit: BoxFit.contain, // Ensures the logo isn't cropped
                errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.rocket_launch, size: 80, color: Color(0xFF35155D)),
              ),
            ),
            
            const SizedBox(height: 32), // More space after the bigger logo
            
            // --- APP NAME ---
            const Text(
              "OMNIPAR",
              style: TextStyle(
                color: Colors.white,
                fontSize: 36, // Slightly larger to match the new logo size
                fontWeight: FontWeight.bold,
                letterSpacing: 4.0,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "All-in-One Learning",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _gmailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController(); // Added Username
  bool _isPasswordVisible = false; // To toggle the eye icon

  void _login() {
  String gmail = _gmailController.text.trim();
  String username = _usernameController.text.trim();

  // CHECK: Must not be empty and MUST end with @gmail.com
  if (gmail.endsWith('@gmail.com') && username.isNotEmpty && _passwordController.text.length >= 6) {
    AppData.userGmail.value = gmail;
    AppData.userName.value = username;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainMenuPage()),
    );
  } else {
    // Show a specific error message
    String error = "Please enter a valid @gmail.com address";
    if (username.isEmpty) error = "Username cannot be empty";
    if (_passwordController.text.length < 6) error = "Password must be at least 6 characters";

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
    );
  }
}

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    const Text("Login", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
    const SizedBox(height: 40),

    // 1. USERNAME FIELD
    TextField(
      controller: _usernameController,
      decoration: const InputDecoration(
        labelText: "Username",
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person_outline),
      ),
    ),
    const SizedBox(height: 20),

    // 2. GMAIL FIELD (with Gmail validation hint)
    TextField(
      controller: _gmailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: "Gmail Address",
        hintText: "example@gmail.com",
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.mail_outline),
      ),
    ),
    const SizedBox(height: 20),

    // 3. PASSWORD FIELD (Secure)
    TextField(
      controller: _passwordController,
      obscureText: !_isPasswordVisible, // Hides characters
      decoration: InputDecoration(
        labelText: "Password",
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
      ),
    ),

    const SizedBox(height: 30),

    // ENTER APP BUTTON
    SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF35155D)),
        onPressed: _login,
        child: const Text("Enter App", style: TextStyle(color: Colors.white)),
      ),
    ),
    
    // ... your Sign Up Row goes here ...
  ],
),

          // ---> PASTE THE SIGN UP ROW HERE <---
          const SizedBox(height: 20), // Add some space
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don't have an account?"),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => const SignUpPage())
                  );
                },
                child: const Text(
                  "Sign Up", 
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF35155D))
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _gmailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _createAccount() {
    if (_nameController.text.isNotEmpty && _gmailController.text.contains('@')) {
      // 1. Save info to AppData
      AppData.userName.value = _nameController.text.trim();
      AppData.userGmail.value = _gmailController.text.trim();

      // 2. Go to Main Menu
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainMenuPage()),
        (route) => false, // Clears the navigation history
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color richPurple = Color(0xFF35155D);

    return Scaffold(
      appBar: AppBar(elevation: 0, backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: richPurple)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            const Text("Create Account 🚀", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: richPurple)),
            const SizedBox(height: 40),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            TextField(controller: _gmailController, decoration: const InputDecoration(labelText: "Gmail", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder())),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, 
              height: 50, 
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: richPurple),
                onPressed: _createAccount,
                child: const Text("Join the Community", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}