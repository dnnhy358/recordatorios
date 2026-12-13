import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';
import 'reminder_edit_screen.dart';
import 'section_list_screen.dart';

/// Contenido de la pestana de inicio: tarjetas de categorias y recordatorios
/// de hoy con gestos (deslizar, mantener para reordenar).
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final en = settings.language == AppLanguage.en;

    final orderedSections = settings.homeSectionOrder
        .map(HomeSectionX.fromKey)
        .where((s) => settings.homeSectionVisibility[s.key] ?? true)
        .toList();

    final today = provider.todayReminders;

    return RefreshIndicator(
      onRefresh: () async {
        await provider.reload();
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _greeting(context, en)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.55,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final section = orderedSections[i];
                  final meta = _meta(section, en);
                  return CategoryCard(
                    icon: meta.$1,
                    color: meta.$2,
                    label: context.tr(meta.$3),
                    count: provider.countOf(section),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SectionListScreen(section: section),
                    )),
                  );
                },
                childCount: orderedSections.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
              child: Row(
                children: [
                  Text(
                    context.tr('today'),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  if (today.isNotEmpty)
                    Text('${today.length}',
                        style: Theme.of(context).textTheme.labelLarge),
                ],
              ),
            ),
          ),
          if (today.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: EmptyState(
                  icon: Icons.cruelty_free_rounded,
                  title: 'Sin recordatorios para hoy',
                  subtitle: 'Desliza o pulsa + para crear uno.',
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 120),
              sliver: SliverReorderableList(
                itemCount: today.length,
                onReorder: (o, n) =>
                    provider.reorderWithinSection(HomeSection.today, o, n),
                itemBuilder: (context, i) {
                  final r = today[i];
                  final list = provider.listById(r.listId);
                  return ReorderableDragStartListener(
                    key: ValueKey(r.id),
                    index: i,
                    child: ReminderCard(
                      reminder: r,
                      listName: list?.name,
                      listColor: list?.color,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ReminderEditScreen(reminder: r),
                      )),
                      onComplete: () =>
                          provider.completeReminder(r.id!, completed: !r.isCompleted),
                      onDelete: () => provider.deleteReminder(r.id!),
                      onToggleFlag: () => provider.toggleFlag(r.id!),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _greeting(BuildContext context, bool en) {
    final hour = DateTime.now().hour;
    String greet;
    if (hour < 12) {
      greet = context.tr('good_morning');
    } else if (hour < 20) {
      greet = context.tr('good_afternoon');
    } else {
      greet = context.tr('good_evening');
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greet,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            DateTime.now().toString().substring(0, 10),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  (IconData, Color, String) _meta(HomeSection s, bool en) {
    switch (s) {
      case HomeSection.today:
        return (Icons.today_rounded, const Color(0xFF007AFF), 'today');
      case HomeSection.scheduled:
        return (Icons.event_rounded, const Color(0xFFFF9500), 'scheduled');
      case HomeSection.all:
        return (Icons.inbox_rounded, const Color(0xFF5856D6), 'all');
      case HomeSection.flagged:
        return (Icons.flag_rounded, const Color(0xFFFF3B30), 'flagged');
      case HomeSection.completed:
        return (Icons.check_circle_rounded, const Color(0xFF34C759), 'completed');
    }
  }
}
