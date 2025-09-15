// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => AuthBloc()),
        BlocProvider<JobBloc>(create: (_) => JobBloc()),
        BlocProvider<ProfileBloc>(create: (_) => ProfileBloc()),
        BlocProvider<SkillBloc>(create: (_) => SkillBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            primary: Colors.indigo,
            secondary: Colors.blueAccent,
            surface: Colors.grey[50],
          ),
          scaffoldBackgroundColor: Colors.grey[50],
          appBarTheme: AppBarTheme(
            elevation: 0,
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            labelStyle: TextStyle(color: Colors.grey[600]),
            floatingLabelStyle: TextStyle(color: Colors.indigo),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(vertical: 14),
              textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          // cardTheme: CardTheme(
          //   elevation: 3,
          //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          //   margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          // ),
          chipTheme: ChipThemeData(
            backgroundColor: Colors.indigo[50],
            selectedColor: Colors.indigo[100],
            secondaryLabelStyle: TextStyle(color: Colors.indigo),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            selectedItemColor: Colors.indigo,
            unselectedItemColor: Colors.grey[600],
            showUnselectedLabels: true,
          ),
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (_) => SplashScreen(),
          '/login': (_) => LoginPage(),
          '/home': (_) => HomePage(),
          '/profile': (_) => ProfilePage(),
          '/apply': (_) => ApplyPage(),
          '/skill': (_) => SkillAssessmentPage(),
        },
      ),
    ),
  );
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  void _checkPermissions() async {
    await Permission.notification.request();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work, size: 80, color: Colors.white),
              SizedBox(height: 16),
              Text(
                'Job Search App',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}



// blocs/auth_bloc.dart

// Events
abstract class AuthEvent {}
class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}

// States
abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class Authenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        // simulate API call or Firebase sign in
        await Future.delayed(Duration(seconds: 2));
        if (event.email == 'student@demo.com' && event.password == 'demo123') {
          emit(Authenticated());
        } else {
          emit(AuthError('Invalid email or password'));
        }
      } catch (e) {
        emit(AuthError('Login failed: $e'));
      }
    });
  }
}




// pages/login_page.dart

class LoginPage extends StatelessWidget {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) Navigator.pushReplacementNamed(context, '/home');
            if (state is AuthError) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          },
          builder: (context, state) {
            return Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Login", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 28),
                  _decoratedField(emailController, "Email"),
                  SizedBox(height: 14),
                  _decoratedField(passwordController, "Password", obscure: true),
                  SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(child: Text("Register"), onPressed: (){}),
                      TextButton(child: Text("Forgot Password?"), onPressed: (){}),
                    ],
                  ),
                  SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () => context.read<AuthBloc>().add(LoginRequested(emailController.text, passwordController.text)),
                    child: state is AuthLoading ? CircularProgressIndicator() : Text("Login"),
                    style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 40)),
                  ),
                  SizedBox(height: 28),
                  Text("Verify Phone to Proceed", style: TextStyle(color: Colors.indigo))
                ],
              ),
            );
          }
      ),
    );
  }
  Widget _decoratedField(TextEditingController ctrl, String label, {bool obscure = false}) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.indigo),
      color: Colors.grey.shade50,
    ),
    child: TextField(
      controller: ctrl,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        border: InputBorder.none,
        contentPadding: EdgeInsets.all(16),
      ),
    ),
  );
}



// pages/home_page.dart

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Jobs"),
        actions: [IconButton(icon: Icon(Icons.notifications), onPressed: (){})],
      ),
      drawer: CustomDrawer(),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _searchBarWithFilter(),
          SizedBox(height: 18),
          _sectionTitle("Recommended Jobs"),
          _horizontalCards(),
          _sectionTitle("Jobs Based On Profile"),
          _horizontalCards(),
          _sectionTitle("Jobs You Might Like"),
          _horizontalCards(),
        ],
      ),
      bottomNavigationBar: _bottomNavBar(context, 0),
    );
  }
  Widget _horizontalCards() => SizedBox(
    height: 170,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: 4,
      itemBuilder: (_, idx) => _jobCard(),
      separatorBuilder: (_, __) => SizedBox(width: 14),
    ),
  );
  Widget _jobCard() => Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Container(
      width: 210,
      padding: EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Software Intern", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("ABC Corp"),
          Text("Bangalore"),
          Row(children: [Chip(label: Text("Internship")),
            SizedBox(width: 5,),
            Chip(label: Text("Paid"))]),
          Spacer(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: Size(80, 32)),
            child: Text("Apply"),
            onPressed: () {},
          )
        ],
      ),
    ),
  );
  Widget _searchBarWithFilter() => Row(
    children: [
      Expanded(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey,
            border: Border.all(color: Colors.indigo),
          ),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search jobs...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ),
      SizedBox(width: 8),
      IconButton(icon: Icon(Icons.filter_list), onPressed: () {}),
    ],
  );
  Widget _sectionTitle(String title) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      TextButton(child: Text("View All"), onPressed: () {}),
    ],
  );
  Widget _bottomNavBar(BuildContext ctx, int idx) => BottomNavigationBar(
    currentIndex: idx,
    items: [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
      BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Apply"),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
    ],
    onTap: (i) {
      if (i == 1) Navigator.pushReplacementNamed(ctx, '/apply');
      if (i == 2) Navigator.pushReplacementNamed(ctx, '/profile');
    },
  );
}



// widgets/custom_drawer.dart

class CustomDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(padding: EdgeInsets.zero, children: [
        UserAccountsDrawerHeader(
          accountName: Text("Student Name"),
          accountEmail: Text("student@college.edu"),
          currentAccountPicture: CircleAvatar(
            backgroundImage: AssetImage('assets/profile.jpg'),
          ),
        ),
        ListTile(leading: Icon(Icons.work), title: Text("Recommended Jobs"), onTap: () {}),
        ListTile(leading: Icon(Icons.bookmark), title: Text("Saved Jobs"), onTap: () {}),
        ListTile(leading: Icon(Icons.settings), title: Text("Settings"), onTap: () {}),
        ListTile(leading: Icon(Icons.info), title: Text("About Us"), onTap: () {}),
      ]),
    );
  }
}



// pages/profile_page.dart

class ProfilePage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  bool editing = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CustomDrawer(),
      appBar: AppBar(title: Text("Profile")),
      bottomNavigationBar: _bottomNavBar(context, 2),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          Row(
            children: [
              CircleAvatar(radius: 40, backgroundImage: AssetImage('assets/profile.jpg')),
              SizedBox(width: 16),
              Text('Student Name', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 16),
          _boxedField("Designation", "Student", editing),
          _boxedField("About", "Write something...", editing),
          _boxedField("Skills", "Dart, Flutter", editing),
          ListTile(title: Text("Job Search Preference")),
          _jobPrefRadio(),
          ListTile(title: Text("College/Last Training Center")),
          _boxedField("College/Institute", "", editing),
          _boxedField("Course/Program", "", editing),
          _boxedField("Passed Out (MM/YY)", "", editing),
          _boxedField("Project Details", "", editing),
          ListTile(title: Text("Career Preferences")),
          _boxedField("Preferred Location", "", editing),
          _boxedField("Preferred Role", "", editing),
          _boxedField("Preferred Salary", "", editing),
          _boxedField("Preferred Shift", "", editing),
          SizedBox(height: 12),
          ElevatedButton(
            child: Text(editing ? "Save" : "Edit"),
            onPressed: () => setState(() => editing = !editing),
          ),
        ],
      ),
    );
  }
  Widget _boxedField(String label, String value, bool editing) => Container(
    margin: EdgeInsets.symmetric(vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: Colors.grey.shade50,
      border: Border.all(color: Colors.indigo),
    ),
    child: TextFormField(
      initialValue: value,
      enabled: editing,
      decoration: InputDecoration(labelText: label, border: InputBorder.none, contentPadding: EdgeInsets.all(14)),
    ),
  );
  Widget _jobPrefRadio() => Column(
    children: [
      RadioListTile(title: Text("Actively Looking"), value: 1, groupValue: 1, onChanged: (v) {}),
      RadioListTile(title: Text("Casually Exploring"), value: 2, groupValue: 1, onChanged: (v) {}),
      RadioListTile(title: Text("Not Looking"), value: 3, groupValue: 1, onChanged: (v) {}),
      RadioListTile(title: Text("Internship / Part Time"), value: 4, groupValue: 1, onChanged: (v) {}),
    ],
  );
  Widget _bottomNavBar(BuildContext ctx, int idx) => BottomNavigationBar(
    currentIndex: idx,
    items: [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
      BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Apply"),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
    ],
    onTap: (i) {
      if (i == 0) Navigator.pushReplacementNamed(ctx, '/home');
      if (i == 1) Navigator.pushReplacementNamed(ctx, '/apply');
    },
  );
}



// pages/apply_page.dart

class ApplyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CustomDrawer(),
      appBar: AppBar(title: Text("Applied Jobs")),
      bottomNavigationBar: _bottomNavBar(context, 1),
      body: ListView(
        padding: EdgeInsets.all(10),
        children: [
          _applicationCard("Software Intern", "Submitted to Placement Officer"),
          _applicationCard("Marketing Intern", "Approved by Placement Office"),
          _applicationCard("Web Designer", "Shortlisted"),
        ],
      ),
    );
  }
  Widget _applicationCard(String job, String status) => Card(
    child: ListTile(
      title: Text(job),
      subtitle: Text(status, style: TextStyle(color: Colors.blue)),
    ),
  );
  Widget _bottomNavBar(BuildContext ctx, int idx) => BottomNavigationBar(
    currentIndex: idx,
    items: [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
      BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Apply"),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
    ],
    onTap: (i) {
      if (i == 2) Navigator.pushReplacementNamed(ctx, '/profile');
      if (i == 0) Navigator.pushReplacementNamed(ctx, '/home');
    },
  );
}



// pages/skill_assessment_page.dart

class SkillAssessmentPage extends StatelessWidget {
  final List<String> skills = ["Flutter", "Dart", "UI Design", "Python"];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Skill Assessment')),
      body: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          children: [
            Text("Select Skills:", style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
                spacing: 8, children: skills.map((e) => ChoiceChip(label: Text(e), selected: false)).toList()
            ),
            SizedBox(height: 14),
            ElevatedButton(
              child: Text("Match with Job Roles"),
              onPressed: () {},
            ),
            SizedBox(height: 20),
            Card(
              color: Colors.green.shade100,
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text("80% match for 'Mobile Developer'. Essential: Flutter, Dart. Optional: Python.", style: TextStyle(fontSize: 15)),
              ),
            )
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Apply"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
        onTap: (i) {},
      ),
    );
  }
}

// models/job.dart
class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final bool isInternship;
  final bool isPaid;
  final String description;
  final DateTime postedDate;
  final bool isActive;
  final int durationMonths; // for internships (optional)

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.isInternship,
    required this.isPaid,
    required this.description,
    required this.postedDate,
    required this.isActive,
    this.durationMonths = 0,
  });

  // Example: fromJson for API integration
  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['id'] as String,
    title: json['title'] as String,
    company: json['company'] as String,
    location: json['location'] as String,
    isInternship: json['isInternship'] as bool,
    isPaid: json['isPaid'] as bool,
    description: json['description'] as String,
    postedDate: DateTime.parse(json['postedDate'] as String),
    isActive: json['isActive'] as bool,
    durationMonths: json['durationMonths'] ?? 0,
  );
}


// blocs/job_bloc.dart

abstract class JobEvent {}
class LoadJobs extends JobEvent {}
class SearchJobs extends JobEvent {
  final String query;
  SearchJobs(this.query);
}
class FilterJobs extends JobEvent {
  final Map<String, dynamic> filters;
  FilterJobs(this.filters);
}
class ApplyJob extends JobEvent {
  final Job job;
  ApplyJob(this.job);
}

abstract class JobState {}
class JobInitial extends JobState {}
class JobsLoading extends JobState {}
class JobsLoaded extends JobState {
  final List<Job> jobs;
  JobsLoaded(this.jobs);
}
class JobsError extends JobState {
  final String error;
  JobsError(this.error);
}
class JobApplied extends JobState {
  final Job job;
  JobApplied(this.job);
}

class JobBloc extends Bloc<JobEvent, JobState> {
  JobBloc() : super(JobInitial());
  List<Job> jobs = []; // Hold job list, connect to backend if needed

  @override
  Stream<JobState> mapEventToState(JobEvent event) async* {
    if (event is LoadJobs) {
      yield JobsLoading();
      // Fetch jobs here
      // jobs = ...;
      yield JobsLoaded(jobs);
    }
    if (event is SearchJobs) {
      yield JobsLoading();
      yield JobsLoaded(jobs.where((j) => j.title.contains(event.query)).toList());
    }
    if (event is FilterJobs) {
      yield JobsLoading();
      // Example filter
      final filtered = jobs.where((j) => event.filters["place"] == null || j.location == event.filters["place"]).toList();
      yield JobsLoaded(filtered);
    }
    if (event is ApplyJob) {
      // Here update application status (integration point)
      yield JobApplied(event.job);
    }
  }
}



// models/user.dart
class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final bool isPhoneValidated;
  final String designation;
  final String about;
  final List<String> skills;
  final String college;
  final String course;
  final String passedOut; // MM/YY
  final String resumeUrl;
  final String coverLetterUrl;
  final String profileSummary;
  final String preferredLocation;
  final String preferredRole;
  final String preferredSalary;
  final String preferredShift;
  final String jobType;
  final String employmentType;
  final String currentCity;
  final String gender;
  final String maritalStatus;
  final String dob;
  final String category;
  final String permanentAddress;
  final String homeTown;
  final String pinCode;
  final List<String> languages;
  final List<String> projectDetails;
  final String lastTrainingCenter;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.photoUrl,
    required this.isPhoneValidated,
    required this.designation,
    required this.about,
    required this.skills,
    required this.college,
    required this.course,
    required this.passedOut,
    required this.resumeUrl,
    required this.coverLetterUrl,
    required this.profileSummary,
    required this.preferredLocation,
    required this.preferredRole,
    required this.preferredSalary,
    required this.preferredShift,
    required this.jobType,
    required this.employmentType,
    required this.currentCity,
    required this.gender,
    required this.maritalStatus,
    required this.dob,
    required this.category,
    required this.permanentAddress,
    required this.homeTown,
    required this.pinCode,
    required this.languages,
    required this.projectDetails,
    required this.lastTrainingCenter,
  });

  // Example: fromJson for future backend integration
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    photoUrl: json['photoUrl'] as String? ?? '',
    isPhoneValidated: json['isPhoneValidated'] as bool? ?? false,
    designation: json['designation'] as String? ?? '',
    about: json['about'] as String? ?? '',
    skills: List<String>.from(json['skills'] ?? []),
    college: json['college'] as String? ?? '',
    course: json['course'] as String? ?? '',
    passedOut: json['passedOut'] as String? ?? '',
    resumeUrl: json['resumeUrl'] as String? ?? '',
    coverLetterUrl: json['coverLetterUrl'] as String? ?? '',
    profileSummary: json['profileSummary'] as String? ?? '',
    preferredLocation: json['preferredLocation'] as String? ?? '',
    preferredRole: json['preferredRole'] as String? ?? '',
    preferredSalary: json['preferredSalary'] as String? ?? '',
    preferredShift: json['preferredShift'] as String? ?? '',
    jobType: json['jobType'] as String? ?? '',
    employmentType: json['employmentType'] as String? ?? '',
    currentCity: json['currentCity'] as String? ?? '',
    gender: json['gender'] as String? ?? '',
    maritalStatus: json['maritalStatus'] as String? ?? '',
    dob: json['dob'] as String? ?? '',
    category: json['category'] as String? ?? '',
    permanentAddress: json['permanentAddress'] as String? ?? '',
    homeTown: json['homeTown'] as String? ?? '',
    pinCode: json['pinCode'] as String? ?? '',
    languages: List<String>.from(json['languages'] ?? []),
    projectDetails: List<String>.from(json['projectDetails'] ?? []),
    lastTrainingCenter: json['lastTrainingCenter'] as String? ?? '',
  );
}

// blocs/profile_bloc.dart


abstract class ProfileEvent {}
class LoadProfile extends ProfileEvent {}
class EditProfile extends ProfileEvent {
  final User user;
  EditProfile(this.user);
}
class SaveProfile extends ProfileEvent {
  final User user;
  SaveProfile(this.user);
}

abstract class ProfileState {}
class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileLoaded extends ProfileState {
  final User user;
  ProfileLoaded(this.user);
}
class ProfileEditing extends ProfileState {
  final User user;
  ProfileEditing(this.user);
}
class ProfileSaved extends ProfileState {
  final User user;
  ProfileSaved(this.user);
}
class ProfileError extends ProfileState {
  final String error;
  ProfileError(this.error);
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileInitial());
  User? user;

  @override
  Stream<ProfileState> mapEventToState(ProfileEvent event) async* {
    if (event is LoadProfile) {
      yield ProfileLoading();
      // Fetch user here
      // user = ...;
      yield ProfileLoaded(user!);
    }
    if (event is EditProfile) {
      user = event.user;
      yield ProfileEditing(user!);
    }
    if (event is SaveProfile) {
      user = event.user;
      // Save user logic here
      yield ProfileSaved(user!);
    }
  }
}


// blocs/skill_bloc.dart

abstract class SkillEvent {}
class LoadSkills extends SkillEvent {}
class SelectSkill extends SkillEvent {
  final String skill;
  SelectSkill(this.skill);
}
class DeselectSkill extends SkillEvent {
  final String skill;
  DeselectSkill(this.skill);
}
class AssessSkills extends SkillEvent {}

abstract class SkillState {}
class SkillInitial extends SkillState {}
class SkillsLoading extends SkillState {}
class SkillsLoaded extends SkillState {
  final List<String> skills;
  final List<String> selectedSkills;
  SkillsLoaded(this.skills, this.selectedSkills);
}
class SkillAssessed extends SkillState {
  final List<String> matchingJobs;
  SkillAssessed(this.matchingJobs);
}

class SkillBloc extends Bloc<SkillEvent, SkillState> {
  SkillBloc() : super(SkillInitial());
  List<String> skills = ['Flutter', 'Dart', 'UI Design', 'Python', 'Java'];
  List<String> selectedSkills = [];

  @override
  Stream<SkillState> mapEventToState(SkillEvent event) async* {
    if (event is LoadSkills) {
      yield SkillsLoading();
      yield SkillsLoaded(skills, selectedSkills);
    }
    if (event is SelectSkill) {
      if (!selectedSkills.contains(event.skill)) selectedSkills.add(event.skill);
      yield SkillsLoaded(skills, selectedSkills);
    }
    if (event is DeselectSkill) {
      selectedSkills.remove(event.skill);
      yield SkillsLoaded(skills, selectedSkills);
    }
    if (event is AssessSkills) {
      // Assess matching jobs, example static list
      final matchingJobs = ['Mobile Developer', 'UI Designer']; // Compute based on selectedSkills
      yield SkillAssessed(matchingJobs);
    }
  }
}







































// // lib/main.dart
// import 'package:equatable/equatable.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(
//     MultiBlocProvider(
//       providers: [
//         BlocProvider<AuthBloc>(create: (_) => AuthBloc()),
//         BlocProvider<ProfileBloc>(create: (_) => ProfileBloc()),
//         BlocProvider<JobBloc>(create: (_) => JobBloc()),
//       ],
//       child: const MyApp(),
//     ),
//   );
// }
//
// // lib/app.dart
//
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Job Search App',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         inputDecorationTheme: const InputDecorationTheme(
//           border: OutlineInputBorder(),
//           filled: true,
//           fillColor: Colors.white,
//         ),
//       ),
//       home: BlocBuilder<AuthBloc, AuthState>(
//         builder: (context, state) {
//           if (state is AuthInitial) {
//             return const SplashScreen();
//           } else if (state is AuthAuthenticated) {
//             return const HomeScreen();
//           } else if (state is AuthUnauthenticated) {
//             return const LoginScreen();
//           } else if (state is AuthPhoneVerificationRequired) {
//             return const PhoneVerificationScreen();
//           }
//           return const Scaffold(body: Center(child: CircularProgressIndicator()));
//         },
//       ),
//     );
//   }
// }
//
// // lib/blocs/auth_bloc.dart
//
//
// // States: Initial, Unauthenticated, Authenticated(user), PhoneVerificationRequired
// class AuthBloc extends Bloc<AuthEvent, AuthState> {
//   AuthBloc() : super(AuthInitial()) {
//     on<AppStarted>(_onAppStarted);
//     on<LoginRequested>(_onLoginRequested);
//     on<LogoutRequested>(_onLogoutRequested);
//     on<PhoneVerified>(_onPhoneVerified);
//   }
//
//   Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
//     // Check if user logged in & phone verified on device or backend
//     // Here assumed not logged in:
//     emit(AuthUnauthenticated());
//   }
//
//   Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
//     // Validate credentials (No backend: just simulate)
//     // If bulk uploaded user and phone not verified => Phone Verification required
//     bool phoneVerified = false; // Simulated logic
//     if (!phoneVerified) {
//       emit(AuthPhoneVerificationRequired());
//     } else {
//       emit(AuthAuthenticated(userId: 'user123'));
//     }
//   }
//
//   void _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) {
//     emit(AuthUnauthenticated());
//   }
//
//   void _onPhoneVerified(PhoneVerified event, Emitter<AuthState> emit) {
//     emit(AuthAuthenticated(userId: 'user123'));
//   }
// }
//
//
// // lib/blocs/auth_event.dart
//
//
// abstract class AuthEvent extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class AppStarted extends AuthEvent {}
//
// class LoginRequested extends AuthEvent {
//   final String email;
//   final String password;
//   LoginRequested(this.email, this.password);
//
//   @override
//   List<Object?> get props => [email, password];
// }
//
// class LogoutRequested extends AuthEvent {}
//
// class PhoneVerified extends AuthEvent {}
//
//
// // lib/blocs/auth_state.dart
//
//
// abstract class AuthState extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class AuthInitial extends AuthState {}
//
// class AuthUnauthenticated extends AuthState {}
//
// class AuthAuthenticated extends AuthState {
//   final String userId;
//   AuthAuthenticated({required this.userId});
//   @override
//   List<Object?> get props => [userId];
// }
//
// class AuthPhoneVerificationRequired extends AuthState {}
//
//
//
// // lib/screens/splash_screen.dart
//
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _initApp();
//   }
//
//   void _initApp() async {
//     await Future.delayed(const Duration(seconds: 2));
//     context.read<AuthBloc>().add(AppStarted());
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       body: Center(child: CircularProgressIndicator()),
//     );
//   }
// }
//
//
// // lib/screens/login_screen.dart
//
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//
//   void _login() {
//     if (_formKey.currentState!.validate()) {
//       context.read<AuthBloc>().add(LoginRequested(
//         _emailController.text.trim(),
//         _passwordController.text.trim(),
//       ));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Login')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               CustomTextField(
//                 controller: _emailController,
//                 labelText: 'Email',
//                 keyboardType: TextInputType.emailAddress,
//                 validator: (v) {
//                   if (v == null || v.isEmpty) return 'Enter email';
//                   if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Invalid email';
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 16),
//               CustomTextField(
//                 controller: _passwordController,
//                 labelText: 'Password',
//                 obscureText: true,
//                 validator: (v) => v != null && v.length >= 6 ? null : 'Password min 6 chars',
//               ),
//               const SizedBox(height: 16),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton(onPressed: () {}, child: const Text('Forgot Password?')),
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton(onPressed: _login, child: const Text('Login')),
//               const SizedBox(height: 16),
//               TextButton(
//                 onPressed: () {
//                   // Navigate to Register screen (not implemented here)
//                 },
//                 child: const Text("Don't have an account? Register"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
// // lib/widgets/custom_text_field.dart
//
//
// class CustomTextField extends StatelessWidget {
//   final TextEditingController controller;
//   final String labelText;
//   final bool obscureText;
//   final TextInputType keyboardType;
//   final String? Function(String?)? validator;
//   final bool enabled; // add this
//
//   const CustomTextField({
//     super.key,
//     required this.controller,
//     required this.labelText,
//     this.obscureText = false,
//     this.keyboardType = TextInputType.text,
//     this.validator,
//     this.enabled = true, // default true
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       keyboardType: keyboardType,
//       validator: validator,
//       enabled: enabled, // pass here
//       decoration: InputDecoration(
//         labelText: labelText,
//         filled: true,
//         fillColor: Colors.white,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//       ),
//     );
//   }
// }
//
//
// // lib/screens/phone_verification_screen.dart
//
//
// class PhoneVerificationScreen extends StatefulWidget {
//   const PhoneVerificationScreen({super.key});
//   @override
//   State<PhoneVerificationScreen> createState() => _PhoneVerificationScreenState();
// }
//
// class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
//   final _otpController = TextEditingController();
//
//   void _verifyOtp() {
//     // Simulate OTP verification success
//     if (_otpController.text.trim().length == 6) {
//       context.read<AuthBloc>().add(PhoneVerified());
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Enter valid 6 digit OTP')),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Phone Verification')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             const Text(
//               'Enter the 6-digit OTP sent to your registered phone number',
//               style: TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: _otpController,
//               keyboardType: TextInputType.number,
//               maxLength: 6,
//               decoration: InputDecoration(
//                 labelText: 'OTP',
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//               ),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(onPressed: _verifyOtp, child: const Text('Verify')),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//
//
// // lib/screens/home_screen.dart
//
//
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   String searchQuery = '';
//
//   void _openFilterDialog() async {
//     await showDialog(
//       context: context,
//       builder: (_) => const JobSearchFilterDialog(),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: TextField(
//           decoration: InputDecoration(
//             hintText: 'Search jobs',
//             border: InputBorder.none,
//             suffixIcon: IconButton(
//               icon: const Icon(Icons.filter_list),
//               onPressed: _openFilterDialog,
//             ),
//           ),
//           onChanged: (val) => setState(() => searchQuery = val),
//         ),
//         actions: [
//           IconButton(onPressed: () {}, icon: const Icon(Icons.notifications)),
//         ],
//       ),
//       drawer: const DrawerWidget(),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildJobSection('Recommended Jobs'),
//             const SizedBox(height: 20),
//             _buildJobSection('Jobs Based on Your Profile'),
//             const SizedBox(height: 20),
//             _buildJobSection('Jobs You Might Like'),
//           ],
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: 0,
//         onTap: (index) {
//           // Handle navigation: 0=Home,1=Apply,2=Profile
//           if (index == 1) {
//             Navigator.pushNamed(context, '/apply');
//           } else if (index == 2) {
//             Navigator.pushNamed(context, '/profile');
//           }
//         },
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Apply'),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildJobSection(String title) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const Spacer(),
//             TextButton(onPressed: () {}, child: const Text('View All')),
//           ],
//         ),
//         SizedBox(
//           height: 180,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             itemCount: 5, // Should be dynamic based on data
//             separatorBuilder: (_, __) => const SizedBox(width: 12),
//             itemBuilder: (_, index) => const JobCard(),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
//
// // lib/widgets/drawer_widget.dart
//
// class DrawerWidget extends StatelessWidget {
//   const DrawerWidget({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: SafeArea(
//         child: Column(
//           children: [
//             UserAccountsDrawerHeader(
//               accountName: const Text('John Doe'),
//               accountEmail: const Text('john.doe@example.com'),
//               currentAccountPicture: CircleAvatar(
//                 backgroundColor: Colors.white,
//                 child: Text(
//                   'J',
//                   style: TextStyle(fontSize: 40, color: Theme.of(context).primaryColor),
//                 ),
//               ),
//             ),
//             ListTile(
//               leading: const Icon(Icons.work),
//               title: const Text('Recommended Jobs'),
//               onTap: () {},
//             ),
//             ListTile(
//               leading: const Icon(Icons.bookmark),
//               title: const Text('Saved Jobs'),
//               onTap: () {},
//             ),
//             ListTile(
//               leading: const Icon(Icons.settings),
//               title: const Text('Settings'),
//               onTap: () {},
//             ),
//             ListTile(
//               leading: const Icon(Icons.info),
//               title: const Text('About Us'),
//               onTap: () {},
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//
//
// // lib/widgets/job_card.dart
//
//
// class JobCard extends StatelessWidget {
//   const JobCard({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 280,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.blue[50],
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Job Title', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           const Text('Company Name'),
//           const SizedBox(height: 8),
//           const Text('Location'),
//           const Spacer(),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text('Internship', style: TextStyle(color: Colors.green)),
//               ElevatedButton(
//                 onPressed: () {},
//                 child: const Text('Apply'),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
// // lib/screens/job_search_filter_dialog.dart
//
//
// class JobSearchFilterDialog extends StatefulWidget {
//   const JobSearchFilterDialog({super.key});
//   @override
//   State<JobSearchFilterDialog> createState() => _JobSearchFilterDialogState();
// }
//
// class _JobSearchFilterDialogState extends State<JobSearchFilterDialog> {
//   String? experience;
//   String? place;
//   bool recentlyAdded = false;
//   bool activeJobs = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: const Text('Filter Jobs'),
//       content: SingleChildScrollView(
//         child: Column(
//           children: [
//             DropdownButtonFormField<String>(
//               value: experience,
//               decoration: const InputDecoration(labelText: 'Experience'),
//               items: ['Fresher', '1 year', '2 years', '3+ years']
//                   .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                   .toList(),
//               onChanged: (val) => setState(() => experience = val),
//             ),
//             TextFormField(
//               decoration: const InputDecoration(labelText: 'Place'),
//               onChanged: (val) => setState(() => place = val),
//             ),
//             CheckboxListTile(
//               title: const Text('Recently Added'),
//               value: recentlyAdded,
//               onChanged: (val) => setState(() => recentlyAdded = val ?? false),
//             ),
//             CheckboxListTile(
//               title: const Text('Active Jobs'),
//               value: activeJobs,
//               onChanged: (val) => setState(() => activeJobs = val ?? false),
//             ),
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
//         ElevatedButton(
//           onPressed: () {
//             // Apply filters here
//             Navigator.pop(context);
//           },
//           child: const Text('Apply'),
//         ),
//       ],
//     );
//   }
// }
//
//
// // lib/screens/profile_screen.dart
//
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   final _formKey = GlobalKey<FormState>();
//
//   final _nameController = TextEditingController(text: 'John Doe');
//   final _designationController = TextEditingController(text: 'Student');
//   final _aboutController = TextEditingController();
//   final _skillsController = TextEditingController();
//
//   // Career preference fields
//   final _preferredLocationController = TextEditingController();
//   final _preferredRoleController = TextEditingController();
//   final _preferredSalaryController = TextEditingController();
//   final _preferredShiftController = TextEditingController();
//   final _jobTypeController = TextEditingController();
//   final _employmentTypeController = TextEditingController();
//
//   // Basic details fields
//   String jobLookingStatus = 'Actively Looking';
//   String fresherOrExperienced = 'Fresher';
//   final _currentCityController = TextEditingController();
//   final _annualSalaryController = TextEditingController();
//   final _mobileNumberController = TextEditingController();
//   String noticePeriod = '1 month';
//
//   // Additional fields for students
//   final _trainingCenterController = TextEditingController();
//   final _courseController = TextEditingController();
//   final _passedOutController = TextEditingController();
//   final _projectDetailsController = TextEditingController();
//   final _previousExpYearsController = TextEditingController();
//   final _previousExpDetailsController = TextEditingController();
//
//   bool editing = false;
//
//   void _toggleEditing() {
//     setState(() {
//       editing = !editing;
//     });
//   }
//
//   void _saveProfile() {
//     if (_formKey.currentState!.validate()) {
//       // Save profile locally or via bloc
//       _toggleEditing();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Profile saved')),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Profile'),
//         actions: [
//           IconButton(
//             icon: Icon(editing ? Icons.save : Icons.edit),
//             onPressed: editing ? _saveProfile : _toggleEditing,
//           ),
//         ],
//       ),
//       drawer: const DrawerWidget(),
//       body: Form(
//         key: _formKey,
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Center(
//                 child: CircleAvatar(
//                   radius: 50,
//                   child: Text(_nameController.text.isNotEmpty ? _nameController.text[0] : 'U', style: const TextStyle(fontSize: 40)),
//                 ),
//               ),
//               const SizedBox(height: 16),
//
//               // Name
//               CustomTextField(
//                 controller: _nameController,
//                 labelText: 'Name',
//                 validator: (v) => v == null || v.isEmpty ? 'Required' : null,
//                 enabled: editing,
//               ),
//               const SizedBox(height: 16),
//
//               // Designation
//               CustomTextField(
//                 controller: _designationController,
//                 labelText: 'Designation',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 16),
//
//               // About
//               CustomTextField(
//                 controller: _aboutController,
//                 labelText: 'About',
//                 enabled: editing,
//                 keyboardType: TextInputType.multiline,
//               ),
//               const SizedBox(height: 16),
//
//               // Skills
//               CustomTextField(
//                 controller: _skillsController,
//                 labelText: 'Skills',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 32),
//
//               const Text('Job Looking Status', style: TextStyle(fontWeight: FontWeight.bold)),
//               Column(
//                 children: [
//                   RadioListTile<String>(
//                     title: const Text('Actively Looking'),
//                     value: 'Actively Looking',
//                     groupValue: jobLookingStatus,
//                     onChanged: editing ? (val) => setState(() => jobLookingStatus = val!) : null,
//                   ),
//                   RadioListTile<String>(
//                     title: const Text('Casually Exploring'),
//                     value: 'Casually Exploring',
//                     groupValue: jobLookingStatus,
//                     onChanged: editing ? (val) => setState(() => jobLookingStatus = val!) : null,
//                   ),
//                   RadioListTile<String>(
//                     title: const Text('Not Looking'),
//                     value: 'Not Looking',
//                     groupValue: jobLookingStatus,
//                     onChanged: editing ? (val) => setState(() => jobLookingStatus = val!) : null,
//                   ),
//                   RadioListTile<String>(
//                     title: const Text('Internship / Part Time Jobs'),
//                     value: 'Internship / Part Time Jobs',
//                     groupValue: jobLookingStatus,
//                     onChanged: editing ? (val) => setState(() => jobLookingStatus = val!) : null,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 32),
//
//               // Career Preferences
//               const Text('Career Preferences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _preferredLocationController,
//                 labelText: 'Preferred Location',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _preferredRoleController,
//                 labelText: 'Preferred Role',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _preferredSalaryController,
//                 labelText: 'Preferred Salary',
//                 enabled: editing,
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _preferredShiftController,
//                 labelText: 'Preferred Shift',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _jobTypeController,
//                 labelText: 'Job Type',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _employmentTypeController,
//                 labelText: 'Employment Type',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 32),
//
//               // Basic Details
//               const Text('Basic Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Expanded(
//                     child: RadioListTile<String>(
//                       title: const Text('Fresher'),
//                       value: 'Fresher',
//                       groupValue: fresherOrExperienced,
//                       onChanged: editing ? (val) => setState(() => fresherOrExperienced = val!) : null,
//                     ),
//                   ),
//                   Expanded(
//                     child: RadioListTile<String>(
//                       title: const Text('Experienced'),
//                       value: 'Experienced',
//                       groupValue: fresherOrExperienced,
//                       onChanged: editing ? (val) => setState(() => fresherOrExperienced = val!) : null,
//                     ),
//                   ),
//                 ],
//               ),
//               CustomTextField(
//                 controller: _currentCityController,
//                 labelText: 'Current City',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _annualSalaryController,
//                 labelText: 'Annual Salary',
//                 enabled: editing,
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _mobileNumberController,
//                 labelText: 'Mobile Number',
//                 enabled: editing,
//                 keyboardType: TextInputType.phone,
//               ),
//               const SizedBox(height: 8),
//               DropdownButtonFormField<String>(
//                 value: noticePeriod,
//                 decoration: const InputDecoration(
//                   labelText: 'Notice Period',
//                   border: OutlineInputBorder(),
//                   filled: true,
//                   fillColor: Colors.white,
//                 ),
//                 items: [
//                   '15 days',
//                   '1 month',
//                   '2 months',
//                   '3 months',
//                   'More than 3 months',
//                 ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                 onChanged: editing ? (val) => setState(() => noticePeriod = val ?? noticePeriod) : null,
//               ),
//               const SizedBox(height: 16),
//
//               // Previous experience
//               CustomTextField(
//                 controller: _previousExpYearsController,
//                 labelText: 'Previous Experience (years)',
//                 enabled: editing,
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _previousExpDetailsController,
//                 labelText: 'Previous Experience Details',
//                 enabled: editing,
//                 keyboardType: TextInputType.multiline,
//               ),
//               const SizedBox(height: 16),
//
//               // Training Center / College details
//               const Text('Training Center / College Details', style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _trainingCenterController,
//                 labelText: 'Current/Last Training Center or College/University',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _courseController,
//                 labelText: 'Course or Program',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _passedOutController,
//                 labelText: 'Passed Out (MM/YY)',
//                 enabled: editing,
//               ),
//               const SizedBox(height: 8),
//               CustomTextField(
//                 controller: _projectDetailsController,
//                 labelText: 'Project Details',
//                 enabled: editing,
//                 keyboardType: TextInputType.multiline,
//               ),
//               const SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
// // lib/screens/apply_screen.dart
//
//
// class ApplyScreen extends StatelessWidget {
//   const ApplyScreen({super.key});
//   @override
//   Widget build(BuildContext context) {
//     // Placeholder for applied jobs list
//     return Scaffold(
//       appBar: AppBar(title: const Text('Applied Jobs')),
//       body: ListView.builder(
//         itemCount: 10, // Should be dynamic
//         itemBuilder: (context, index) {
//           return ListTile(
//             title: Text('Job Title #$index'),
//             subtitle: Text('Status: Submitted to Placement Officer'),
//             trailing: const Icon(Icons.arrow_forward_ios),
//             onTap: () {
//               // Show application detail
//             },
//           );
//         },
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: 1,
//         onTap: (index) {
//           if (index == 0) Navigator.pushNamed(context, '/home');
//           if (index == 2) Navigator.pushNamed(context, '/profile');
//         },
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Apply'),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
//         ],
//       ),
//     );
//   }
// }
//
// // lib/blocs/profile_bloc.dart
//
//
// class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
//   ProfileBloc() : super(ProfileInitial()) {
//     on<LoadProfile>(_onLoadProfile);
//     on<UpdateProfile>(_onUpdateProfile);
//   }
//
//   Future<void> _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) async {
//     emit(ProfileLoading());
//     try {
//       // Simulate fetching profile data (replace with real data fetch)
//       await Future.delayed(const Duration(seconds: 1));
//       // Dummy profile data
//       final profileData = {
//         'name': 'John Doe',
//         'designation': 'Student',
//         'about': '',
//         'skills': '',
//         // Add other fields as needed
//       };
//       emit(ProfileLoaded(profileData));
//     } catch (e) {
//       emit(ProfileError('Failed to load profile'));
//     }
//   }
//
//   Future<void> _onUpdateProfile(UpdateProfile event, Emitter<ProfileState> emit) async {
//     emit(ProfileLoading());
//     try {
//       // Simulate saving profile data (replace with real save logic)
//       await Future.delayed(const Duration(seconds: 1));
//       emit(ProfileLoaded(event.profileData));
//     } catch (e) {
//       emit(ProfileError('Failed to update profile'));
//     }
//   }
// }
//
// // lib/blocs/profile_event.dart
//
//
// abstract class ProfileEvent extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class LoadProfile extends ProfileEvent {}
//
// class UpdateProfile extends ProfileEvent {
//   final Map<String, dynamic> profileData;
//   UpdateProfile(this.profileData);
//
//   @override
//   List<Object?> get props => [profileData];
// }
//
//
// // lib/blocs/profile_state.dart
//
//
// abstract class ProfileState extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class ProfileInitial extends ProfileState {}
//
// class ProfileLoading extends ProfileState {}
//
// class ProfileLoaded extends ProfileState {
//   final Map<String, dynamic> profileData;
//   ProfileLoaded(this.profileData);
//
//   @override
//   List<Object?> get props => [profileData];
// }
//
// class ProfileError extends ProfileState {
//   final String message;
//   ProfileError(this.message);
//
//   @override
//   List<Object?> get props => [message];
// }
//
//
// // lib/blocs/job_bloc.dart
//
//
// class JobBloc extends Bloc<JobEvent, JobState> {
//   JobBloc() : super(JobInitial()) {
//     on<LoadRecommendedJobs>(_onLoadRecommendedJobs);
//     on<LoadJobsBasedOnProfile>(_onLoadJobsBasedOnProfile);
//     on<LoadJobsYouMightLike>(_onLoadJobsYouMightLike);
//     on<ApplyJob>(_onApplyJob);
//   }
//
//   Future<void> _onLoadRecommendedJobs(LoadRecommendedJobs event, Emitter<JobState> emit) async {
//     emit(JobLoading());
//     try {
//       // Simulate fetching recommended jobs
//       await Future.delayed(const Duration(seconds: 1));
//       // Dummy job list
//       final jobs = List.generate(5, (index) => 'Recommended Job #$index');
//       emit(RecommendedJobsLoaded(jobs));
//     } catch (e) {
//       emit(JobError('Failed to load recommended jobs'));
//     }
//   }
//
//   Future<void> _onLoadJobsBasedOnProfile(LoadJobsBasedOnProfile event, Emitter<JobState> emit) async {
//     emit(JobLoading());
//     try {
//       // Simulate fetching jobs based on profile
//       await Future.delayed(const Duration(seconds: 1));
//       final jobs = List.generate(5, (index) => 'Profile Based Job #$index');
//       emit(JobsBasedOnProfileLoaded(jobs));
//     } catch (e) {
//       emit(JobError('Failed to load jobs based on profile'));
//     }
//   }
//
//   Future<void> _onLoadJobsYouMightLike(LoadJobsYouMightLike event, Emitter<JobState> emit) async {
//     emit(JobLoading());
//     try {
//       await Future.delayed(const Duration(seconds: 1));
//       final jobs = List.generate(5, (index) => 'Jobs You Might Like #$index');
//       emit(JobsYouMightLikeLoaded(jobs));
//     } catch (e) {
//       emit(JobError('Failed to load jobs you might like'));
//     }
//   }
//
//   Future<void> _onApplyJob(ApplyJob event, Emitter<JobState> emit) async {
//     emit(JobLoading());
//     try {
//       // Simulate applying to job
//       await Future.delayed(const Duration(seconds: 1));
//       emit(JobAppliedSuccess(event.jobId));
//     } catch (e) {
//       emit(JobError('Failed to apply to job'));
//     }
//   }
// }
//
// // lib/blocs/job_event.dart
//
//
// abstract class JobEvent extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class LoadRecommendedJobs extends JobEvent {}
//
// class LoadJobsBasedOnProfile extends JobEvent {}
//
// class LoadJobsYouMightLike extends JobEvent {}
//
// class ApplyJob extends JobEvent {
//   final String jobId;
//   ApplyJob(this.jobId);
//
//   @override
//   List<Object?> get props => [jobId];
// }
//
//
// // lib/blocs/job_state.dart
//
//
// abstract class JobState extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class JobInitial extends JobState {}
//
// class JobLoading extends JobState {}
//
// class RecommendedJobsLoaded extends JobState {
//   final List<String> jobs; // Replace String with Job model
//   RecommendedJobsLoaded(this.jobs);
//
//   @override
//   List<Object?> get props => [jobs];
// }
//
// class JobsBasedOnProfileLoaded extends JobState {
//   final List<String> jobs;
//   JobsBasedOnProfileLoaded(this.jobs);
//
//   @override
//   List<Object?> get props => [jobs];
// }
//
// class JobsYouMightLikeLoaded extends JobState {
//   final List<String> jobs;
//   JobsYouMightLikeLoaded(this.jobs);
//
//   @override
//   List<Object?> get props => [jobs];
// }
//
// class JobAppliedSuccess extends JobState {
//   final String jobId;
//   JobAppliedSuccess(this.jobId);
//
//   @override
//   List<Object?> get props => [jobId];
// }
//
// class JobError extends JobState {
//   final String message;
//   JobError(this.message);
//
//   @override
//   List<Object?> get props => [message];
// }