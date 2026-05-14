import 'dart:io';
import 'package:attendants/classes/control_database.dart';
import 'package:attendants/classes/export.dart';
import 'package:attendants/classes/session.dart';
import 'package:attendants/classes/sql_center.dart';
import 'package:attendants/classes/variables.dart';
import 'package:attendants/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class NewAttendanceScreen extends StatefulWidget {
  const NewAttendanceScreen({
    super.key,
    required this.session,
    required this.isworksession,
    required this.chpname,
  });

  final Session session;
  final bool isworksession;
  final String chpname;

  @override
  State<NewAttendanceScreen> createState() => _NewAttendanceScreenState();
}

class _NewAttendanceScreenState extends State<NewAttendanceScreen> {
  // State variables encapsulated within the State class
  Map searchResults = {};
  final TextEditingController searchallController = TextEditingController();
  final TextEditingController quizFullMarkController = TextEditingController(text: "10");
  String selectedBranch = "The First El Haram";
  String uploadStateText = "";
  bool showDropDown = true;
  bool loading = false;
  Map allStudents = {};
  Map expected = {};
  Map attended = {};
  Map online = {};
  int sentMessagesCount = 0;
  Map messages = {};
  late Session currentAttendantsSession;

  List<String> availableBranches = [
    'The First El Haram',
    'The First Hadeye` El Ahram',
    'A-One El Haram',
    'A-One Hadye` El Ahram',
    'Teachers Hadye2` El Ahram',
    'Trust El Haram',
  ];

  @override
  void initState() {
    super.initState();
    currentAttendantsSession = widget.session;
    _fetchBranches();
    
    if (widget.isworksession) {
      if (Variables().worksession.isNotEmpty) {
        Session session = Variables().worksession.getAt(0);
        showDropDown = false;
        currentAttendantsSession = session;
        selectedBranch = session.branch;
        
        _loadStateFromBoxes();
      }
    }
  }

  Future<void> _fetchBranches() async {
    try {
      final branches = await SqlCenter().getBranches();
      if (mounted) {
        setState(() {
          availableBranches = branches;
        });
      }
    } catch (e) {
      debugPrint("Error fetching branches: $e");
    }
  }

  void _loadStateFromBoxes() {
    for (Map student in Variables().expectedBox.values) {
      if (!currentAttendantsSession.attendants.contains(student['id'].toString())) {
        expected[student['id'].toString()] = student;
      }
    }
    for (Map student in Variables().attendedBox.values) {
      if (student['state'] == "Online") {
        online[student['id'].toString()] = student;
      } else {
        attended[student['id'].toString()] = student;
      }
    }
  }

  Future<void> removeFromAttendants(Map student) async {
    setState(() {
      String id = student['id'].toString();
      currentAttendantsSession.attendants.remove(id);
      online.remove(id);
      attended.remove(id);
      expected[id] = student;
    });
    
    await Control().deleteStudent(box: Variables().attendedBox, studentid: student['id'].toString());
    await Control().deleteStudent(box: Variables().homeworkBox, studentid: student['id'].toString());
    await Control().addStudent(box: Variables().expectedBox, student: student);
  }

  void search(String value) {
    setState(() {
      searchResults.clear();
      if (value.isEmpty) return;
      
      String query = value.toLowerCase();
      for (Map student in Variables().manuallyAddedBox.values) {
        String id = student['id'].toString();
        String phone = student['phone']?.toString() ?? "";
        String name = student['name']?.toString().toLowerCase() ?? "";
        String parentPhone = student['parentphone']?.toString() ?? "";
        
        if (id == value || phone == value || name.contains(query) || parentPhone == value) {
          searchResults[id] = student;
        }
      }
    });
  }

  Map searchAttendAtStart(String phone) {
    for (Map student in allStudents.values) {
      if (student['phone'] == phone) {
        return student;
      }
    }
    return {};
  }

  Future<void> start() async {
    setState(() => loading = true);
    
    try {
      var manuallyResponse = await SqlCenter().getStudentsManually(
        widget.session.stage,
        widget.chpname,
        widget.session.name,
        selectedBranch,
      );

      if (manuallyResponse == "Not Found") {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No Students in this specifications")));
        }
      } else {
        setState(() {
          allStudents = manuallyResponse['All'];
          showDropDown = false;
        });

        if (manuallyResponse['Attended'] != null) {
          for (Map studentData in manuallyResponse['Attended'].values) {
            Map targetStd = searchAttendAtStart(studentData['phone']);
            if (targetStd.isNotEmpty) {
              await Control().addStudent(box: Variables().attendedBox, student: targetStd);
              await Control().addStudent(box: Variables().homeworkBox, student: targetStd);
              setState(() {
                currentAttendantsSession.mark[targetStd['phone'].toString()] = studentData['mark'];
              });
              
              String id = targetStd['id'].toString();
              if (studentData['state'] == "Online") {
                online[id] = targetStd;
              } else {
                attended[id] = targetStd;
              }
            }
          }
        }

        for (Map student in allStudents.values) {
          await Control().addStudent(box: Variables().manuallyAddedBox, student: student);
          if (student['center'] == selectedBranch) {
            String id = student['id'].toString();
            setState(() {
              expected[id] = student;
            });
            await Control().addStudent(box: Variables().expectedBox, student: student);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> addToAttendants(Map student) async {
    String id = student['id'].toString();
    if (attended.containsKey(id) || online.containsKey(id)) return;

    setState(() {
      currentAttendantsSession.attendants.add(id);
      expected.remove(id);
      if (student['state'] == "Online") {
        online[id] = student;
      } else {
        attended[id] = student;
      }
    });
    
    await Control().addStudent(box: Variables().attendedBox, student: student);
    await Control().addStudent(box: Variables().homeworkBox, student: student);
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: loading,
      opacity: 0.5,
      progressIndicator: const CircularProgressIndicator(color: Colors.cyanAccent),
      child: Scaffold(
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
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatsRow(),
                        const SizedBox(height: 32),
                        _buildControlPanel(),
                        const SizedBox(height: 32),
                        _buildStudentTable(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: !showDropDown ? _buildHomeFAB() : null,
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.session.name,
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                widget.chpname,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.cyanAccent),
              ),
            ],
          ),
          if (showDropDown)
            _buildBranchDropdown()
          else
            _buildSessionActions(),
        ],
      ),
    );
  }

  Widget _buildBranchDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedBranch,
          dropdownColor: const Color(0xFF203A43),
          style: GoogleFonts.poppins(color: Colors.white),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.cyanAccent),
          items: availableBranches.map((branch) {
            return DropdownMenuItem(value: branch, child: Text(branch));
          }).toList(),
          onChanged: (value) async {
            if (value != null) {
              setState(() {
                selectedBranch = value;
                widget.session.branch = value;
              });
              await Control().insertWorksession(session: widget.session);
              await start();
            }
          },
        ),
      ),
    );
  }

  Widget _buildSessionActions() {
    return Row(
      children: [
        _buildActionButton(
          label: "Exit",
          color: Colors.redAccent,
          onPressed: _handleExit,
        ),
        const SizedBox(width: 12),
        _buildActionButton(
          label: "Submit",
          color: Colors.greenAccent,
          onPressed: _showUploadDialog,
        ),
      ],
    );
  }

  Widget _buildActionButton({required String label, required Color color, required VoidCallback onPressed}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard("Expected", expected.length.toString(), Colors.blueAccent),
        const SizedBox(width: 16),
        _buildStatCard("Attended", attended.length.toString(), Colors.greenAccent),
        const SizedBox(width: 16),
        _buildStatCard("Online", online.length.toString(), Colors.orangeAccent),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: GoogleFonts.poppins(fontSize: 14, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _buildSearchField(),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMarkField(),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: searchallController,
        style: GoogleFonts.poppins(color: Colors.white, fontSize: 18),
        decoration: InputDecoration(
          hintText: "Search Name, Phone or ID...",
          hintStyle: GoogleFonts.poppins(color: Colors.white30),
          prefixIcon: const Icon(Icons.search, color: Colors.cyanAccent),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
        onChanged: (value) => search(value),
        onSubmitted: (value) {
          if (searchResults.isNotEmpty) {
            addToAttendants(searchResults.values.first);
            searchallController.clear();
            setState(() => searchResults.clear());
          }
        },
      ),
    );
  }

  Widget _buildMarkField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: quizFullMarkController,
        keyboardType: TextInputType.number,
        style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          labelText: "Quiz Full Mark",
          labelStyle: GoogleFonts.poppins(color: Colors.cyanAccent, fontSize: 12),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildStudentTable() {
    final studentsToShow = searchallController.text.isEmpty ? expected.values.toList() : searchResults.values.toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.white.withOpacity(0.05)),
            dataRowHeight: 70,
            columns: [
              _buildDataColumn("Name"),
              _buildDataColumn("Phone"),
              _buildDataColumn("ID"),
              _buildDataColumn("Status"),
              _buildDataColumn("Quiz Mark"),
              _buildDataColumn("Actions"),
            ],
            rows: studentsToShow.map((student) => _buildDataRow(student)).toList(),
          ),
        ),
      ),
    );
  }

  DataColumn _buildDataColumn(String label) {
    return DataColumn(
      label: Text(label, style: GoogleFonts.poppins(color: Colors.cyanAccent, fontWeight: FontWeight.w600)),
    );
  }

  DataRow _buildDataRow(Map student) {
    String id = student['id'].toString();
    bool isAttended = Variables().attendedBox.containsKey(id);
    String phone = student['phone'].toString();
    String markStr = currentAttendantsSession.mark[phone] ?? "0";

    return DataRow(
      cells: [
        DataCell(Text(student['name'] ?? "", style: GoogleFonts.poppins(color: Colors.white, fontSize: 15))),
        DataCell(Text(phone, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14))),
        DataCell(Text(id, style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13))),
        DataCell(
          Icon(
            isAttended ? Icons.check_circle : Icons.cancel,
            color: isAttended ? Colors.greenAccent : Colors.white24,
            size: 20,
          ),
        ),
        DataCell(
          SizedBox(
            width: 80,
            child: TextField(
              controller: TextEditingController(text: markStr.split('/').first),
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.white10),
                ),
              ),
              onSubmitted: (value) async {
                setState(() {
                  currentAttendantsSession.mark[phone] = "$value/${quizFullMarkController.text}";
                });
                await Control().insertWorksession(session: currentAttendantsSession);
              },
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.home_work_rounded,
                  color: Variables().homeworkBox.containsKey(id) ? Colors.greenAccent : Colors.redAccent.withOpacity(0.5),
                  size: 22,
                ),
                onPressed: () async {
                  await Control().homeworkmanagment(student: student);
                  setState(() {});
                },
              ),
              IconButton(
                icon: Icon(
                  isAttended ? Icons.person_remove_rounded : Icons.person_add_rounded,
                  color: isAttended ? Colors.redAccent : Colors.cyanAccent,
                  size: 22,
                ),
                onPressed: () => isAttended ? removeFromAttendants(student) : addToAttendants(student),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHomeFAB() {
    return FloatingActionButton(
      backgroundColor: Colors.cyanAccent,
      onPressed: () => Navigator.pop(context),
      child: const Icon(Icons.home, color: Color(0xFF0F2027)),
    );
  }

  Future<void> _handleExit() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF203A43),
        title: Text("Exit Session?", style: GoogleFonts.poppins(color: Colors.white)),
        content: Text("Are you sure you want to exit without uploading?", style: GoogleFonts.poppins(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Exit", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _clearLocalState();
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _clearLocalState() async {
    await Control().deleteAll(box: Variables().worksession);
    await Control().deleteAll(box: Variables().attendedBox);
    await Control().deleteAll(box: Variables().blockedBox);
    await Control().deleteAll(box: Variables().blockedFromAttend);
    await Control().deleteAll(box: Variables().expectedBox);
    await Control().deleteAll(box: Variables().manuallyAddedBox);
    await Variables().worksession.clear();
  }

  void _showUploadDialog() async {
    String success = await Export().exportAttendants2(session: widget.session);
    if (success != "success") {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to export attendants")));
      }
      return;
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: const Color(0xFF203A43),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text("Upload to Server", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (uploadStateText.isNotEmpty) ...[
                  Text(uploadStateText, style: GoogleFonts.poppins(color: Colors.cyanAccent)),
                  const SizedBox(height: 16),
                  if (uploadStateText != "Done") const LinearProgressIndicator(color: Colors.cyanAccent),
                ],
                const SizedBox(height: 24),
                if (uploadStateText == "")
                  ElevatedButton(
                    onPressed: () => _performUpload(setDialogState),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
                    child: const Text("Start Upload"),
                  ),
                if (uploadStateText == "Done") ...[
                  const Icon(Icons.check_circle, color: Colors.greenAccent, size: 48),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Continue Session")),
                      ElevatedButton(
                        onPressed: () async {
                          await _clearLocalState();
                          if (mounted) {
                            Navigator.pop(context); // Close dialog
                            Navigator.pop(context); // Back to Home
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                        child: const Text("Close Session"),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
  }

  Future<void> _performUpload(StateSetter setDialogState) async {
    setDialogState(() => uploadStateText = "Uploading Attendance...");
    try {
      await SqlCenter().addToAttendants2(
        Variables().attendedBox.values.toList(),
        widget.session.name,
        widget.session.chpname,
        widget.session.stage,
        widget.session.branch,
      );
      
      setDialogState(() => uploadStateText = "Uploading Marks...");
      await SqlCenter().addMarks2(
        widget.session.name,
        widget.session.chpname,
        widget.session.stage,
        currentAttendantsSession.mark,
      );
      
      setDialogState(() => uploadStateText = "Done");
    } catch (e) {
      setDialogState(() => uploadStateText = "Error: $e");
    }
  }
}