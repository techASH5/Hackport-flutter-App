import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== USER MANAGEMENT ====================
  
  // Add user to role-specific collection
  Future<void> addUser(String name, String email, String role) async {
    try {
      String collectionName;
      
      // Determine collection based on role
      if (role == 'Participant') {
        // Participants are now teams, handle separately
        print('⚠️ Use addTeam() for participants');
        return;
      } else if (role == 'Judge') {
        collectionName = 'judges';
      } else if (role == 'Organizer') {
        collectionName = 'organizers';
      } else {
        collectionName = 'users'; // fallback
      }
      
      await _db.collection(collectionName).add({
        'name': name,
        'email': email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
      });
      print('✅ $role added to $collectionName collection!');
    } catch (e) {
      print('❌ Error adding user: $e');
    }
  }

  // Get judges
  Stream<QuerySnapshot> getJudges() {
    return _db.collection('judges').snapshots();
  }

  // Get organizers
  Stream<QuerySnapshot> getOrganizers() {
    return _db.collection('organizers').snapshots();
  }

  // Check if user exists by email in a specific collection
  Future<bool> userExistsByEmail(String email, String role) async {
    try {
      String collectionName;
      if (role == 'Judge') {
        collectionName = 'judges';
      } else if (role == 'Organizer') {
        collectionName = 'organizers';
      } else {
        return false;
      }
      
      final querySnapshot = await _db
          .collection(collectionName)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Error checking user existence: $e');
      return false;
    }
  }

  // ==================== TEAM MANAGEMENT ====================
  
  // Add/Register a new team
  Future<String?> addTeam({
    required String teamName,
    required String email,
    required List<Map<String, String>> members,
    String? projectName,
    String? projectDescription,
  }) async {
    try {
      final docRef = await _db.collection('teams').add({
        'teamName': teamName,
        'email': email,
        'role': 'Participant',
        'projectName': projectName ?? '',
        'projectDescription': projectDescription ?? '',
        'category': '',
        'tableNumber': '',
        'members': members,
        'teamSize': members.length,
        'techStack': [],
        'githubRepo': '',
        'demoLink': '',
        'status': 'active',
        'submissionStatus': 'not_started',
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
      });
      print('✅ Team created: $teamName');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating team: $e');
      return null;
    }
  }

  // Get all teams
  Stream<QuerySnapshot> getTeams() {
    return _db.collection('teams').snapshots();
  }

  // Get team by ID
  Future<DocumentSnapshot> getTeamById(String teamId) {
    return _db.collection('teams').doc(teamId).get();
  }

  // Get team by email (for login authentication)
  Future<Map<String, dynamic>?> getTeamByEmail(String email) async {
    try {
      final querySnapshot = await _db
          .collection('teams')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.data();
      }
      return null;
    } catch (e) {
      print('❌ Error getting team by email: $e');
      return null;
    }
  }

  // Update team information
  Future<void> updateTeam(String teamId, Map<String, dynamic> data) async {
    try {
      await _db.collection('teams').doc(teamId).update(data);
      print('✅ Team updated');
    } catch (e) {
      print('❌ Error updating team: $e');
    }
  }

  // ==================== SUBMISSIONS ====================

  // Add submission
  Future<String?> addSubmission(Map<String, dynamic> submissionData) async {
    try {
      final docRef = await _db.collection('submissions').add(submissionData);
      print('✅ Submission added successfully!');
      return docRef.id;
    } catch (e) {
      print('❌ Error adding submission: $e');
      return null;
    }
  }

  // Get all submissions
  Stream<QuerySnapshot> getSubmissions() {
    return _db.collection('submissions').snapshots();
  }

  // Get submission by team ID (real-time stream)
  Stream<QuerySnapshot> getSubmissionsByTeamId(String teamId) {
    return _db
        .collection('submissions')
        .where('teamId', isEqualTo: teamId)
        .snapshots();
  }

  // ==================== FILES ====================

  // Add file metadata to files collection
  Future<void> addFile({
    required String submissionId,
    required String teamId,
    required String fileName,
    required String fileUrl,
    required int fileSize,
    required String fileType,
  }) async {
    try {
      await _db.collection('files').add({
        'submissionId': submissionId,
        'teamId': teamId,
        'fileName': fileName,
        'fileUrl': fileUrl,
        'fileSize': fileSize,
        'fileType': fileType,
        'uploadedAt': FieldValue.serverTimestamp(),
      });
      print('✅ File metadata added to files collection!');
    } catch (e) {
      print('❌ Error adding file: $e');
    }
  }

  // Get files by submission ID
  Stream<QuerySnapshot> getFilesBySubmissionId(String submissionId) {
    return _db
        .collection('files')
        .where('submissionId', isEqualTo: submissionId)
        .snapshots();
  }

  // Get files by team ID
  Stream<QuerySnapshot> getFilesByTeamId(String teamId) {
    return _db
        .collection('files')
        .where('teamId', isEqualTo: teamId)
        .snapshots();
  }

  // Add announcement
  Future<void> addAnnouncement(Map<String, dynamic> announcementData) async {
    try {
      await _db.collection('announcements').add(announcementData);
      print('✅ Announcement added successfully!');
    } catch (e) {
      print('❌ Error adding announcement: $e');
    }
  }

  // Get all announcements
  Stream<QuerySnapshot> getAnnouncements() {
    return _db
        .collection('announcements')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // ==================== MESSAGES ====================
  
  // Send message to specific chat room
  Future<void> sendMessage({
    required String chatRoom, // 'organizer-participant', 'organizer-organizer', 'organizer-judge'
    required String senderName,
    required String senderRole,
    required String message,
  }) async {
    try {
      await _db.collection('messages').add({
        'chatRoom': chatRoom,
        'senderName': senderName,
        'senderRole': senderRole,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Message sent to $chatRoom!');
    } catch (e) {
      print('❌ Error sending message: $e');
    }
  }

  // Get messages from specific chat room
  Stream<QuerySnapshot> getMessages(String chatRoom) {
    return _db
        .collection('messages')
        .where('chatRoom', isEqualTo: chatRoom)
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // Get all messages (for admin view)
  Stream<QuerySnapshot> getAllMessages() {
    return _db
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // ==================== JUDGE SCORING ====================
  
  // Add team score by judge
  Future<void> addTeamScore({
    required String teamId,
    required String teamName,
    required String judgeName,
    required String judgeId,
    required int technicalExcellence,
    required int innovation,
    required int presentation,
    required String remarks,
  }) async {
    try {
      int totalScore = technicalExcellence + innovation + presentation;
      
      await _db.collection('teamScores').add({
        'teamId': teamId,
        'teamName': teamName,
        'judgeName': judgeName,
        'judgeId': judgeId,
        'categoryScores': {
          'technicalExcellence': technicalExcellence,
          'innovation': innovation,
          'presentation': presentation,
        },
        'totalScore': totalScore,
        'remarks': remarks,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Score added for team: $teamName');
    } catch (e) {
      print('❌ Error adding score: $e');
    }
  }

  // Get all team scores
  Stream<QuerySnapshot> getTeamScores() {
    return _db
        .collection('teamScores')
        .orderBy('totalScore', descending: true)
        .snapshots();
  }

  // Get scores for a specific team
  Stream<QuerySnapshot> getTeamScoresByTeamId(String teamId) {
    return _db
        .collection('teamScores')
        .where('teamId', isEqualTo: teamId)
        .snapshots();
  }

  // Get scores by a specific judge
  Stream<QuerySnapshot> getScoresByJudge(String judgeId) {
    return _db
        .collection('teamScores')
        .where('judgeId', isEqualTo: judgeId)
        .snapshots();
  }

  // ==================== SCHEDULE ====================
  
  // Add schedule event
  Future<void> addScheduleEvent({
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
    required String location,
    String type = 'event',
  }) async {
    try {
      await _db.collection('schedule').add({
        'title': title,
        'description': description,
        'startTime': Timestamp.fromDate(startTime),
        'endTime': Timestamp.fromDate(endTime),
        'location': location,
        'type': type,
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Schedule event added!');
    } catch (e) {
      print('❌ Error adding schedule event: $e');
    }
  }

  // Get all schedule events
  Stream<QuerySnapshot> getSchedule() {
    return _db
        .collection('schedule')
        .orderBy('startTime', descending: false)
        .snapshots();
  }

  // Update schedule event
  Future<void> updateScheduleEvent(String eventId, Map<String, dynamic> data) async {
    try {
      await _db.collection('schedule').doc(eventId).update(data);
      print('✅ Schedule event updated!');
    } catch (e) {
      print('❌ Error updating schedule event: $e');
    }
  }

  // ==================== JUDGE ASSIGNMENTS ====================
  
  // Assign judge to teams
  Future<void> assignJudgeToTeams({
    required String judgeId,
    required String judgeName,
    required List<String> teamIds,
  }) async {
    try {
      await _db.collection('judgeAssignments').add({
        'judgeId': judgeId,
        'judgeName': judgeName,
        'assignedTeamIds': teamIds,
        'totalAssigned': teamIds.length,
        'totalEvaluated': 0,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Judge assigned to teams!');
    } catch (e) {
      print('❌ Error assigning judge: $e');
    }
  }

  // Get judge assignments
  Stream<QuerySnapshot> getJudgeAssignments() {
    return _db.collection('judgeAssignments').snapshots();
  }

  // Get assignments for specific judge
  Future<List<String>> getAssignedTeams(String judgeId) async {
    try {
      final querySnapshot = await _db
          .collection('judgeAssignments')
          .where('judgeId', isEqualTo: judgeId)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        return List<String>.from(data['assignedTeamIds'] ?? []);
      }
      return [];
    } catch (e) {
      print('❌ Error getting assigned teams: $e');
      return [];
    }
  }

  // Update judge assignment progress
  Future<void> updateJudgeProgress(String assignmentId, int evaluatedCount) async {
    try {
      await _db.collection('judgeAssignments').doc(assignmentId).update({
        'totalEvaluated': evaluatedCount,
      });
      print('✅ Judge progress updated!');
    } catch (e) {
      print('❌ Error updating judge progress: $e');
    }
  }

  // ==================== SUBMISSIONS (Extended) ====================
  
  // Get submission by team ID
  Future<DocumentSnapshot?> getSubmissionByTeamId(String teamId) async {
    try {
      final querySnapshot = await _db
          .collection('submissions')
          .where('teamId', isEqualTo: teamId)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first;
      }
      return null;
    } catch (e) {
      print('❌ Error getting submission: $e');
      return null;
    }
  }

  // Update submission
  Future<void> updateSubmission(String submissionId, Map<String, dynamic> data) async {
    try {
      await _db.collection('submissions').doc(submissionId).update(data);
      print('✅ Submission updated!');
    } catch (e) {
      print('❌ Error updating submission: $e');
    }
  }

  // ==================== NOTIFICATIONS ====================
  
  // Add notification
  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'info',
  }) async {
    try {
      await _db.collection('notifications').add({
        'userId': userId,
        'title': title,
        'message': message,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Notification added!');
    } catch (e) {
      print('❌ Error adding notification: $e');
    }
  }

  // Get notifications for user
  Stream<QuerySnapshot> getNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _db.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      print('❌ Error marking notification as read: $e');
    }
  }

  // ==================== RESOURCES ====================
  
  // Add resource
  Future<void> addResource({
    required String title,
    required String description,
    required String url,
    String category = 'General',
  }) async {
    try {
      await _db.collection('resources').add({
        'title': title,
        'description': description,
        'url': url,
        'category': category,
        'downloads': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Resource added!');
    } catch (e) {
      print('❌ Error adding resource: $e');
    }
  }

  // Get all resources
  Stream<QuerySnapshot> getResources() {
    return _db
        .collection('resources')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ==================== FEEDBACK ====================
  
  // Add feedback
  Future<void> addFeedback({
    required String userId,
    required String userName,
    required String userRole,
    required int rating,
    required String feedback,
  }) async {
    try {
      await _db.collection('feedback').add({
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'rating': rating,
        'feedback': feedback,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Feedback submitted!');
    } catch (e) {
      print('❌ Error adding feedback: $e');
    }
  }

  // Get all feedback
  Stream<QuerySnapshot> getFeedback() {
    return _db
        .collection('feedback')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
