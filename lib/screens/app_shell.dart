import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/user_account.dart';
import 'package:les_cayes/screens/placeholder_tab.dart';

/// Root navigation for the social client.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.account, required this.onSignOut});

  final UserAccount account;
  final VoidCallback onSignOut;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _tabs = <_AppTab>[
    _AppTab(
      label: 'Feed',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      title: 'Your feed',
      message: 'Posts from people you follow will appear here.',
    ),
    _AppTab(
      label: 'Discover',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
      title: 'Discover',
      message: 'Search, trends, and suggested profiles will live here.',
    ),
    _AppTab(
      label: 'Create',
      icon: Icons.add_box_outlined,
      selectedIcon: Icons.add_box,
      title: 'Create',
      message: 'Compose a new post, story, or other update from this tab.',
    ),
    _AppTab(
      label: 'Activity',
      icon: Icons.favorite_outline,
      selectedIcon: Icons.favorite,
      title: 'Activity',
      message: 'Likes, comments, follows, and mentions will show up here.',
    ),
    _AppTab(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      title: 'Profile',
      message:
          'Your profile, saved posts, and account settings will live here.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tab = _tabs[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Les Cayes')),
      body: _index == _tabs.length - 1
          ? _ProfileTab(account: widget.account, onSignOut: widget.onSignOut)
          : PlaceholderTab(
              icon: tab.selectedIcon,
              title: tab.title,
              message: tab.message,
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

class _AppTab {
  const _AppTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.title,
    required this.message,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String title;
  final String message;
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.account, required this.onSignOut});

  final UserAccount account;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = account.provider;
    final birthDate = account.birthDate;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(account.username, style: theme.textTheme.headlineSmall),
              if (account.email.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  account.email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (birthDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Born ${AccountValidator.formatBirthDate(birthDate)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (provider != null && provider.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Connected with $provider',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: onSignOut,
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
