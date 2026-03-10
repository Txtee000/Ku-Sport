import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/sport_category.dart';
import 'package:ku_sport/screens/admin/admin_info_sport_page.dart';
import 'package:ku_sport/screens/admin/qr_code_scanner/qr_code_scanner.dart';
import 'package:ku_sport/screens/welcome_page.dart';
import '../../data/sport_category_data.dart';
import '../../providers/sport_category_provider.dart';

class AdminHomePageNavBar extends StatefulWidget {
  const AdminHomePageNavBar({super.key});

  @override
  State<AdminHomePageNavBar> createState() => _AdminHomePageNavBarState();
}

class _AdminHomePageNavBarState extends State<AdminHomePageNavBar> {
  int indexBottomNav = 0;

  List pages = const [AdminHomePage(), Text('Camera'), Text('logout')];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: pages[indexBottomNav]),
      bottomNavigationBar: NavigationBar(
        // height: 60,
        selectedIndex: indexBottomNav,
        onDestinationSelected: (int index) async {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return QrCodeScanner();
                },
              ),
            );
          } else if (index == 2) {
            await FirebaseAuth.instance.signOut();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const WelcomePage()),
              (route) => false,
            );
          } else {
            setState(() {
              indexBottomNav = index;
            });
          }
        },
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 32),
            selectedIcon: Icon(Icons.home, size: 32),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_camera_outlined, size: 32),
            selectedIcon: Icon(Icons.photo_camera, size: 32),
            label: 'Camera',
          ),
          NavigationDestination(
            icon: Icon(Icons.exit_to_app_outlined, size: 32),
            selectedIcon: Icon(Icons.exit_to_app, size: 32),
            label: 'Logout',
          ),
        ],
      ),
    );
  }
}

class AdminHomePage extends ConsumerStatefulWidget {
  const AdminHomePage({super.key});

  @override
  ConsumerState<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends ConsumerState<AdminHomePage> {
  String _search = '';

  Widget _buildProfileAvatar() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return ClipOval(
        child: Image.asset(
          'assets/images/profilePlaceholder.png',
          height: 42,
          width: 42,
          fit: BoxFit.cover,
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('account')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final imageUrl = (data?['imageUrl'] ?? '').toString().trim();
        final hasImage = imageUrl.isNotEmpty;

        return ClipOval(
          child: hasImage
              ? Image.network(
                  imageUrl,
                  height: 42,
                  width: 42,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.asset(
                    'assets/images/profilePlaceholder.png',
                    height: 42,
                    width: 42,
                    fit: BoxFit.cover,
                  ),
                )
              : Image.asset(
                  'assets/images/profilePlaceholder.png',
                  height: 42,
                  width: 42,
                  fit: BoxFit.cover,
                ),
        );
      },
    );
  }

  Widget _categoryCard(SportCategory category) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return AdminInfoSportPage(sportCategory: category);
            },
          ),
        );
      },
      child: Card(
        color: const Color.fromRGBO(217, 217, 217, 1),
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(6),
          height: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.categoryName.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              ShaderMask(
                shaderCallback: (rect) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                    stops: [0.0, 0.3],
                  ).createShader(rect);
                },
                blendMode: BlendMode.dstIn,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 60,
                    width: double.infinity,
                    child: category.image.isEmpty
                        ? Image.asset(
                            'assets/images/categoryPlaceholder.png',
                            fit: BoxFit.cover,
                          )
                        : Image.network(category.image, fit: BoxFit.cover),
                  ),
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
    final asyncCategories = ref.watch(sportCategoryNotifier);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: const Color.fromRGBO(232, 232, 232, 1),
        toolbarHeight: 60,
        title: Image.asset(
          'assets/images/logoBar.png',
          height: 32,
          fit: BoxFit.contain,
        ),
        actionsPadding: const EdgeInsets.only(right: 12),
        actions: [
          // profile picture part
          _buildProfileAvatar(),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
        child: Column(
          spacing: 15,
          children: [
            SearchBar(
              elevation: const WidgetStatePropertyAll(0),
              constraints: const BoxConstraints(minHeight: 48),
              hintText: 'Search...',
              side: WidgetStateProperty.all(
                const BorderSide(
                  color: Color.fromRGBO(0, 105, 102, 1),
                  width: 2.0,
                ),
              ),
              onChanged: (value) {
                // 5. Use standard setState to update the local search variable
                setState(() {
                  _search = value;
                });
              },
            ),
            Expanded(
              child: asyncCategories.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) =>
                    Center(child: Text('An error occurred: $error')),
                data: (categories) {
                  final filteredCategory = _search.isEmpty
                      ? categories
                      : categories
                            .where(
                              (item) => item.categoryName
                                  .toLowerCase()
                                  .contains(_search.toLowerCase()),
                            )
                            .toList();

                  if (filteredCategory.isEmpty) {
                    return const Center(child: Text('No categories found.'));
                  }

                  return CustomScrollView(
                    slivers: [
                      SliverList.builder(
                        itemCount: filteredCategory.length,
                        itemBuilder: (context, index) {
                          return _categoryCard(filteredCategory[index]);
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
