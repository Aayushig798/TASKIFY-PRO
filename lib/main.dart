// FINAL POLISHED VERSION (Professional Blue-White UI + Fixes)
// Updates:
// ✔ Blue-White Theme Everywhere
// ✔ Password Eye Toggle
// ✔ Fixed Schedule Filter (Today vs Upcoming correct)
// ✔ Improved Cards UI + Padding + Typography

import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.indigo,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
      ),
      home: LoginPage(),
    );
  }
}

// ---------------- MODEL ----------------
class Task {
  String title;
  DateTime dateTime;
  bool isDone;

  Task({required this.title, required this.dateTime, this.isDone = false});
}

// ---------------- LOGIN ----------------
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  bool obscure = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.indigo, Colors.blueAccent]),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Taskify Pro", style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                TextField(controller: name, decoration: input("Name")),
                TextField(controller: email, decoration: input("Email")),
                TextField(
                  controller: pass,
                  obscureText: obscure,
                  decoration: input("Password").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscure = !obscure),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(userName: name.text)));
                  },
                  child: Text("Enter", style: TextStyle(color: Colors.indigo)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration input(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

// ---------------- HOME ----------------
class HomePage extends StatefulWidget {
  final String userName;
  HomePage({required this.userName});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  List<Task> tasks = [];
  List<String> notes = [];

  @override
  Widget build(BuildContext context) {
    final pages = [
      TasksPage(tasks: tasks),
      SchedulePage(tasks: tasks),
      NotesPage(notes: notes),
      FocusPage()
    ];

    return Scaffold(
      appBar: AppBar(title: Text("Welcome, ${widget.userName}")),
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.check), label: "Tasks"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Schedule"),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: "Notes"),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: "Focus"),
        ],
      ),
    );
  }
}

// ---------------- TASKS ----------------
class TasksPage extends StatefulWidget {
  final List<Task> tasks;
  TasksPage({required this.tasks});

  @override
  _TasksPageState createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  TextEditingController controller = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  void addTask() async {
    selectedDate = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime(2100), initialDate: DateTime.now());
    selectedTime = await showTimePicker(context: context, initialTime: TimeOfDay.now());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Task"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty && selectedDate != null && selectedTime != null) {
                final dt = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day, selectedTime!.hour, selectedTime!.minute);
                setState(() => widget.tasks.add(Task(title: controller.text, dateTime: dt)));
              }
              controller.clear();
              Navigator.pop(context);
            },
            child: Text("Add"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(onPressed: addTask, child: Icon(Icons.add)),
      body: widget.tasks.isEmpty
          ? Center(child: Text("No Tasks Yet"))
          : ListView.builder(
              itemCount: widget.tasks.length,
              itemBuilder: (_, i) {
                final t = widget.tasks[i];
                return Dismissible(
                  key: Key(i.toString()),
                  onDismissed: (_) => setState(() => widget.tasks.removeAt(i)),
                  child: Card(
                    elevation: 6,
                    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(t.title, style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${t.dateTime}"),
                      leading: Checkbox(value: t.isDone, onChanged: (v) => setState(() => t.isDone = v!)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- SCHEDULE ----------------
class SchedulePage extends StatelessWidget {
  final List<Task> tasks;
  SchedulePage({required this.tasks});

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();

    DateTime startOfToday = DateTime(now.year, now.month, now.day);
    DateTime endOfToday = startOfToday.add(Duration(days: 1));

    List<Task> today = tasks.where((t) => t.dateTime.isAfter(startOfToday) && t.dateTime.isBefore(endOfToday)).toList();
    List<Task> upcoming = tasks.where((t) => t.dateTime.isAfter(endOfToday)).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Schedule",style:TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          bottom: TabBar(tabs: [Tab(text: "Today"), Tab(text: "Upcoming")]),
        ),
        body: TabBarView(
          children: [
            today.isEmpty ? Center(child: Text("No Tasks Today")) : ListView(children: today.map((t) => ListTile(title: Text(t.title))).toList()),
            upcoming.isEmpty ? Center(child: Text("No Upcoming Tasks")) : ListView(children: upcoming.map((t) => ListTile(title: Text(t.title))).toList()),
          ],
        ),
      ),
    );
  }
}

// ---------------- NOTES ----------------
class NotesPage extends StatefulWidget {
  final List<String> notes;
  NotesPage({required this.notes});

  @override
  _NotesPageState createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  TextEditingController controller = TextEditingController();

  void addNote() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Note"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) setState(() => widget.notes.add(controller.text));
              controller.clear();
              Navigator.pop(context);
            },
            child: Text("Save"),
          )
        ],
      ),
    );
  }

  @override
 Widget build(BuildContext context) {
  return Scaffold(
    floatingActionButton: FloatingActionButton(
      onPressed: addNote,
      child: Icon(Icons.add),
    ),
    body: widget.notes.isEmpty
        ? Center(
            child: Text(
              "No Notes Yet 📝",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          )
        : GridView.builder(
            padding: EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6, // 🔥 controls height (important)
            ),
            itemCount: widget.notes.length,
            itemBuilder: (_, i) => Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Text(
                  widget.notes[i],
                  style: TextStyle(fontSize: 14),
                  maxLines: 4, // 🔥 prevents overflow
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
  );
}
}

// ---------------- FOCUS ----------------
class FocusPage extends StatefulWidget {
  @override
  _FocusPageState createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  int seconds = 0;
  bool running = false;

  void setTime() {
    showDialog(
      context: context,
      builder: (_) {
        TextEditingController input = TextEditingController();
        return AlertDialog(
          title: Text("Set Timer (minutes)"),
          content: TextField(controller: input, keyboardType: TextInputType.number),
          actions: [
            TextButton(
              onPressed: () {
                seconds = int.parse(input.text) * 60;
                setState(() {});
                Navigator.pop(context);
              },
              child: Text("Set"),
            )
          ],
        );
      },
    );
  }

  void start() async {
    running = true;
    while (seconds > 0 && running) {
      await Future.delayed(Duration(seconds: 1));
      setState(() => seconds--);
    }
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}",
            style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 30), // 👈 timer aur buttons ke beech space

          ElevatedButton(onPressed: setTime, child: Text("Set Timer")),

          SizedBox(height: 12), // 👈 buttons ke beech gap

          ElevatedButton(onPressed: start, child: Text("Start")),

          SizedBox(height: 12),

          ElevatedButton(
            onPressed: () => setState(() => running = false),
            child: Text("Stop"),
          ),
        ],
      ),
    ),
  );
}
}



