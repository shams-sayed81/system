import 'package:attendants/classes/branch.dart';
import 'package:attendants/classes/sql_center.dart';
import 'package:attendants/classes/style.dart';
import 'package:attendants/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({Key? key}) : super(key: key);

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  String selectedState = "Center";
  bool loading = false;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController parentPhoneController = TextEditingController();
  
  String id = "";
  String stage = "";
  String selectedBranch = "";
  
  List<Branch> branches = [
    Branch(name: "The First El Haram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "The First El Fardoos", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "A-One El Haram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "A-One Hadaye` El Ahram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "Trust El Haram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
    Branch(name: "Teachers Hadaye` El Ahram", firsttime: "", secondtime: "", thirdtime: "", isFirst: "true", isSecond: "true", isThird: "true", capacity: "0"),
  ];

  List<DropdownMenuItem<String>> dropdownMenuItems = [];

  @override
  void initState() {
    super.initState();
    // Initialize stage and selectedBranch after context is available if needed, 
    // but here we can wait for build or use a post-frame callback.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (stage.isEmpty) {
      stage = S.of(context).selectStage;
    }
    if (selectedBranch.isEmpty) {
      selectedBranch = S.of(context).select;
    }
    _buildBranchDropDown();
  }

  void _buildBranchDropDown() {
    List<DropdownMenuItem<String>> items = [
      DropdownMenuItem(value: S.of(context).select, child: Text(S.of(context).selectBranch))
    ];

    for (Branch branch in branches) {
      bool shouldAdd = false;
      if (stage == "First Secondry") {
        if (branch.isFirst == "true") shouldAdd = true;
      } else if (stage == "Second Secondry") {
        if (branch.isSecond == "true") shouldAdd = true;
      } else if (stage == "Third Secondry") {
        if (branch.isThird == "true") shouldAdd = true;
      } else if (stage != S.of(context).selectStage) {
        shouldAdd = true;
      }

      if (shouldAdd) {
        items.add(
          DropdownMenuItem<String>(value: branch.name, child: Text(branch.name))
        );
      }
    }

    setState(() {
      dropdownMenuItems = items;
      // Reset selected branch if it's no longer in the list
      if (!items.any((item) => item.value == selectedBranch)) {
        selectedBranch = S.of(context).select;
      }
    });
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
      prefixIcon: Icon(icon, color: Colors.white70),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.cyanAccent, width: 2),
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Image.asset(
                    "assets/images/logo.jpeg",
                    width: 120,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  "Registration",
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "Fill in the details to add a new student",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Form Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Stage Selection
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            dropdownColor: const Color(0xFF203A43),
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 16),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.cyanAccent),
                            value: stage,
                            items: [
                              DropdownMenuItem<String>(value: S.of(context).selectStage, child: Text(S.of(context).selectStage)),
                              DropdownMenuItem<String>(value: "First Secondry", child: Text(S.of(context).firstsec)),
                              DropdownMenuItem<String>(value: "Second Secondry", child: Text(S.of(context).secondsec)),
                              DropdownMenuItem<String>(value: "Third Secondry", child: Text(S.of(context).thirdsec)),
                            ],
                            onChanged: (value) async {
                              if (value != null) {
                                setState(() {
                                  stage = value;
                                });
                                String nextId = await SqlCenter().getNextId(value);
                                setState(() {
                                  id = nextId;
                                });
                                _buildBranchDropDown();
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      TextField(
                        controller: nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _buildInputDecoration('Student Full Name', Icons.person_outline),
                      ),
                      const SizedBox(height: 20),
                      
                      TextField(
                        controller: phoneController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.phone,
                        decoration: _buildInputDecoration('Student Phone', Icons.phone_android_outlined),
                      ),
                      const SizedBox(height: 20),
                      
                      TextField(
                        controller: parentPhoneController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.phone,
                        decoration: _buildInputDecoration('Parent Phone', Icons.family_restroom_outlined),
                      ),
                      const SizedBox(height: 30),
                      
                      // Mode & Branch Selection
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFF203A43),
                                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                                  icon: const Icon(Icons.location_on_outlined, color: Colors.cyanAccent),
                                  value: selectedState,
                                  items: [
                                    const DropdownMenuItem<String>(value: "Center", child: Text("Center")),
                                    DropdownMenuItem<String>(value: "Online", child: Text(S.of(context).online)),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedState = value;
                                      });
                                      _buildBranchDropDown();
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          if (selectedState == "Center")
                            Expanded(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    isExpanded: true,
                                    dropdownColor: const Color(0xFF203A43),
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                                    icon: const Icon(Icons.business_outlined, color: Colors.cyanAccent),
                                    value: selectedBranch,
                                    items: dropdownMenuItems,
                                    onChanged: (value) {
                                      if (value != null && value != S.of(context).select) {
                                        setState(() {
                                          selectedBranch = value;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyanAccent,
                            foregroundColor: const Color(0xFF0F2027),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 8,
                            shadowColor: Colors.cyanAccent.withOpacity(0.5),
                          ),
                          onPressed: loading ? null : _handleRegistration,
                          child: loading
                              ? const CircularProgressIndicator(color: Color(0xFF0F2027))
                              : Text(
                                  S.of(context).createAcc,
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                if (id.isNotEmpty)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.cyanAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
                      ),
                      child: Text(
                        "Generated ID: $id",
                        style: GoogleFonts.poppins(
                          color: Colors.cyanAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegistration() async {
    if (nameController.text.isEmpty) {
      _showError(S.of(context).fill1name);
      return;
    }
    if (phoneController.text.isEmpty) {
      _showError(S.of(context).fillphone);
      return;
    }
    if (parentPhoneController.text.isEmpty) {
      _showError(S.of(context).fillpp);
      return;
    }
    if (stage == S.of(context).selectStage) {
      _showError(S.of(context).selectStage);
      return;
    }

    setState(() => loading = true);

    try {
      String message = await SqlCenter().check_register(phoneController.text, parentPhoneController.text);
      
      if (message == "Not Phisher") {
        String finalBranch = selectedState == "Online" ? "Online" : selectedBranch;
        if (finalBranch == S.of(context).select) {
           _showError("Please select a branch");
           setState(() => loading = false);
           return;
        }
        
        String result = await SqlCenter().register(
          nameController.text,
          phoneController.text,
          parentPhoneController.text,
          stage,
          finalBranch,
          selectedState,
        );
        
        _showSuccess(S.of(context).successRegisterSentence(result));
        _clearForm();
      } else {
        _showError(S.of(context).failedRegisterSentence(message));
      }
    } catch (e) {
      _showError("An error occurred: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  void _clearForm() {
    nameController.clear();
    phoneController.clear();
    parentPhoneController.clear();
    setState(() {
      stage = S.of(context).selectStage;
      selectedBranch = S.of(context).select;
      id = "";
    });
    _buildBranchDropDown();
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF203A43),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Error", style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text(message, style: GoogleFonts.poppins(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Colors.cyanAccent)),
          )
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF203A43),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Success", style: GoogleFonts.poppins(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
        content: Text(message, style: GoogleFonts.poppins(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Awesome", style: TextStyle(color: Colors.cyanAccent)),
          )
        ],
      ),
    );
  }
}