import 'dart:io';
import 'package:attendants/classes/branch.dart';
import 'package:attendants/classes/create_codes.dart';
import 'package:attendants/classes/export.dart';
import 'package:attendants/classes/session.dart';
import 'package:attendants/classes/sql_center.dart';
import 'package:attendants/classes/style.dart';
import 'package:attendants/generated/l10n.dart';
import 'package:attendants/screens/add_student_screen.dart';
import 'package:attendants/screens/chapters_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/code_card.dart';
import '../widgets/session_card.dart';

class Home extends StatefulWidget {
  const Home({Key? key, required this.connected, required this.connection, required this.currentStage}) : super(key: key);
  final bool connected;
  final String connection;
  final String currentStage;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // State variables moved inside the class
  String selectedState = "Offline";
  final TextEditingController howManyCodesController = TextEditingController();
  final TextEditingController priceCodesController = TextEditingController();
  final TextEditingController specificWeekController = TextEditingController();
  
  bool sending = false;
  List<String> codes = [];
  List<Widget> codesCardsToDisplay = [];
  bool connected = false;
  bool codesloading = false;
  String connection = "";
  String settingsMode = "";
  String currentStage = "";
  
  List sessionsOne = [];
  List sessionsTwo = [];
  List sessionsThree = [];
  List<Session> sessions = [];
  List<Widget> sessionsView = [];
  List<Widget> sessionsViewTwo = [];
  List<Widget> sessionsViewThree = [];
  
  bool loading = false;
  bool loading2 = false;
  int specificWeek = 0;

  List chapters = [];
  
  final List<Branch> branches = [
    Branch(name: "The First El Haram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "The First El Fardoos", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "A-One El Haram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "A-One Hadaye` El Ahram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "Trust El Haram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "Teachers Hadaye` El Ahram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
  ];

  @override
  void initState() {
    super.initState();
    connected = widget.connected;
    connection = widget.connection;
    currentStage = widget.currentStage;
  }

  Future<void> getChapters(String currentStageChapters) async {
    chapters = await SqlCenter().getChapters(currentStageChapters);
    setState(() {});
  }

  List<Widget> createCodesCards(List<String> codesToBeCards) {
    List<Widget> cards = [];
    for (String currentCode in codesToBeCards) {
      cards.add(CodeCard(code: currentCode, index: codesToBeCards.indexOf(currentCode) + 1));
    }
    return cards;
  }

  Future<void> submitCodes(List codesToSend) async {
    setState(() => codesloading = true);
    try {
      await SqlCenter().submitCodes(codesToSend, priceCodesController.text);
      await Export().exportToExcel(codesToSend, priceCodesController.text);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Center(child: Text(S.of(context).success, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold))),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
      setState(() => codes.clear());
    } finally {
      setState(() => codesloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: currentStage == "" ? _buildDashboard() : _buildStageView(),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: settingsMode != ""
          ? FloatingActionButton(
              backgroundColor: Colors.cyanAccent,
              onPressed: () async {
                setState(() {
                  settingsMode = "";
                  currentStage = "";
                });
              },
              child: const Icon(Icons.home, color: Color(0xFF0F2027), size: 30),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        children: [
          Image.asset("assets/images/logo.jpeg", width: 80),
          const SizedBox(height: 15),
          Text(
            "MR. Mohamed Kamal",
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            "Attendance Management System",
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.cyanAccent,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionCard(
              title: S.of(context).addStd,
              icon: Icons.person_add_alt_1_outlined,
              color: Colors.blueAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddStudentPage())),
            ),
            _buildActionCard(
              title: S.of(context).getStds,
              icon: Icons.cloud_download_outlined,
              color: Colors.greenAccent,
              isLoading: loading,
              onTap: _downloadStudents,
            ),
            _buildActionCard(
              title: S.of(context).createCodes,
              icon: Icons.qr_code_2_outlined,
              color: Colors.orangeAccent,
              onTap: _showCreateCodesDialog,
            ),
          ],
        ),
        const SizedBox(height: 40),
        const Divider(color: Colors.white10, thickness: 1, indent: 50, endIndent: 50),
        const SizedBox(height: 30),
        Text(
          S.of(context).selectStage,
          style: GoogleFonts.poppins(fontSize: 22, color: Colors.white70, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 20,
          alignment: WrapAlignment.center,
          children: [
            _buildStageCard(S.of(context).firstsec, "First Secondry", "First"),
            _buildStageCard(S.of(context).secondsec, "Second Secondry", "Second"),
            _buildStageCard(S.of(context).thirdsec, "Third Secondry", "Third"),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({required String title, required IconData icon, required Color color, required VoidCallback onTap, bool isLoading = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            isLoading 
              ? const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Icon(icon, size: 35, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageCard(String title, String stageName, String stageCode) {
    return InkWell(
      onTap: () async {
        await getChapters(stageName);
        setState(() {
          settingsMode = "session";
          currentStage = stageCode;
        });
      },
      child: Container(
        width: 200,
        height: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.cyanAccent.withOpacity(0.1), Colors.blueAccent.withOpacity(0.1)],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildStageView() {
    return Column(
      children: [
        ChaptersScreen(chapters: chapters),
        const SizedBox(height: 30),
        const StreamOnlineBuilder(),
      ],
    );
  }

  Future<void> _downloadStudents() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      List<String> branchNames = branches.map((e) => e.name).toList();
      String success = await SqlCenter().downloadAllStudents(branchNames);
      if (mounted) {
        if (success == '') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No students found')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Students downloaded successfully')));
        }
      }
    } finally {
      setState(() => loading = false);
    }
  }

  void _showCreateCodesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF203A43),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(S.of(context).createCodes, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: howManyCodesController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: _dialogInputDecoration(S.of(context).enterhowmanycodes, "50"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: priceCodesController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: _dialogInputDecoration(S.of(context).entercodesprice, "150"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.white60))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: const Color(0xFF0F2027)),
            onPressed: () async {
              if (howManyCodesController.text.isNotEmpty) {
                List<String> codesGenerated = await CreateCodes().createCodes(int.parse(howManyCodesController.text)) as List<String>;
                submitCodes(codesGenerated);
              }
            },
            child: Text(S.of(context).createCodes),
          ),
        ],
      ),
    );
  }

  InputDecoration _dialogInputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white24),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.cyanAccent)),
    );
  }
}

class StreamOnlineBuilder extends StatelessWidget {
  const StreamOnlineBuilder({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ConnectivityResult>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snapshot) {
        final result = snapshot.data;
        bool isOnline = result == ConnectivityResult.mobile || result == ConnectivityResult.wifi;

        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isOnline ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isOnline ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isOnline ? Icons.wifi : Icons.wifi_off, color: isOnline ? Colors.greenAccent : Colors.redAccent),
              const SizedBox(width: 10),
              Text(
                isOnline ? "Online" : "No Internet Connection",
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      },
    );
  }
}