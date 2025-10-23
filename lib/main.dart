import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/profile_provider.dart';
import 'providers/food_provider.dart';
import 'page/auth/signin_page.dart';
import 'page/auth/signup_page.dart';
import 'page/homepage.dart';
import 'page/profilepage.dart';
import 'page/foodpage.dart';
import 'page/historypage.dart';
import 'page/calculatorpage.dart';

void main() {
  runApp(const CalorieTracker());
}

class CalorieTracker extends StatelessWidget {
  const CalorieTracker({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => FoodProvider()),
      ],
      child: MaterialApp(
        title: 'Calorie Tracker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,

        routes: {
          '/signin': (context) => const SignInPage(),
          '/signup': (context) => const SignUpPage(),
          '/main': (context) => const MainScreen(),
          '/profile': (context) => const Profilepage(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final isLoggedIn = await authService.checkAuthStatus();
    
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isLoggedIn) {
          final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
          final foodProvider = Provider.of<FoodProvider>(context, listen: false);
          
          if (authService.userId != null) {
            profileProvider.setCurrentUser(authService.userId!);
            foodProvider.setCurrentUser(authService.userId!);
          }
          
          return const MainScreen();
        } else {
          return const SignInPage();
        }
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const Homepage(),
    const Foodpage(),
    const Historypage(),
    const Profilepage(),
    const Calculatorpage(),
  ];

  final List<String> _appBarTitles = [
    'Dashboard',
    'Kelola Makanan',
    'Riwayat',
    'Profil',
    'Kalkulator'
  ];

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  void _initializeUserData() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);

    if (authService.userId != null) {
      profileProvider.setCurrentUser(authService.userId!);
      foodProvider.setCurrentUser(authService.userId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitles[_currentIndex]),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'Makanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'Kalkulator',
          ),
        ],
      ),
    );
  }
}