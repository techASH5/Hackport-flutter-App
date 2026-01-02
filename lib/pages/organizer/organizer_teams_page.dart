import 'package:flutter/material.dart';

class OrganizerTeamsPage extends StatefulWidget {
  const OrganizerTeamsPage({super.key});

  @override
  State<OrganizerTeamsPage> createState() => _OrganizerTeamsPageState();
}

class _OrganizerTeamsPageState extends State<OrganizerTeamsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                'Teams and Participants',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            // Teams List (Empty - no mock data)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Empty state - teams will be loaded from MongoDB
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
