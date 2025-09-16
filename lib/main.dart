import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const JobPortalApp());
}

class JobPortalApp extends StatelessWidget {
  const JobPortalApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400, width: 1.5),
          ),
        ),
      ),
      home: const SplashPage(),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      final savedType = prefs.getString('userType');
      if (isLoggedIn && savedType != null) {
        final userType = _stringToUserType(savedType);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomePage(userType: userType)),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    }
  }

  UserType _stringToUserType(String type) {
    switch (type) {
      case 'employer':
        return UserType.employer;
      case 'admin':
        return UserType.admin;
      default:
        return UserType.jobSeeker;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work, size: 50, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 20),
              const Text(
                'Job Portal',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  UserType userType = UserType.jobSeeker;
  final LoginBloc bloc = LoginBloc();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              const SizedBox(height: 40),
              const Text('Login', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 30),
              RoleSelector(selected: userType, onChanged: (val) => setState(() => userType = val)),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  bloc.login(emailController.text, passwordController.text, userType, context);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: Colors.blue,
                ),
                child: const Text('Login', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterPage()));
                },
                child: const Text('Don\'t have an account? Register', style: TextStyle(color: Colors.blue)),
              ),
              StreamBuilder<LoginState>(
                stream: bloc.stateStream,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.message.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(snapshot.data!.message, style: const TextStyle(color: Colors.red)),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  UserType userType = UserType.jobSeeker;
  final LoginBloc bloc = LoginBloc();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              const SizedBox(height: 40),
              const Text('Register', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 30),
              RoleSelector(selected: userType, onChanged: (val) => setState(() => userType = val)),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  bloc.register(emailController.text, passwordController.text, userType, context);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: Colors.blue,
                ),
                child: const Text('Register', style: TextStyle(color: Colors.white)),
              ),
              StreamBuilder<LoginState>(
                stream: bloc.stateStream,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.message.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(snapshot.data!.message, style: const TextStyle(color: Colors.red)),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum UserType { jobSeeker, employer, admin }

class RoleSelector extends StatelessWidget {
  final UserType selected;
  final ValueChanged<UserType> onChanged;

  const RoleSelector({required this.selected, required this.onChanged, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: UserType.values.map((role) {
        final isSelected = role == selected;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: ChoiceChip(
            label: Text(role.name.capitalize()),
            selected: isSelected,
            onSelected: (_) => onChanged(role),
            backgroundColor: Colors.grey.shade100,
            selectedColor: Theme.of(context).colorScheme.primary,
            labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
          ),
        );
      }).toList(),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}

class LoginState {
  final bool loading;
  final String message;
  LoginState({this.loading = false, this.message = ''});
}

class LoginBloc {
  final _controller = StreamController<LoginState>.broadcast();
  Stream<LoginState> get stateStream => _controller.stream;

  Future<void> login(String email, String password, UserType type, BuildContext context) async {
    _controller.add(LoginState(loading: true));
    final res = await ApiService.login(email, password, type);
    if (res.success) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userType', type.name);
      _controller.add(LoginState(message: 'Login successful!'));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomePage(userType: type)),
      );
    } else {
      _controller.add(LoginState(message: 'Login failed: ${res.error}'));
    }
  }

  Future<void> register(String email, String password, UserType type, BuildContext context) async {
    _controller.add(LoginState(loading: true));
    final res = await ApiService.register(email, password, type);
    if (res.success) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userType', type.name);
      _controller.add(LoginState(message: 'Registration successful!'));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomePage(userType: type)),
      );
    } else {
      _controller.add(LoginState(message: 'Registration failed: ${res.error}'));
    }
  }

  void dispose() {
    _controller.close();
  }
}

class ApiService {
  static Future<ApiResponse> login(String email, String password, UserType type) async {
    if (email == 'demo@user.com' && password == 'password') {
      return ApiResponse(success: true);
    }
    return ApiResponse(success: false, error: 'Invalid credentials');
  }

  static Future<ApiResponse> register(String email, String password, UserType type) async {
    return ApiResponse(success: true);
  }
}

class ApiResponse {
  final bool success;
  final String error;
  ApiResponse({required this.success, this.error = ''});
}

class HomePage extends StatefulWidget {
  final UserType userType;

  const HomePage({required this.userType, Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late List<Widget> _pages;
  int notificationCount = 3; // Mock notification count

  @override
  void initState() {
    super.initState();
    _pages = _getPagesForUserType(widget.userType);
  }

  List<Widget> _getPagesForUserType(UserType userType) {
    switch (userType) {
      case UserType.jobSeeker:
        return [const JobSeekerDashboard(), const SearchPage(), const AppliedJobsPage(), const ProfilePage(), const NotificationsPage(), const SettingsPage()];
      case UserType.employer:
        return [const EmployerDashboard(), const PostJobPage(), const ManageApplicationsPage(), const EmployerProfilePage(), const NotificationsPage(), const SettingsPage()];
      case UserType.admin:
        return [const AdminDashboard(), const UserManagementPage(), const ContentModerationPage(), const AdminProfilePage(), const NotificationsPage(), const SettingsPage()];
      default:
        return [const JobSeekerDashboard()];
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }


  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('userType');
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  void _showNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsPage()),
    );
  }

  void _showSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.userType.name.capitalize()),
        actions: [
          if (widget.userType == UserType.jobSeeker)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterDialog(context),
            ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: _showNotifications,
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$notificationCount',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'settings') {
                _showSettings();
              } else if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                '${widget.userType.name.capitalize()} Menu',
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ..._getDrawerItems(widget.userType).map((item) => ListTile(
              leading: Icon(item['icon']),
              title: Text(item['title']),
              onTap: () {
                _onItemTapped(item['index']);
                Navigator.pop(context);
              },
            )),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: _getBottomNavItems(widget.userType),
      ),
    );
  }

  List<Map<String, dynamic>> _getDrawerItems(UserType userType) {
    switch (userType) {
      case UserType.jobSeeker:
        return [
          {'icon': Icons.home, 'title': 'Dashboard', 'index': 0},
          {'icon': Icons.search, 'title': 'Search', 'index': 1},
          {'icon': Icons.assignment_turned_in, 'title': 'Applied Jobs', 'index': 2},
          {'icon': Icons.person, 'title': 'Profile', 'index': 3},
          // {'icon': Icons.notifications, 'title': 'Notifications', 'index': 4},
          // {'icon': Icons.settings, 'title': 'Settings', 'index': 5},
        ];
      case UserType.employer:
        return [
          {'icon': Icons.home, 'title': 'Dashboard', 'index': 0},
          {'icon': Icons.add, 'title': 'Post Job', 'index': 1},
          {'icon': Icons.manage_accounts, 'title': 'Manage Applications', 'index': 2},
          {'icon': Icons.person, 'title': 'Profile', 'index': 3},
          // {'icon': Icons.notifications, 'title': 'Notifications', 'index': 4},
          // {'icon': Icons.settings, 'title': 'Settings', 'index': 5},
        ];
      case UserType.admin:
        return [
          {'icon': Icons.home, 'title': 'Dashboard', 'index': 0},
          {'icon': Icons.people, 'title': 'User Management', 'index': 1},
          {'icon': Icons.flag, 'title': 'Content Moderation', 'index': 2},
          {'icon': Icons.person, 'title': 'Profile', 'index': 3},
          // {'icon': Icons.notifications, 'title': 'Notifications', 'index': 4},
          // {'icon': Icons.settings, 'title': 'Settings', 'index': 5},
        ];
      default:
        return [];
    }
  }

  List<BottomNavigationBarItem> _getBottomNavItems(UserType userType) {
    switch (userType) {
      case UserType.jobSeeker:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_turned_in), label: 'Applied'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          // BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
          // BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ];
      case UserType.employer:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Post Job'),
          BottomNavigationBarItem(icon: Icon(Icons.manage_accounts), label: 'Applications'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          // BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
          // BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ];
      case UserType.admin:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: 'Moderation'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          // BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
          // BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ];
      default:
        return [];
    }
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Jobs'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Sort By'),
              items: ['Salary (High to Low)', 'Salary (Low to High)', 'Date Posted'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(labelText: 'Location Filter'),
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}

class JobSeekerDashboard extends StatelessWidget {
  const JobSeekerDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Welcome, John Doe!',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue[900]),
          ),
          const SizedBox(height: 20),
          Text(
            'Explore top job opportunities tailored for you.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 30),
          Text(
            'Recommended Jobs',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue[900]),
          ),
          const SizedBox(height: 15),
          _buildJobCard(
            title: 'Senior Software Engineer',
            company: 'Tech Innovations',
            location: 'Remote',
            salary: '₹1,20,000 - ₹1,50,000/month',
            posted: 'Posted 2 days ago',
            onApply: () {},
          ),
          const SizedBox(height: 15),
          _buildJobCard(
            title: 'UI/UX Designer',
            company: 'Creative Solutions',
            location: 'Bangalore, India',
            salary: '₹70,000 - ₹90,000/month',
            posted: 'Posted 1 day ago',
            onApply: () {},
          ),
          const SizedBox(height: 30),
          Text(
            'Featured Opportunity',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue[900]),
          ),
          const SizedBox(height: 15),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange[100]!, Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Product Manager',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Amazon - Hyderabad | ₹1,80,000/month | Apply by Sep 25, 2025',
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: null,
                    child: Text('Apply Now'),
                    style: ButtonStyle(
                      backgroundColor: MaterialStatePropertyAll(Colors.orange),
                      foregroundColor: MaterialStatePropertyAll(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Job Alerts',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue[900]),
          ),
          const SizedBox(height: 15),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.notifications, color: Colors.blue),
              title: const Text('New Jobs Matching Your Profile'),
              subtitle: const Text('Check 5 new postings in Software Development'),
              trailing: TextButton(
                onPressed: () {},
                child: const Text('View All', style: TextStyle(color: Colors.blue)),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.email, color: Colors.green),
              title: const Text('Application Update'),
              subtitle: const Text('Your application for UI Designer at Google is under review'),
              trailing: const Text('Sep 16, 2025', style: TextStyle(color: Colors.grey)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard({
    required String title,
    required String company,
    required String location,
    required String salary,
    required String posted,
    required VoidCallback onApply,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Text(
              company,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(location, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                const Spacer(),
                Text(salary, style: const TextStyle(fontSize: 14, color: Colors.green)),
              ],
            ),
            const SizedBox(height: 8),
            Text(posted, style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: onApply,
                child: const Text('Apply Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> jobs = List.generate(
    5,
        (i) => {'title': 'Job #${i + 1}', 'details': 'Company Name - Location'},
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by job title, skills, company',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  // Implement search logic here
                });
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: jobs.length,
                itemBuilder: (_, i) => Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: const Icon(Icons.work, color: Colors.blue),
                    ),
                    title: Text(jobs[i]['title']!),
                    subtitle: Text(jobs[i]['details']!),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // Navigate to job details
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppliedJobsPage extends StatelessWidget {
  const AppliedJobsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Applied Jobs', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.assignment_turned_in, color: Colors.orange),
              title: const Text('UI Designer'),
              subtitle: const Text('Google - Bangalore'),
              trailing: const Text('Status: Pending', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isEditing = false;
  final TextEditingController _nameController = TextEditingController(text: 'John Doe');
  final TextEditingController _headlineController = TextEditingController(text: 'Senior Software Engineer | Full Stack Developer');
  final TextEditingController _summaryController = TextEditingController(text: 'Results-driven software engineer with 5+ years of experience in full-stack development. Skilled in Flutter, React, and Node.js. Passionate about building scalable applications and mentoring teams.');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: _toggleEdit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.blue[100],
                    child: const Icon(Icons.person, size: 80, color: Colors.blue),
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.blue,
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Photo upload functionality')),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  _buildEditableTextField(
                    controller: _nameController,
                    label: 'Name',
                    isEnabled: _isEditing,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  _buildEditableTextField(
                    controller: _headlineController,
                    label: 'Headline',
                    isEnabled: _isEditing,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900]),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildEditableTextField(
                  controller: _summaryController,
                  label: 'Professional Summary',
                  isEnabled: _isEditing,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Skills',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900]),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    _buildSkillChip('Flutter'),
                    _buildSkillChip('Dart'),
                    _buildSkillChip('React'),
                    _buildSkillChip('Node.js'),
                    _buildSkillChip('SQL'),
                    _buildSkillChip('Git'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Experience',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900]),
            ),
            const SizedBox(height: 10),
            _buildExperienceCard(
              title: 'Senior Software Engineer',
              company: 'Tech Innovations',
              duration: '2022 - Present',
              description: 'Led development of mobile apps using Flutter, resulting in 30% faster deployment.',
            ),
            _buildExperienceCard(
              title: 'Software Developer',
              company: 'Creative Solutions',
              duration: '2020 - 2022',
              description: 'Developed web applications with React and Node.js, handling full-stack responsibilities.',
            ),
            const SizedBox(height: 20),
            Text(
              'Education',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900]),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: ListTile(
                leading: const Icon(Icons.school, color: Colors.blue),
                title: const Text('B.Tech in Computer Science'),
                subtitle: const Text('University of Technology, 2016 - 2020'),
                trailing: _isEditing
                    ? IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Edit education functionality')),
                    );
                  },
                )
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatColumn('Applied', '12', Icons.assignment_turned_in),
                    _buildStatColumn('Saved', '5', Icons.bookmark),
                    _buildStatColumn('Views', '150', Icons.visibility),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_isEditing)
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Privacy Settings',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SwitchListTile(
                        title: const Text('Employers can find me'),
                        value: true,
                        onChanged: (value) {},
                      ),
                      SwitchListTile(
                        title: const Text('Share profile with employers'),
                        value: false,
                        onChanged: (value) {},
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isEditing ? _saveProfile : _toggleEdit,
                child: Text(_isEditing ? 'Save Profile' : 'Edit Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableTextField({
    required TextEditingController controller,
    required String label,
    required bool isEnabled,
    int maxLines = 1,
    TextStyle? style,
  }) {
    return TextField(
      controller: controller,
      enabled: isEnabled,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      style: style,
    );
  }

  Widget _buildSkillChip(String skill) {
    return Chip(
      label: Text(skill),
      backgroundColor: Colors.blue[100],
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: () {},
    );
  }

  Widget _buildExperienceCard({
    required String title,
    required String company,
    required String duration,
    required String description,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('$company | $duration', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text(description, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully!')),
    );
    setState(() {
      _isEditing = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _headlineController.dispose();
    _summaryController.dispose();
    super.dispose();
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            ListTile(
              leading: Icon(Icons.notification_important, color: Colors.blue),
              title: Text('New Job Alert'),
              subtitle: Text('New Software Engineer position at Tech Innovations'),
              trailing: Text('Sep 16, 2025'),
            ),
            ListTile(
              leading: Icon(Icons.email, color: Colors.green),
              title: Text('Application Update'),
              subtitle: Text('Your application for UI Designer is under review'),
              trailing: Text('Sep 15, 2025'),
            ),
            ListTile(
              leading: Icon(Icons.info, color: Colors.orange),
              title: Text('System Notification'),
              subtitle: Text('Platform maintenance scheduled for Sep 20, 2025'),
              trailing: Text('Sep 14, 2025'),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkTheme = false;
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // SwitchListTile(
            //   title: const Text('Dark Theme'),
            //   value: _darkTheme,
            //   onChanged: (value) {
            //     setState(() {
            //       _darkTheme = value;
            //       // Implement theme change logic
            //     });
            //   },
            // ),
            ListTile(
              title: const Text('Account Settings'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account settings tapped')),
                );
              },
            ),
            ListTile(
              title: const Text('Change Password'),
              onTap: () {
                _showChangePasswordDialog();
              },
            ),
            // const SizedBox(height: 20),
            // ElevatedButton(
            //   onPressed: () {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       const SnackBar(content: Text('Settings saved!')),
            //     );
            //   },
            //   child: const Text('Save Settings'),
            //   style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            // ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final TextEditingController _currentPassword = TextEditingController();
    final TextEditingController _newPassword = TextEditingController();
    final TextEditingController _confirmPassword = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPassword,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: 'Current Password',
                suffixIcon: IconButton(
                  icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _showPassword = !_showPassword;
                    });
                  },
                ),
              ),
            ),
            TextField(
              controller: _newPassword,
              obscureText: !_showPassword,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
            TextField(
              controller: _confirmPassword,
              obscureText: !_showPassword,
              decoration: const InputDecoration(labelText: 'Confirm Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_newPassword.text == _confirmPassword.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password changed successfully!')),
                );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match!')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class EmployerDashboard extends StatelessWidget {
  const EmployerDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Employer Dashboard',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue[900]),
          ),
          const SizedBox(height: 20),
          Text(
            'Manage your job postings and applications.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 30),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.work, color: Colors.green),
              title: const Text('Active Job Postings'),
              subtitle: const Text('3 active jobs'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('View'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.person, color: Colors.orange),
              title: const Text('Pending Applications'),
              subtitle: const Text('15 applications'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('Review'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PostJobPage extends StatefulWidget {
  const PostJobPage({Key? key}) : super(key: key);

  @override
  _PostJobPageState createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('Post a Job', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Job Title'),
                validator: (value) => value!.isEmpty ? 'Enter job title' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 4,
                validator: (value) => value!.isEmpty ? 'Enter description' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
                validator: (value) => value!.isEmpty ? 'Enter location' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _salaryController,
                decoration: const InputDecoration(labelText: 'Salary Range'),
                validator: (value) => value!.isEmpty ? 'Enter salary' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Job posted successfully!')),
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text('Post Job'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    super.dispose();
  }
}

class ManageApplicationsPage extends StatelessWidget {
  const ManageApplicationsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Manage Applications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.person, color: Colors.orange),
              title: const Text('John Doe - UI Designer'),
              subtitle: const Text('Applied: Sep 15, 2025'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.check), onPressed: () {}, color: Colors.green),
                  IconButton(icon: const Icon(Icons.close), onPressed: () {}, color: Colors.red),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmployerProfilePage extends StatelessWidget {
  const EmployerProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('Company Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
            ),
            const SizedBox(height: 20),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: ListTile(
                leading: const Icon(Icons.business, color: Colors.blue),
                title: const Text('Tech Innovations'),
                subtitle: const Text('Industry: Technology | Location: Remote'),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Edit Profile'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
           Text(
            'Admin Dashboard',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue[900]),
          ),
          const SizedBox(height: 20),
           Text(
            'Manage platform and users.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 30),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.people, color: Colors.green),
              title: const Text('Total Users'),
              subtitle: const Text('500 active users'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('View'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.flag, color: Colors.orange),
              title: const Text('Pending Reports'),
              subtitle: const Text('10 reports'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('Review'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('User Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.person, color: Colors.orange),
              title: const Text('John Doe'),
              subtitle: const Text('Job Seeker'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.check), onPressed: () {}, color: Colors.green),
                  IconButton(icon: const Icon(Icons.delete), onPressed: () {}, color: Colors.red),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContentModerationPage extends StatelessWidget {
  const ContentModerationPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Content Moderation', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.flag, color: Colors.red),
              title: const Text('Reported Job Post'),
              subtitle: const Text('Reason: Inappropriate content'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.check), onPressed: () {}, color: Colors.green),
                  IconButton(icon: const Icon(Icons.delete), onPressed: () {}, color: Colors.red),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('Admin Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
            ),
            const SizedBox(height: 20),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Colors.blue),
                title: const Text('Admin User'),
                subtitle: const Text('Role: Platform Administrator'),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Edit Profile'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}