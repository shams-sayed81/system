import 'package:attendants/classes/session.dart';
import 'new_attendance_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key, required this.sessions, required this.chpname});
  final List sessions;
  final String chpname;

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          '${widget.chpname} Sessions',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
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
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: GridView.builder(
              padding: const EdgeInsets.only(top: 20, bottom: 40),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: (MediaQuery.of(context).size.width / 350).toInt().clamp(1, 4),
                crossAxisSpacing: 25,
                mainAxisSpacing: 25,
                childAspectRatio: 1.3,
              ),
              itemCount: widget.sessions.length,
              itemBuilder: (context, index) {
                final sessionData = widget.sessions[index];
                return _buildSessionCard(sessionData);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSessionCard(Map sessionData) {
    return InkWell(
      onTap: () => _navigateToAttendance(sessionData),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          image: DecorationImage(
            image: NetworkImage(sessionData['image'] ?? 'https://via.placeholder.com/400x300?text=Session'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.5),
              BlendMode.darken,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.9),
                ],
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sessionData['name'] ?? 'Unnamed Session',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 14, color: Colors.cyanAccent.withOpacity(0.8)),
                    const SizedBox(width: 6),
                    Text(
                      "Start Session",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.cyanAccent.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToAttendance(Map sessionData) {
    Session session = Session(
      sessionId: sessionData['id'].toString(),
      weekday: "",
      stage: sessionData['chpstage'] ?? "",
      branch: "",
      attendants: [],
      name: sessionData['name'] ?? "",
      mark: {},
      time: "",
      isscientific: "",
      chpname: widget.chpname,
    );
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewAttendanceScreen(
          chpname: widget.chpname,
          session: session,
          isworksession: false,
        ),
      ),
    );
  }
}