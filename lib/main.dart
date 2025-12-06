import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'MarkNoDetails.dart';
import 'MarketingDetails2.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'splash.dart';
// import 'package:flutter/foundation.dart'; // <-- This defines kIsWeb
//  import 'dart:js_interop';

//  @JS('history.replaceState')
//  external void historyReplaceState(JSAny? state, JSString title, JSString url);
//
// void main() {
//   WidgetsFlutterBinding.ensureInit\ialized();
//
//   if (kIsWeb) {
//     historyReplaceState(
//         null,
//         'Login'.toJS,
//         '/login'.toJS
//     );
//   }
//
//   runApp(const MyApp());
// }
 void main() {
   runApp(const MyApp());
 }
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ColorScheme lightColorScheme = const ColorScheme.light(
      primary: Color(0xFF337AB7),
      onPrimary: Colors.white,
      secondary: Color(0xFFFFD700),
      onSecondary: Colors.black,
      surface: Color(0xFFF0F0F0),
      onSurface: Colors.black87,
      error: Color(0xFFB00020),
      onError: Colors.white,
      background: Colors.white,
      onBackground: Colors.black87,
    );

    return MaterialApp(
      routes: {
        '/login': (context) => SelectUserLoginScreen(),
        '/home': (context) => HomePage(
          key: HomePage.homePageKey,
          username: UserSession.instance.username,
          isAdmin: UserSession.instance.isAdmin,
          userId: UserSession.instance.userId,
          userType: UserSession.instance.userType,
        ),
        '/markDetails': (context) => MultiMarkNoProcessView(
          username: UserSession.instance.username,
          isAdmin: UserSession.instance.isAdmin,
          userId: UserSession.instance.userId,
          userType: UserSession.instance.userType,
        ),
      },
      initialRoute: '/login',
      title: 'Junior',
      theme: ThemeData(
        colorScheme: lightColorScheme,
        scaffoldBackgroundColor: lightColorScheme.background,
        appBarTheme: AppBarTheme(
          backgroundColor: lightColorScheme.primary,
          foregroundColor: lightColorScheme.onPrimary,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: lightColorScheme.onPrimary,
          ),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        cardTheme: const CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: lightColorScheme.primary,
            foregroundColor: lightColorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: lightColorScheme.surface,
          labelStyle: GoogleFonts.poppins(color: Colors.black54),
          floatingLabelStyle: GoogleFonts.poppins(color: lightColorScheme.primary),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: lightColorScheme.secondary,
          foregroundColor: lightColorScheme.onSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home:  SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ApiService {
  //static const String baseUrl = "http://10.20.8.211/FabricTracking/api/home"; // ASV machine
  // static const String baseUrl = "http://192.168.1.3/FabricTracking/api/home"; //Sathya API Publish
  // static const String baseUrl  = "http://192.168.1.95/FabricTracking/api/home"; // - Junior system
   static const String baseUrl  = "http://103.168.241.16/FabricTracking/api/home"; // - Junior Static API system
  // static const String baseUrl = "http://localhost:2960/api/home"; //API source

  static Future<Map<String, String>> getUserDatabase() async {
    final url = Uri.parse("$baseUrl/UserDatabase");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return jsonData.map((key, value) => MapEntry(key, value.toString()));
    } else {
      throw Exception("Failed to load user database: ${response.statusCode}");
    }
  }

  static Future<List<Map<String, dynamic>>> getTasks(String isAdmin, String userId ) async {
    final url = Uri.parse("$baseUrl/GetPendingProcesses?isAdmin=${isAdmin}&userId=${userId}");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) {
        return {
          "id": item["processId"].toString(),
          "title": item["process"].toString(),
          "status": item["status"]?.toString() ?? 'pending'
        };
      }).toList();
    } else {
      throw Exception("Failed to load tasks: ${response.statusCode}");
    }
  }

  static Future<List<Map<String, String>>> getMachines(String processId) async{
    var url = Uri.parse("$baseUrl/GetMachinesForProcess?ProcessId=$processId");
    var response = await http.get(url);

    if(response.statusCode == 200){
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) {
        return {
          "MachineId": item["machineId"].toString(),
          "MachineName": item["machineName"].toString(),
        };
      }).toList();
    } else {
      throw Exception("Failed to load machines: ${response.statusCode}");
    }
  }

  static Future<void> startProcess(String JobHeaderId, String markNoId, String status, String isStarted, String isCompleted, String processId, String username, String rowId, String machineId, String machine, String LoadedDateTime) async { 
    final url = Uri.parse("$baseUrl/StartProcess?JobHeaderId=$JobHeaderId&markNoId=$markNoId&Status=$status&isStarted=$isStarted&isCompleted=$isCompleted&processId=$processId&username=$username&rowId=$rowId&machine=$machine&machineId=$machineId&LoadedDateTime=$LoadedDateTime");
    final response = await http.post(url);

    if (response.statusCode != 200) {
      final Map<String,dynamic> errData = jsonDecode(response.body);
      print(errData);
      String errMsg = errData["Message"];
      print(errMsg);
      // throw Exception("Failed to start process: ${response.body}");
      throw Exception("Failed to start process: ${errMsg}");
    }
  }

  static Future<void> unstartProcess(String JobHeaderId, String markNoId, String status, String isStarted, String processId, String rowId) async {
    final url = Uri.parse("$baseUrl/UnStartProcess?JobHeaderId=$JobHeaderId&markNoId=$markNoId&Status=$status&isStarted=$isStarted&processId=$processId&rowId=$rowId");
    final response = await http.post(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to unstart process: ${response.body}");
    }
  }

  static Future<void> incompleteProcess(String JobHeaderId, String markNoId, String status, String isStarted, String isCompleted, String processId, String username, String rowId) async {
    final url = Uri.parse("$baseUrl/IncompleteProcess?JobHeaderId=$JobHeaderId&markNoId=$markNoId&Status=$status&isStarted=$isStarted&isCompleted=$isCompleted&processId=$processId&username=$username&rowId=$rowId");
    final response = await http.post(url);


    if(response.statusCode != 200) {
      final resObj = await json.decode(response.body);
      // throw Exception("${resObj["Message"]}");
      ScaffoldMessenger.of(HomePage.homePageKey.currentContext!).showSnackBar(
        SnackBar(content: Text(resObj["Message"])),
      );
    }
  }

  static Future<List<DcDetail>> getDcDetails(String processId, String isStarted, String isCompleted, String isAdmin, String userId) async {
    final url = Uri.parse("$baseUrl/GetDcDetails?processId=$processId&isStarted=$isStarted&isCompleted=$isCompleted&isAdmin=$isAdmin&userId=$userId");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((e) => DcDetail.fromJson(e)).toList();
    } else {
      final Map<String,dynamic> errData = jsonDecode(response.body);
      final String errMsg = errData["message"]??"Unknown error";
      print(response.body);
      print("test ${errMsg}");

      // throw Exception("Failed to load DC details: ${response.statusCode}; response.Message: ${response.body}");
      throw Exception("Failed to load DC details: ${response.statusCode}; response.Message: ${errMsg}");
    }
  }
}

class UserSession {
  UserSession._privateConstructor();

  static final UserSession _instance = UserSession._privateConstructor();

  static UserSession get instance => _instance;

  String username = "";
  String userId = "";
  String userType = "";
  bool isAdmin = false;

  bool get isLoggedIn => username.isNotEmpty && userId.isNotEmpty;
}


class SelectUserLoginScreen extends StatefulWidget {
  const SelectUserLoginScreen({Key? key}) : super(key: key);

  @override
  _SelectUserLoginScreenState createState() => _SelectUserLoginScreenState();
}

class _SelectUserLoginScreenState extends State<SelectUserLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();


  Map<String, List<dynamic>> _userDatabase = {};
  String? _selectedUser;
  bool? _isAdmin;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _fetchUserDatabase() async {
    try {
      var data = await ApiService.getUserDatabase();
      setState(() {
        final Map<String, dynamic> decoded = (data);
        _userDatabase = decoded.map((key, value) =>
            MapEntry(key,
                jsonDecode(value.replaceAllMapped(RegExp(r'([a-zA-Z0-9_+]+)(?=[,\]])'), (m) => '"${m[0]}"'))
            ));
        // _userDatabase = decoded.map((key, value) => MapEntry(key, value.split(',')));

        //     _userDatabase = _userDatabase.map(
        //   (key, value) => MapEntry(
        //     key,flutter clean
        //     List<dynamic>.from(value),
        //   ),
        // );

        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading users: $e")),
      );
    }
  }

  void _login() async {
    _loading = true;
    await _fetchUserDatabase();
    if (_formKey.currentState!.validate()) {
      _selectedUser = _usernameController.text;
      String enteredPassword = _passwordController.text;

      if (_userDatabase.containsKey(_selectedUser) &&
          enteredPassword == _userDatabase[_selectedUser!]![0]) {

        await UserSession.instance
          ..username = _selectedUser!
          ..isAdmin = _userDatabase[_selectedUser!]![1] == "true"
          ..userId = _userDatabase[_selectedUser!]![2]
          ..userType = _userDatabase[_selectedUser!]![3];

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
            _userDatabase[_selectedUser!]![3] == "MARKETTING"
                ? MultiMarkNoProcessView(
              userId: _userDatabase[_selectedUser!]![2],
              key: HomePage.homePageKey,
              username: _selectedUser!,
              isAdmin:
              _userDatabase[_selectedUser!]![1] == "true",
              userType: _userDatabase[_selectedUser!]![3],
            )
                : HomePage(
              key: HomePage.homePageKey, // GlobalKey<_HomePageState>
              username: _selectedUser!,
              isAdmin:
              _userDatabase[_selectedUser!]![1] == "true",
              userId: _userDatabase[_selectedUser!]![2],
              userType: _userDatabase[_selectedUser!]![3],
            ),
          ),
        );

        _usernameController.clear();
        _passwordController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          _userDatabase.containsKey(_selectedUser)
              ? const SnackBar(content: Text("Incorrect password"))
              : const SnackBar(content: Text("User not found")),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("User Login")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("User Login"),
      automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),
                  Container(
                    width: 250,
                    height: 150,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/Junior_Logo.png',
                      ),
                    ),
                  ),



                  // Icon(
                  //   Icons.person,
                  //   size: 100,
                  //   color: Theme.of(context).colorScheme.primary,
                  // ),
                  const SizedBox(height: 30),
                  Text(
                    "Welcome",
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Please enter username and password.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    constraints: BoxConstraints(maxWidth: 300),
                    child: TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) =>
                      value == null || value.isEmpty ? "Enter username" : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    constraints: BoxConstraints(maxWidth: 300),
                    child: TextFormField(

                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (value) =>
                      value == null || value.isEmpty ? "Enter password" : null,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _login,
                    child: const Text("Login"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Process {
  final String id;
  final String name;

  Process({required this.id, required this.name});
}

class MarkNo {
  final String markNo;
  final String date;
  final String customer;
  final String PDCNo;
  final String weight;
  final String status;

  MarkNo({
    required this.markNo,
    required this.date,
    required this.customer,
    required this.PDCNo,
    required this.weight,
    required this.status,
  });
}

class HomePage extends StatefulWidget {
  final String username;
  final bool isAdmin;
  final String userId;
  final String userType;

  static final GlobalKey<_HomePageState> homePageKey = GlobalKey<_HomePageState>();
  const HomePage({Key? key, required this.username, required this.isAdmin, required this.userId, required this.userType}) : super(key: key);


  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> tasks = [];
  bool isLoading = true;
  String errorMessage = "";


  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    try {
      final fetchedTasks = await ApiService.getTasks(widget.isAdmin.toString() =="true" ? "1": "0", widget.userId.toString());
      setState(() {
        tasks = fetchedTasks;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  void refreshTasks() {
    fetchTasks();
  }

  bool isAdminFlag() {
    return widget.isAdmin;
  }

  // int _selectedIndex = 0;

  // final List<Widget> _pages = [
  //   // Add your pages here
  //   Center(child: Text("Home Page")), // Placeholder for the home page
  //   MarkNowiseProcessScreen(), // MarkNo Details page
  // ];

  // void _onItemTapped(int index) {
  //   setState(() {
  //     _selectedIndex = index;
  //   });

  @override
  Widget build(BuildContext context) {
    final toBeStarted = tasks.where((task) => task['status'] == 'pending').toList();
    final toBeCompleted = tasks.where((task) => task['status'] == 'started').toList();
    final completed = {
      for (var t in tasks.where((t) => t['status'] == 'completed')) t['title']: t
    }.values.toList();


    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: 35,
          centerTitle: false,
          leading: Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          title: Container(
            height: 40,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Image.asset('assets/Junior_Logo.png'),
            ),
          ), // title: const Text(
          //   "JPM",
          //   style: TextStyle(
          //     fontSize: 20,
          //     overflow: TextOverflow.ellipsis,
          //   ),
          //   // textAlign: TexAlign.start,

          // ),
          actions: [
            Icon( Icons.person, size: 20, color: Colors.white),
            Text(
              " ${widget.username}  ",
              style: const TextStyle(fontSize: 12),
            ),
            IconButton(
              onPressed: () => _showLogoutDialog(),
              icon: const Icon(Icons.logout),
              tooltip: "Logout",
            ),
          ],
          bottom: TabBar(
            labelStyle: const TextStyle(fontSize: 8, fontWeight: FontWeight.w500),
            indicatorColor: Theme.of(context).colorScheme.secondary,
            labelColor: Theme.of(context).colorScheme.secondary,
            unselectedLabelColor: Theme.of(context).colorScheme.onPrimary.withOpacity(0.7),
            tabs: [
              ASVTab(title: "START PROCESS", count: toBeStarted.length),
              ASVTab(title: "RUNNING", count: toBeCompleted.length),
              ASVTab(title: "COMPLETED", count: completed.length),
            ],
            onTap: (value) => fetchTasks(),
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              DrawerHeader(
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary

                ),
                child: Text(
                  'Fabric Tracking',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: const Text('Mark No. status'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MultiMarkNoProcessView(
                        userId: widget.userId,
                        username: widget.username,
                        isAdmin: widget.isAdmin,
                        userType: widget.userType,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutDialog();
                },
              ),
            ],
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage.isNotEmpty
            ? Center(child: Text(errorMessage))
            : TabBarView(
          children: [
            _buildTaskList(toBeStarted, "Processes To be Started"),
            _buildTaskList(toBeCompleted, "Processes To be Completed"),
            _buildTaskList(completed, "Completed Processes"),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0, // <-- Always highlight Home tab
          onTap: (index) {
            if (index == 1) {
              Navigator.pushNamed(context, '/markDetails');
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
                icon: Icon(Icons.list_alt), label: "Mark No. Details"),
          ],
        ),
        // floatingActionButton: Row(
        //   mainAxisAlignment: MainAxisAlignment.end,
        //   children: [
        //     FloatingActionButton(
        //       heroTag: 'marketingDetails1',
        //       onPressed: () {
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(builder: (context) => MultiMarkNoProcessView()),
        //         );
        //       },
        //       child: const Icon(Icons.account_tree_rounded),
        //       tooltip: "Marketing Details",
        //     ),
        //     const SizedBox(width: 16),
        //     FloatingActionButton(
        //       heroTag: 'marketingDetails2',
        //       onPressed: () {
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(builder: (context) => MultiMarkNoProcessView()),
        //         );
        //       },
        //       child: const Icon(Icons.account_tree_rounded),
        //       tooltip: "Marketing Details (Multi)",
        //     ),
        //   ],
        // ),
      ),
    );
  }

  Widget _buildTaskList(List<Map<String, dynamic>> tasks, String sectionTitle) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list_alt, size: 80, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              "No Job details found in '$sectionTitle'.",
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final isCompleted = task['status'] == 'completed';
        final isStarted = task['status'] == 'started';
        return Card(
          elevation: 4,
          child: ExpansionTile(
            leading: Icon(
              isCompleted ? Icons.check_circle : (isStarted ? Icons.pending : Icons.timer_sharp),
              color: isCompleted ? Colors.green : Theme.of(context).colorScheme.primary,
            ),
            title: Text(
              task['title']!,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                color: isCompleted ? Colors.black54 : Colors.black,
              ),
            ),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                child: DcDetailsCard(process: task['title'],processId: task['id']!, isStarted: task['status'] == 'completed' ? "-1" : task['status'] == 'started' ? "1": "0",
                    isCompleted: task['status'] == 'completed' ? "1" : "0",
                    isAdmin: widget.isAdmin.toString(), userId: widget.userId.toString() , username: widget.username.toString(), userType: widget.userType.toString()),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Logout", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                // Navigator.of(context).popUntil((route) => route.isFirst);
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);

              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }
}

class ASVTab extends StatelessWidget {
  final String title;
  final int count;

  const ASVTab({super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        Text("$title (${count})", style: const TextStyle(fontSize: 14), textAlign: TextAlign.center),
        const SizedBox(height: 10),
      ],
    );
  }
}

class MarkNowiseProcessScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark No Details')),
      body: const Center(child: Text('This is the MarkNoDetails screen.')),
    );
  }
}

/*
class MultiMarkNoProcessView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Multi Mark No View')),
      body: const Center(child: Text('This is the MultiMarkNoProcessView screen.')),
    );
  }
}
*/

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({Key? key, required this.title}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }
}

// class ProcessTile extends StatelessWidget {
//   final String title;
//   final IconData icon;
//   final Color color;
//   final VoidCallback? onTap;
//   const ProcessTile({
//     Key? key,
//     required this.title,
//     required this.icon,
//     required this.color,
//     this.onTap,
//   }) : super(key: key);
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 6),
//       child: ListTile(
//         leading: Icon(icon, color: color, size: 28),
//         title: Text(title),
//         trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//         onTap: onTap,
//       ),
//     );
//   }
// }

class ProcessDetailPage extends StatelessWidget {
  final String title;
  final Map<String, String> details;
  const ProcessDetailPage({
    Key? key,
    required this.title,
    required this.details,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final List<Widget> detailCards = details.entries.map((entry) {
      return Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: ListTile(
          title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(entry.value),
        ),
      );
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text("Details: $title"),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ListView(
          children: detailCards,
        ),
      ),
    );
  }
}

class Marketing extends StatefulWidget {
  const Marketing({super.key});
  @override
  State<Marketing> createState() => _MarketingState();
}

class _MarketingState extends State<Marketing> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold();
  }
}

