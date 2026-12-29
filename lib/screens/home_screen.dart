import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/case_model.dart';
import '../providers/auth_provider.dart';
import '../providers/case_provider.dart';
import '../providers/custody_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/case_card.dart';
import '../widgets/category_tag.dart';
import '../widgets/crime_tape.dart';
import '../widgets/fade_slide.dart';
import '../widgets/status_chip.dart';
import 'add_edit_case_screen.dart';
import 'case_detail_screen.dart';
import 'inbox_screen.dart';
import 'login_screen.dart';
import 'map_screen.dart';
import 'qr_scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchCtrl = TextEditingController();
  final statusFilters = ['All', 'Open', 'Under Investigation', 'Closed'];

  @override
  void initState() {
    super.initState();
    // Screen khulte hi cases aur inbox load karo
    Future.microtask(() {
      context.read<CaseProvider>().loadCases();
      context.read<CustodyProvider>().loadInbox();
    });
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  // Search bar
  Widget _searchBar(CaseProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: TextField(
        controller: searchCtrl,
        onChanged: provider.setSearch,
        decoration: InputDecoration(
          hintText: 'Search by title, category, description or location',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchCtrl.text.isEmpty
              ? null
              : IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              searchCtrl.clear();
              provider.setSearch('');
            },
          ),
        ),
      ),
    );
  }

  // Status ke filter chips
  Widget _statusChips(CaseProvider provider) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: statusFilters.map((f) {
          final selected = provider.statusFilter == f;
          final color =
          f == 'All' ? AppColors.royalBlue : StatusChip.colorFor(f);
          return Padding(
            padding: const EdgeInsets.all(4),
            child: ChoiceChip(
              label: Text(f),
              selected: selected,
              selectedColor: color,
              checkmarkColor: Colors.white,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => provider.setStatusFilter(f),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Jurm ki category ke filter chips
  Widget _categoryChips(CaseProvider provider) {
    final all = ['All', ...CaseModel.categories];
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: all.map((c) {
          final selected = provider.categoryFilter == c;
          return Padding(
            padding: const EdgeInsets.all(4),
            child: ChoiceChip(
              avatar: Icon(
                c == 'All' ? Icons.apps : CategoryTag.iconFor(c),
                size: 16,
                color: selected ? AppColors.gold : AppColors.royalBlue,
              ),
              label: Text(c == 'All' ? 'All crimes' : c),
              selected: selected,
              selectedColor: AppColors.darkBlue,
              showCheckmark: false,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => provider.setCategoryFilter(c),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody(CaseProvider provider) {
    final list = provider.filteredCases;

    // Pehli baar load ho raha hai
    if (provider.isLoading && provider.cases.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error aaya
    if (provider.errorMessage != null && provider.cases.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(provider.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: provider.loadCases,
              style: ElevatedButton.styleFrom(minimumSize: const Size(140, 46)),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    // Koi case hai hi nahi
    if (provider.cases.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 80, color: AppColors.royalBlue),
            SizedBox(height: 12),
            Text(
              'No cases yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
            SizedBox(height: 4),
            Text('Tap "New Case" to start your first investigation'),
          ],
        ),
      );
    }

    // Cases hain, lekin search/filter se koi match nahi hua
    if (list.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 70, color: AppColors.royalBlue),
            SizedBox(height: 12),
            Text(
              'No matching cases',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
            SizedBox(height: 4),
            Text('Try a different search or filter'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadCases,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          final delay = index > 5 ? 5 : index;
          return FadeSlide(
            key: ValueKey(item.id),
            ms: 500 + delay * 150,
            child: CaseCard(
              caseItem: item,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CaseDetailScreen(caseId: item.id),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CaseProvider>();
    final pendingCount = context.watch<CustodyProvider>().pendingCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cases'),
        actions: [
          // Saare cases ka nakshe
          IconButton(
            tooltip: 'Cases map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapScreen()),
            ),
          ),
          // Transfer requests ka inbox (badge ke saath)
          IconButton(
            tooltip: 'Transfer requests',
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.inbox_outlined),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InboxScreen()),
              );
              if (!mounted) return;
              context.read<CustodyProvider>().loadInbox();
            },
          ),
          // QR scan
          IconButton(
            tooltip: 'Scan evidence QR',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QrScannerScreen()),
            ),
          ),
          // Logout
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBlue,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditCaseScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Case'),
      ),
      body: Column(
        children: [
          // Patla crime tape
          const CrimeTape(angle: -0.02, thin: true),
          _searchBar(provider),
          _statusChips(provider),
          _categoryChips(provider),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }
}