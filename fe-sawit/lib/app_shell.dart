import 'package:material_ui/material_ui.dart';

import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/history/presentation/history_page.dart';
import 'features/inspection/data/inspection_repository.dart';
import 'features/inspection/presentation/inspection_flow_page.dart';
import 'features/settings/presentation/settings_page.dart';

/// Simple bottom-navigation shell. Pages keep their state via IndexedStack.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.inspectionRepository});

  final InspectionRepository inspectionRepository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardPage(
            historyRepository: widget.inspectionRepository,
            onStartInspection: () => _select(1),
            onOpenSettings: () => _select(3),
          ),
          const InspectionFlowPage(),
          HistoryPage(repository: widget.inspectionRepository),
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Inspeksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
