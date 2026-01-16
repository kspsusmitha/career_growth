import 'package:flutter/material.dart';
import '../models/similar_user.dart';

class NetworkingScreen extends StatefulWidget {
  const NetworkingScreen({super.key});

  @override
  State<NetworkingScreen> createState() => _NetworkingScreenState();
}

class _NetworkingScreenState extends State<NetworkingScreen> {
  List<SimilarUser> _similarUsers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSimilarUsers();
  }

  Future<void> _loadSimilarUsers() async {
    setState(() => _isLoading = true);
    // In a real app, this would fetch from an API
    // For now, we'll use mock data
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _similarUsers = _getMockUsers();
      _isLoading = false;
    });
  }

  List<SimilarUser> _getMockUsers() {
    return [
      SimilarUser(
        id: '1',
        name: 'John Doe',
        currentRole: 'Software Engineer',
        targetRole: 'Senior Software Engineer',
        skills: ['Flutter', 'Dart', 'Firebase'],
        similarityScore: 85.0,
        bio: 'Experienced Flutter developer looking to grow',
        isMentor: true,
        isConnected: false,
      ),
      SimilarUser(
        id: '2',
        name: 'Jane Smith',
        currentRole: 'Product Manager',
        targetRole: 'Senior Product Manager',
        skills: ['Product Management', 'Agile', 'UX'],
        similarityScore: 72.0,
        bio: 'Product manager with 5+ years experience',
        isMentor: false,
        isConnected: false,
      ),
      SimilarUser(
        id: '3',
        name: 'Mike Johnson',
        currentRole: 'Data Scientist',
        targetRole: 'Lead Data Scientist',
        skills: ['Python', 'Machine Learning', 'Data Analysis'],
        similarityScore: 68.0,
        bio: 'Data scientist passionate about AI',
        isMentor: true,
        isConnected: true,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Networking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Implement search
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSimilarUsers,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _similarUsers.length,
                itemBuilder: (context, index) {
                  return _buildUserCard(_similarUsers[index]);
                },
              ),
            ),
    );
  }

  Widget _buildUserCard(SimilarUser user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    user.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          if (user.isMentor)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Mentor',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (user.currentRole != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          user.currentRole!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      if (user.targetRole != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Target: ${user.targetRole!}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (user.bio != null) ...[
              const SizedBox(height: 12),
              Text(
                user.bio!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (user.skills.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: user.skills.map((skill) {
                  return Chip(
                    label: Text(skill),
                    labelStyle: const TextStyle(fontSize: 12),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${user.similarityScore.toStringAsFixed(0)}% match',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                if (!user.isConnected)
                  OutlinedButton(
                    onPressed: () {
                      _connectUser(user);
                    },
                    child: const Text('Connect'),
                  )
                else
                  OutlinedButton(
                    onPressed: () {
                      _messageUser(user);
                    },
                    child: const Text('Message'),
                  ),
                const SizedBox(width: 8),
                if (user.isMentor)
                  ElevatedButton(
                    onPressed: () {
                      _requestMentorship(user);
                    },
                    child: const Text('Request Mentorship'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _connectUser(SimilarUser user) {
    setState(() {
      final index = _similarUsers.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _similarUsers[index] = SimilarUser(
          id: user.id,
          name: user.name,
          currentRole: user.currentRole,
          targetRole: user.targetRole,
          skills: user.skills,
          similarityScore: user.similarityScore,
          bio: user.bio,
          isMentor: user.isMentor,
          isConnected: true,
        );
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Connected with ${user.name}')),
    );
  }

  void _messageUser(SimilarUser user) {
    // Navigate to messaging screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Messaging ${user.name}')),
    );
  }

  void _requestMentorship(SimilarUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Mentorship'),
        content: Text('Send a mentorship request to ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Mentorship request sent to ${user.name}')),
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }
}

