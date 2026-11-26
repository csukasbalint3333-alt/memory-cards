import 'package:flutter/material.dart';
import '../utils/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isReminderEnabled();
    final time = await service.getReminderTime();
    setState(() {
      _reminderEnabled = enabled;
      _reminderTime = TimeOfDay(hour: time.hour, minute: time.minute);
    });
  }

  Future<void> _toggleReminder(bool enabled) async {
    final service = NotificationService.instance;
    if (enabled) {
      // Android 13+ asks the user to allow notifications
      final allowed = await service.requestPermission();
      if (!allowed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please allow notifications for this app.')),
        );
        return; // keep the switch off
      }
      await service.scheduleReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      await service.cancelReminder();
    }
    if (!mounted) return;
    setState(() => _reminderEnabled = enabled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings')
      ),
      body: Column(
        children: [
          SwitchListTile(
            value: _reminderEnabled,
            title: const Text('Daily reminder'),
            onChanged: _toggleReminder,
            subtitle: Text((_reminderEnabled) ? 'Reminder set for ${_reminderTime.format(context)}' : 'Off'),
          ),
          if (_reminderEnabled) ...[
            ListTile(
              onTap: () async {
                final picked = await showTimePicker(context: context, initialTime: _reminderTime);
                if (picked != null) {
                  setState(() => _reminderTime = picked);
                  await NotificationService.instance.scheduleReminder(picked.hour, picked.minute);
                }
              },
              title: Text('Change daily reminder'),
              leading: Icon(Icons.calendar_today, size: 16,),
              iconColor: const Color.fromARGB(255, 71, 2, 182),
              textColor: const Color.fromARGB(255, 71, 2, 182)
            )
          ]
        ]
      ),
    );
  }
}