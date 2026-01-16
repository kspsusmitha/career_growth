import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';
import '../services/career_service.dart';
import '../models/career_path_model.dart';

class SkillGapsScreen extends StatefulWidget {
  const SkillGapsScreen({super.key});

  @override
  State<SkillGapsScreen> createState() => _SkillGapsScreenState();
}

class _SkillGapsScreenState extends State<SkillGapsScreen> {
  final CareerService _careerService = CareerService();
  List<SkillGap> _skillGaps = [];
  bool _isLoading = false;
  String? _selectedTargetRole;

  @override
  void initState() {
    super.initState();
    _loadSkillGaps();
  }

  Future<void> _loadSkillGaps() async {
    if (_selectedTargetRole == null || _selectedTargetRole!.isEmpty) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final profileProvider =
          Provider.of<UserProfileProvider>(context, listen: false);
      await profileProvider.loadProfile();
      final profile = profileProvider.profile;

      if (profile != null) {
        final gaps =
            await _careerService.analyzeSkillGaps(profile, _selectedTargetRole!);
        setState(() {
          _skillGaps = gaps;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error analyzing skill gaps: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Gap Analysis'),
      ),
      body: Column(
        children: [
          Consumer<UserProfileProvider>(
            builder: (context, profileProvider, child) {
              final profile = profileProvider.profile;
              final targetRole = profile?.targetRole;

              return Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Role',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Enter your target role',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: _loadSkillGaps,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _selectedTargetRole = value;
                        });
                      },
                      controller: TextEditingController(text: targetRole),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _skillGaps.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.analytics_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No skill gaps found',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Enter a target role and analyze your skill gaps',
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadSkillGaps,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _skillGaps.length,
                          itemBuilder: (context, index) {
                            return _buildSkillGapCard(_skillGaps[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillGapCard(SkillGap gap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    gap.skill,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(gap.priority),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Priority ${gap.priority}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Level',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '${gap.currentLevel}/10',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Required Level',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '${gap.requiredLevel}/10',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gap',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '${gap.gap}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.red,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: gap.progress / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                gap.progress >= 100 ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${gap.progress.toStringAsFixed(1)}% complete',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (gap.reason != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  gap.reason!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            if (gap.resources.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Learning Resources',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...gap.resources.map((resource) {
                return ListTile(
                  leading: Icon(_getResourceIcon(resource.type)),
                  title: Text(resource.title),
                  subtitle: Text(resource.type),
                  trailing: IconButton(
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () {
                      // Open resource URL
                    },
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 5:
        return Colors.red;
      case 4:
        return Colors.orange;
      case 3:
        return Colors.yellow[700]!;
      case 2:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getResourceIcon(String type) {
    switch (type.toLowerCase()) {
      case 'course':
        return Icons.school;
      case 'article':
        return Icons.article;
      case 'video':
        return Icons.video_library;
      case 'book':
        return Icons.book;
      default:
        return Icons.link;
    }
  }
}

