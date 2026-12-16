import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/glossy_3d_button.dart';
import '../../../core/widgets/top_status_bar.dart';

class ProfileAndSettingsModals {
  static Future<void> showProfile(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (_) => const _PlayerProfileDialog(),
    );
  }

  static Future<void> showSettings(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (_) => const _SettingsDialog(),
    );
  }
}

class _PlayerProfileDialog extends StatefulWidget {
  const _PlayerProfileDialog();

  @override
  State<_PlayerProfileDialog> createState() => _PlayerProfileDialogState();
}

class _PlayerProfileDialogState extends State<_PlayerProfileDialog> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  late int _selectedAvatar;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>();
    _nameController = TextEditingController(text: user.playerName);
    _selectedAvatar = user.avatarIndex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF39297A), Color(0xFF231852)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.goldLight, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Spacer(),
                Text(
                  _isEditing ? 'EDIT PROFILE' : 'PLAYER PROFILE',
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close_rounded, color: Colors.white70, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!_isEditing) ...[
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardDarkSlot,
                  border: Border.all(color: AppColors.goldLight, width: 2.5),
                ),
                child: Icon(
                  TopStatusBar.avatarIcons[user.avatarIndex % TopStatusBar.avatarIcons.length],
                  color: AppColors.goldLight,
                  size: 44,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                user.playerName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Level ${user.playerLevel}  •  ${user.xp} XP',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardDarkSlot,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorderSubtle),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      icon: Icons.check_circle_rounded,
                      color: AppColors.greenLight,
                      value: '${user.totalLevelsCompleted}',
                      label: 'Solved',
                    ),
                    _StatItem(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.orangeLight,
                      value: '${user.streak}d',
                      label: 'Streak',
                    ),
                    _StatItem(
                      icon: Icons.monetization_on_rounded,
                      color: AppColors.goldPrimary,
                      value: '${user.coins}',
                      label: 'Coins',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Glossy3DButton(
                label: 'EDIT PROFILE',
                icon: Icons.edit_rounded,
                style: GlossyButtonStyle.cyan,
                height: 46,
                fontSize: 15,
                onPressed: () => setState(() => _isEditing = true),
              ),
            ] else ...[
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: List.generate(TopStatusBar.avatarIcons.length, (idx) {
                  final isSelected = _selectedAvatar == idx;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatar = idx),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardDarkSlot,
                        border: Border.all(
                          color: isSelected ? AppColors.goldLight : AppColors.cardBorderSubtle,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                      ),
                      child: Icon(
                        TopStatusBar.avatarIcons[idx],
                        color: isSelected ? AppColors.goldLight : Colors.white70,
                        size: 28,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                maxLength: 18,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.cardDarkSlot,
                  hintText: 'Enter Player Name',
                  hintStyle: const TextStyle(color: Colors.white38),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.cardBorderSubtle),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Glossy3DButton(
                label: 'SAVE CHANGES',
                style: GlossyButtonStyle.green,
                height: 46,
                fontSize: 15,
                onPressed: () {
                  context.read<UserProvider>().updateProfile(
                        name: _nameController.text,
                        avatar: _selectedAvatar,
                      );
                  setState(() => _isEditing = false);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
      ],
    );
  }
}

class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF39297A), Color(0xFF231852)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.goldLight, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Spacer(),
                const Text(
                  'SETTINGS',
                  style: TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close_rounded, color: Colors.white70, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SettingToggleRow(
              icon: Icons.volume_up_rounded,
              title: 'Sound Effects',
              value: user.soundEnabled,
              onChanged: (v) => user.toggleSetting('sound', v),
            ),
            _SettingToggleRow(
              icon: Icons.music_note_rounded,
              title: 'Background Music',
              value: user.musicEnabled,
              onChanged: (v) => user.toggleSetting('music', v),
            ),
            _SettingToggleRow(
              icon: Icons.vibration_rounded,
              title: 'Haptic Vibration',
              value: user.hapticEnabled,
              onChanged: (v) => user.toggleSetting('haptic', v),
            ),
            _SettingToggleRow(
              icon: Icons.notifications_active_rounded,
              title: 'Daily Reminders',
              value: user.remindersEnabled,
              onChanged: (v) => user.toggleSetting('reminders', v),
            ),
            const SizedBox(height: 14),
            Glossy3DButton(
              label: 'DONE',
              style: GlossyButtonStyle.green,
              height: 46,
              fontSize: 16,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggleRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardDarkSlot,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorderSubtle),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyanLight, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.greenLight,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
