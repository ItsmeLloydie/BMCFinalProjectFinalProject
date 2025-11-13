import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  bool _hasMarkedAsRead = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  @override
  void dispose() {
    if (!_hasMarkedAsRead) {
      _markNotificationsAsRead();
    }
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    if (_user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: _user!.uid)
          .orderBy('createdAt', descending: true)
          .get();

      _notifications = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'title': data['title'] ?? 'No Title',
          'body': data['body'] ?? '',
          'createdAt': data['createdAt'],
          'isRead': data['isRead'] ?? false,
        };
      }).toList();

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      print('Error loading notifications: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _markNotificationsAsRead() async {
    if (_user == null || _hasMarkedAsRead) return;

    final unreadNotifications = _notifications.where((n) => n['isRead'] == false).toList();
    if (unreadNotifications.isEmpty) return;

    final batch = _firestore.batch();

    for (final notification in unreadNotifications) {
      batch.update(
          _firestore.collection('notifications').doc(notification['id']),
          {'isRead': true}
      );
    }

    await batch.commit();
    _hasMarkedAsRead = true;

    print('Marked ${unreadNotifications.length} notifications as read');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0),
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: const Color(0xFFA09100),
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.checklist_rounded, color: Colors.white),
            onPressed: _markAllAsReadManually,
            tooltip: 'Mark all as read',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F5F0),
              Color(0xFFF1ECE0),
            ],
          ),
        ),
        child: _user == null
            ? _buildLoginRequired()
            : _isLoading
            ? _buildLoading()
            : _notifications.isEmpty
            ? _buildEmptyState()
            : _buildNotificationsList(),
      ),
    );
  }

  Widget _buildLoginRequired() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_circle_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Please log in',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to view your notifications',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFA09100)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final data = _notifications[index];
          final timestamp = (data['createdAt'] as Timestamp?);
          final formattedDate = timestamp != null
              ? DateFormat('MMM dd, yyyy • hh:mm a').format(timestamp.toDate())
              : '';

          final bool isUnread = data['isRead'] == false;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (isUnread) {
                    _markSingleNotificationAsRead(data['id'], index);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Notification Icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isUnread
                              ? const Color(0xFFA09100).withOpacity(0.2)
                              : Colors.grey[300],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isUnread ? Icons.notifications_active : Icons.notifications,
                          color: isUnread ? const Color(0xFFA09100) : Colors.grey[600],
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Notification Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              data['title'] ?? 'No Title',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Body
                            Text(
                              data['body'] ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Date
                            Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Unread Indicator
                      if (isUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFA09100),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _markSingleNotificationAsRead(String docId, int index) async {
    await _firestore.collection('notifications').doc(docId).update({
      'isRead': true
    });

    setState(() {
      _notifications[index]['isRead'] = true;
    });
  }

  Future<void> _markAllAsReadManually() async {
    final unreadNotifications = _notifications.where((n) => n['isRead'] == false).toList();
    if (unreadNotifications.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('All notifications are already read'),
          backgroundColor: const Color(0xFFA09100),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final batch = _firestore.batch();

    for (final notification in unreadNotifications) {
      batch.update(
          _firestore.collection('notifications').doc(notification['id']),
          {'isRead': true}
      );
    }

    await batch.commit();

    setState(() {
      for (final notification in _notifications) {
        notification['isRead'] = true;
      }
      _hasMarkedAsRead = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Marked ${unreadNotifications.length} notifications as read'),
        backgroundColor: const Color(0xFFA09100),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}