import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import 'participant_home_page.dart';
import 'participant_schedule_page.dart';
import 'participant_submissions_page.dart';
import 'participant_chat_page.dart';

class ParticipantDashboard extends StatefulWidget {
  final Map<String, dynamic>? teamData;
  
  const ParticipantDashboard({super.key, this.teamData});

  @override
  State<ParticipantDashboard> createState() => _ParticipantDashboardState();
}

class _ParticipantDashboardState extends State<ParticipantDashboard> {
  int _currentIndex = 0;

  List<Widget> get _pages => [
    ParticipantHomePage(
      teamData: widget.teamData,
      onNavigate: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
    ),
    const ParticipantSchedulePage(),
    ParticipantSubmissionsPage(teamData: widget.teamData),
    ParticipantChatPage(teamData: widget.teamData),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appBarColor = isDark ? const Color(0xFF0A1929) : const Color(0xFF000000);
    final navBarColor = isDark ? const Color(0xFF132F4C) : Colors.white;
    final navBarTextColor = isDark ? Colors.white : Colors.black;
    
    return Scaffold(
      backgroundColor: appBarColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'PARTICIPANT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: Theme.of(context).brightness == Brightness.dark 
                ? const Color(0xFF132F4C) 
                : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 50),
            onSelected: (value) {
              if (value == 'signout') {
                // Navigate back to login page
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
            itemBuilder: (BuildContext context) {
              final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
              final isDark = Theme.of(context).brightness == Brightness.dark;
              
              return [
                PopupMenuItem<String>(
                  enabled: false,
                  child: StatefulBuilder(
                    builder: (context, setState) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.dark_mode_outlined, 
                              color: isDark ? Colors.white : Colors.black, 
                              size: 20
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Dark Mode',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: themeProvider.isDarkMode,
                          onChanged: (value) {
                            themeProvider.toggleTheme();
                            setState(() {});
                          },
                          activeColor: Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'signout',
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout, 
                        color: isDark ? Colors.white : Colors.black, 
                        size: 20
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBarColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: navBarColor,
          selectedItemColor: navBarTextColor,
          unselectedItemColor: isDark ? Colors.grey[400] : Colors.grey,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.event_note_outlined),
              activeIcon: Icon(Icons.event_note_rounded),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.description_outlined),
              activeIcon: Icon(Icons.description_rounded),
              label: 'Submissions',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.forum_outlined),
              activeIcon: Icon(Icons.forum_rounded),
              label: 'Chat',
            ),
          ],
        ),
      ),
    );
  }
}
