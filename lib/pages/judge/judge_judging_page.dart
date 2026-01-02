import 'package:flutter/material.dart';

class JudgeJudgingPage extends StatefulWidget {
  const JudgeJudgingPage({super.key});

  @override
  State<JudgeJudgingPage> createState() => _JudgeJudgingPageState();
}

class _JudgeJudgingPageState extends State<JudgeJudgingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Projects to Review',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    'Reviewed: 0/3',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Projects List (Empty - no mock data)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Empty state - projects will be loaded from MongoDB
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
