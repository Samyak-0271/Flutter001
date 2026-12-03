import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Calls extends StatefulWidget {
  const Calls({super.key});

  @override
  State<Calls> createState() => _CallsState();
}

class _CallsState extends State<Calls> {
  bool _missedOnly = false;

  final List<Map<String, dynamic>> _calls = [
    {
      'name': 'Walter',
      'time': 'Today, 10:12 PM',
      'image': 'assets/images.jpg',
      'missed': true,
      'video': false,
      'incoming': true,
    },
    {
      'name': 'Jesse',
      'time': 'Today, 09:20 PM',
      'image': 'assets/jesse.jpg',
      'missed': false,
      'video': true,
      'incoming': false,
    },
    {
      'name': 'Gustavo',
      'time': 'Today, 09:11 PM',
      'image': 'assets/gus.jpg',
      'missed': true,
      'video': false,
      'incoming': true,
    },
    {
      'name': 'Hank',
      'time': 'Yesterday, 09:00 PM',
      'image': 'assets/hank.jpg',
      'missed': false,
      'video': false,
      'incoming': true,
    },
    {
      'name': 'Saul Goodman',
      'time': 'Yesterday, 08:50 PM',
      'image': 'assets/saul.jpg',
      'missed': false,
      'video': true,
      'incoming': false,
    },
    {
      'name': 'Jane',
      'time': 'Yesterday, 07:50 PM',
      'image': 'assets/jane.jpg',
      'missed': false,
      'video': false,
      'incoming': true,
    },
    {
      'name': 'Todd',
      'time': 'Mon, 05:50 PM',
      'image': 'assets/todd.jpg',
      'missed': true,
      'video': false,
      'incoming': true,
    },
    {
      'name': 'Mike Ehrmantraut',
      'time': 'Sun, 08:50 PM',
      'image': 'assets/mike.webp',
      'missed': false,
      'video': false,
      'incoming': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final visibleCalls = _missedOnly
        ? _calls.where((c) => c['missed'] as bool).toList()
        : _calls;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Calls'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: const Text('Missed'),
              selected: _missedOnly,
              onSelected: (value) => setState(() => _missedOnly = value),
              showCheckmark: false,
              selectedColor: AppColors.danger.withValues(alpha: 0.14),
              backgroundColor: AppColors.surfaceMuted,
              side: BorderSide(
                color: _missedOnly ? AppColors.danger : AppColors.border,
              ),
              labelStyle: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _missedOnly ? AppColors.danger : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        itemCount: visibleCalls.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final call = visibleCalls[index];
          final isMissed = call['missed'] as bool;
          final isVideo = call['video'] as bool;
          final isIncoming = call['incoming'] as bool;

          final IconData statusIcon = isMissed
              ? Icons.call_missed_rounded
              : (isIncoming
                  ? Icons.call_received_rounded
                  : Icons.call_made_rounded);
          final Color statusColor = isMissed
              ? AppColors.danger
              : (isIncoming ? AppColors.online : AppColors.primary);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                UserAvatar(
                  image: call['image'] as String,
                  radius: 25,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        call['name'] as String,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: isMissed
                              ? AppColors.danger
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(statusIcon, size: 15, color: statusColor),
                          const SizedBox(width: 5),
                          Text(
                            call['time'] as String,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Material(
                  color: AppColors.surfaceMuted,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Calling ${call['name']} (${isVideo ? 'Video' : 'Voice'})...',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
