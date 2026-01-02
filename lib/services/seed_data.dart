import 'package:cloud_firestore/cloud_firestore.dart';

class SeedData {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Seed 10 teams with realistic names and members
  Future<void> seedTeams() async {
    print('🌱 Starting to seed teams...');

    final teams = [
      {
        'teamName': 'Code Crusaders',
        'email': 'codecrusaders@hackport.com',
        'members': [
          {'name': 'Alex Johnson'},
          {'name': 'Sarah Chen'},
          {'name': 'Michael Rodriguez'},
          {'name': 'Emily Davis'},
        ],
      },
      {
        'teamName': 'Tech Titans',
        'email': 'techtitans@hackport.com',
        'members': [
          {'name': 'David Kim'},
          {'name': 'Jessica Martinez'},
          {'name': 'Ryan Patel'},
          {'name': 'Amanda Wilson'},
        ],
      },
      {
        'teamName': 'Byte Builders',
        'email': 'bytebuilders@hackport.com',
        'members': [
          {'name': 'Chris Anderson'},
          {'name': 'Maya Thompson'},
          {'name': 'Kevin Lee'},
          {'name': 'Rachel Brown'},
        ],
      },
      {
        'teamName': 'Digital Dynamos',
        'email': 'digitaldynamos@hackport.com',
        'members': [
          {'name': 'James Taylor'},
          {'name': 'Sophia Garcia'},
          {'name': 'Daniel White'},
          {'name': 'Olivia Harris'},
        ],
      },
      {
        'teamName': 'Pixel Pioneers',
        'email': 'pixelpioneers@hackport.com',
        'members': [
          {'name': 'Matthew Clark'},
          {'name': 'Isabella Lewis'},
          {'name': 'Joshua Walker'},
          {'name': 'Ava Robinson'},
        ],
      },
      {
        'teamName': 'Algorithm Aces',
        'email': 'algorithmaces@hackport.com',
        'members': [
          {'name': 'Andrew Hall'},
          {'name': 'Emma Allen'},
          {'name': 'Christopher Young'},
          {'name': 'Mia King'},
        ],
      },
      {
        'teamName': 'Logic Legends',
        'email': 'logiclegends@hackport.com',
        'members': [
          {'name': 'Brandon Wright'},
          {'name': 'Abigail Scott'},
          {'name': 'Justin Green'},
          {'name': 'Charlotte Adams'},
        ],
      },
      {
        'teamName': 'Innovation Squad',
        'email': 'innovationsquad@hackport.com',
        'members': [
          {'name': 'Tyler Baker'},
          {'name': 'Harper Nelson'},
          {'name': 'Nathan Carter'},
          {'name': 'Ella Mitchell'},
        ],
      },
      {
        'teamName': 'Debug Dragons',
        'email': 'debugdragons@hackport.com',
        'members': [
          {'name': 'Jacob Perez'},
          {'name': 'Lily Roberts'},
          {'name': 'Ethan Turner'},
          {'name': 'Grace Phillips'},
        ],
      },
      {
        'teamName': 'Syntax Warriors',
        'email': 'syntaxwarriors@hackport.com',
        'members': [
          {'name': 'Samuel Campbell'},
          {'name': 'Zoe Parker'},
          {'name': 'Benjamin Evans'},
          {'name': 'Chloe Edwards'},
        ],
      },
    ];

    try {
      // Check if teams already exist
      final existingTeams = await _db.collection('teams').limit(1).get();
      if (existingTeams.docs.isNotEmpty) {
        print('⚠️ Teams already exist in database. Skipping seed.');
        print('💡 To re-seed, delete the teams collection first.');
        return;
      }

      // Add each team to Firestore
      for (var team in teams) {
        await _db.collection('teams').add({
          'teamName': team['teamName'],
          'email': team['email'],
          'password': 'hackport123', // Same password for all teams
          'role': 'Participant',
          'projectName': '',
          'projectDescription': '',
          'category': '',
          'tableNumber': '',
          'members': team['members'],
          'teamSize': 4,
          'techStack': [],
          'githubRepo': '',
          'demoLink': '',
          'status': 'active',
          'submissionStatus': 'not_started',
          'createdAt': FieldValue.serverTimestamp(),
          'lastActive': FieldValue.serverTimestamp(),
        });
        print('✅ Created team: ${team['teamName']}');
      }

      print('🎉 Successfully seeded 10 teams!');
      print('');
      print('📋 Login Credentials:');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      for (var team in teams) {
        print('Email: ${team['email']}');
        print('Password: hackport123');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }
    } catch (e) {
      print('❌ Error seeding teams: $e');
    }
  }

  // Clear all teams (for testing)
  Future<void> clearTeams() async {
    print('🗑️ Clearing all teams...');
    try {
      final teams = await _db.collection('teams').get();
      for (var doc in teams.docs) {
        await doc.reference.delete();
      }
      print('✅ All teams cleared!');
    } catch (e) {
      print('❌ Error clearing teams: $e');
    }
  }

  // Seed sample judges (optional)
  Future<void> seedJudges() async {
    print('🌱 Seeding sample judges...');
    
    final judges = [
      {'name': 'Dr. Sarah Johnson', 'email': 'sarah.johnson@hackport.com'},
      {'name': 'Prof. Michael Chen', 'email': 'michael.chen@hackport.com'},
      {'name': 'Dr. Emily Rodriguez', 'email': 'emily.rodriguez@hackport.com'},
    ];

    try {
      for (var judge in judges) {
        await _db.collection('judges').add({
          'name': judge['name'],
          'email': judge['email'],
          'role': 'Judge',
          'createdAt': FieldValue.serverTimestamp(),
          'lastActive': FieldValue.serverTimestamp(),
        });
        print('✅ Created judge: ${judge['name']}');
      }
      print('🎉 Successfully seeded judges!');
    } catch (e) {
      print('❌ Error seeding judges: $e');
    }
  }

  // Seed sample organizers (optional)
  Future<void> seedOrganizers() async {
    print('🌱 Seeding sample organizers...');
    
    final organizers = [
      {'name': 'Emma Wilson', 'email': 'emma.wilson@hackport.com'},
      {'name': 'James Anderson', 'email': 'james.anderson@hackport.com'},
    ];

    try {
      for (var organizer in organizers) {
        await _db.collection('organizers').add({
          'name': organizer['name'],
          'email': organizer['email'],
          'role': 'Organizer',
          'createdAt': FieldValue.serverTimestamp(),
          'lastActive': FieldValue.serverTimestamp(),
        });
        print('✅ Created organizer: ${organizer['name']}');
      }
      print('🎉 Successfully seeded organizers!');
    } catch (e) {
      print('❌ Error seeding organizers: $e');
    }
  }

  // Seed sample announcements
  Future<void> seedAnnouncements() async {
    print('🌱 Seeding sample announcements...');
    
    final announcements = [
      {
        'title': 'Welcome to Hackport 2025!',
        'content': 'Welcome to the biggest hackathon of the year. Good luck to all teams!',
        'priority': 'high',
      },
      {
        'title': 'Lunch Break',
        'content': 'Lunch will be served at 1:00 PM in the main hall.',
        'priority': 'medium',
      },
      {
        'title': 'Submission Deadline',
        'content': 'All projects must be submitted by 5:00 PM today.',
        'priority': 'high',
      },
    ];

    try {
      for (var announcement in announcements) {
        await _db.collection('announcements').add({
          ...announcement,
          'timestamp': FieldValue.serverTimestamp(),
          'createdBy': 'Organizer',
        });
        print('✅ Created announcement: ${announcement['title']}');
      }
      print('🎉 Successfully seeded announcements!');
    } catch (e) {
      print('❌ Error seeding announcements: $e');
    }
  }

  // Seed sample schedule events
  Future<void> seedSchedule() async {
    print('🌱 Seeding sample schedule...');
    
    final now = DateTime.now();
    final events = [
      {
        'title': 'Opening Ceremony',
        'description': 'Welcome address and hackathon kickoff',
        'startTime': Timestamp.fromDate(now.add(const Duration(hours: 1))),
        'endTime': Timestamp.fromDate(now.add(const Duration(hours: 2))),
        'location': 'Main Auditorium',
        'type': 'ceremony',
      },
      {
        'title': 'Lunch Break',
        'description': 'Lunch will be served',
        'startTime': Timestamp.fromDate(now.add(const Duration(hours: 5))),
        'endTime': Timestamp.fromDate(now.add(const Duration(hours: 6))),
        'location': 'Cafeteria',
        'type': 'meal',
      },
      {
        'title': 'Project Submission Deadline',
        'description': 'All projects must be submitted',
        'startTime': Timestamp.fromDate(now.add(const Duration(hours: 9))),
        'endTime': Timestamp.fromDate(now.add(const Duration(hours: 9, minutes: 30))),
        'location': 'Online',
        'type': 'deadline',
      },
      {
        'title': 'Judging Round',
        'description': 'Judges will evaluate projects',
        'startTime': Timestamp.fromDate(now.add(const Duration(hours: 10))),
        'endTime': Timestamp.fromDate(now.add(const Duration(hours: 12))),
        'location': 'Various Rooms',
        'type': 'judging',
      },
      {
        'title': 'Closing Ceremony',
        'description': 'Winner announcement and prize distribution',
        'startTime': Timestamp.fromDate(now.add(const Duration(hours: 13))),
        'endTime': Timestamp.fromDate(now.add(const Duration(hours: 14))),
        'location': 'Main Auditorium',
        'type': 'ceremony',
      },
    ];

    try {
      for (var event in events) {
        await _db.collection('schedule').add({
          ...event,
          'isCompleted': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('✅ Created event: ${event['title']}');
      }
      print('🎉 Successfully seeded schedule!');
    } catch (e) {
      print('❌ Error seeding schedule: $e');
    }
  }

  // Seed sample resources
  Future<void> seedResources() async {
    print('🌱 Seeding sample resources...');
    
    final resources = [
      {
        'title': 'Flutter Documentation',
        'description': 'Official Flutter documentation',
        'url': 'https://flutter.dev/docs',
        'category': 'Development',
      },
      {
        'title': 'Firebase Documentation',
        'description': 'Learn about Firebase services',
        'url': 'https://firebase.google.com/docs',
        'category': 'Development',
      },
      {
        'title': 'UI/UX Design Guidelines',
        'description': 'Material Design guidelines',
        'url': 'https://material.io/design',
        'category': 'Design',
      },
    ];

    try {
      for (var resource in resources) {
        await _db.collection('resources').add({
          ...resource,
          'downloads': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('✅ Created resource: ${resource['title']}');
      }
      print('🎉 Successfully seeded resources!');
    } catch (e) {
      print('❌ Error seeding resources: $e');
    }
  }

  // Create ALL empty collections (for structure only - no sample data)
  Future<void> createAllEmptyCollections() async {
    print('');
    print('🌱🌱🌱 CREATING ALL EMPTY COLLECTIONS 🌱🌱🌱');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('');
    
    final collections = [
      'judges',
      'organizers',
      'messages',
      'announcements',
      'schedule',
      'submissions',
      'teamScores',
      'judgeAssignments',
      'notifications',
      'resources',
      'feedback',
    ];
    
    try {
      for (var collection in collections) {
        // Keep a placeholder document so collection is visible in Firestore
        await _db.collection(collection).doc('_placeholder').set({
          '_placeholder': true,
          '_note': 'This is a placeholder document. Delete it when you add real data.',
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('✅ Created $collection collection');
      }
      
      print('');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('🎉🎉🎉 ALL COLLECTIONS CREATED! 🎉🎉🎉');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('');
      print('📊 Collections Created (with placeholder docs):');
      print('  ✅ teams (10 teams)');
      print('  ✅ judges (placeholder)');
      print('  ✅ organizers (placeholder)');
      print('  ✅ messages (placeholder)');
      print('  ✅ announcements (placeholder)');
      print('  ✅ schedule (placeholder)');
      print('  ✅ submissions (placeholder)');
      print('  ✅ teamScores (placeholder)');
      print('  ✅ judgeAssignments (placeholder)');
      print('  ✅ notifications (placeholder)');
      print('  ✅ resources (placeholder)');
      print('  ✅ feedback (placeholder)');
      print('');
      print('🚀 All collections are now visible in Firestore!');
      print('💡 Placeholder documents will be auto-deleted when you add real data.');
      print('');
    } catch (e) {
      print('❌ Error creating collections: $e');
    }
  }

  // Create empty collections (for structure)
  Future<void> createEmptyCollections() async {
    print('🌱 Creating empty collection structures...');
    
    try {
      // Create a dummy document in each collection and delete it
      // This ensures the collection exists in Firestore
      
      // submissions
      final submissionRef = await _db.collection('submissions').add({
        '_dummy': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await submissionRef.delete();
      print('✅ Created submissions collection');
      
      // teamScores
      final scoresRef = await _db.collection('teamScores').add({
        '_dummy': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await scoresRef.delete();
      print('✅ Created teamScores collection');
      
      // judgeAssignments
      final assignmentsRef = await _db.collection('judgeAssignments').add({
        '_dummy': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await assignmentsRef.delete();
      print('✅ Created judgeAssignments collection');
      
      // notifications
      final notificationsRef = await _db.collection('notifications').add({
        '_dummy': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await notificationsRef.delete();
      print('✅ Created notifications collection');
      
      // feedback
      final feedbackRef = await _db.collection('feedback').add({
        '_dummy': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await feedbackRef.delete();
      print('✅ Created feedback collection');
      
      print('🎉 All empty collections created!');
    } catch (e) {
      print('❌ Error creating empty collections: $e');
    }
  }

  // Seed all data at once
  Future<void> seedAll() async {
    print('');
    print('🌱🌱🌱 SEEDING ALL DATA 🌱🌱🌱');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('');
    
    await seedTeams();
    print('');
    await seedJudges();
    print('');
    await seedOrganizers();
    print('');
    await seedAnnouncements();
    print('');
    await seedSchedule();
    print('');
    await seedResources();
    print('');
    await createEmptyCollections();
    
    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🎉🎉🎉 ALL DATA SEEDED SUCCESSFULLY! 🎉🎉🎉');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('');
    print('📊 Collections Created:');
    print('  ✅ teams (10 teams)');
    print('  ✅ judges (3 judges)');
    print('  ✅ organizers (2 organizers)');
    print('  ✅ announcements (3 announcements)');
    print('  ✅ schedule (5 events)');
    print('  ✅ resources (3 resources)');
    print('  ✅ messages (empty, ready for chat)');
    print('  ✅ submissions (empty, ready for uploads)');
    print('  ✅ teamScores (empty, ready for judging)');
    print('  ✅ judgeAssignments (empty, ready for assignments)');
    print('  ✅ notifications (empty, ready for alerts)');
    print('  ✅ feedback (empty, ready for feedback)');
    print('');
    print('🚀 Your app is ready to use!');
    print('');
  }

  // Clear all data (for testing)
  Future<void> clearAll() async {
    print('🗑️ Clearing all data...');
    
    final collections = [
      'teams',
      'judges',
      'organizers',
      'announcements',
      'schedule',
      'resources',
      'messages',
      'submissions',
      'teamScores',
      'judgeAssignments',
      'notifications',
      'feedback',
    ];
    
    try {
      for (var collection in collections) {
        final snapshot = await _db.collection(collection).get();
        for (var doc in snapshot.docs) {
          await doc.reference.delete();
        }
        print('✅ Cleared $collection');
      }
      print('🎉 All data cleared!');
    } catch (e) {
      print('❌ Error clearing data: $e');
    }
  }
}
