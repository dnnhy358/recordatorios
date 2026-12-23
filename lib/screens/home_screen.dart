import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../data/models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import '../services/nlp_service.dart';
import '../services/voice_service.dart';
import '../widgets/reminder_card.dart';
import 'calendar_screen.dart';
import 'home_tab.dart';
import 'lists_screen.dart';
import 'reminder_edit_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import '../widgets/liquid_glass_nav_bar.dart';

/// Pantalla principal con navegacion inferior.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final en = settings.language == AppLanguage.en;
    final usePill = settings.navBarStyle == NavBarStyle.pill;

    final pages = const [
      HomeTab(),
      CalendarScreen(),
      ListsScreen(),
      StatisticsScreen(),
    ];

    final pageArea = AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position:
              Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(anim),
          child: ScaleTransition(
            scale: Tween(begin: 0.985, end: 1.0).animate(anim),
            child: child,
          ),
        ),
      ),
      child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
    );

    final navItems = [
      NavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: context.tr('today')),
      NavItem(
          icon: Icons.calendar_month_outlined,
          activeIcon: Icons.calendar_month_rounded,
          label: context.tr('calendar')),
      NavItem(
          icon: Icons.list_alt_outlined,
          activeIcon: Icons.list_alt_rounded,
          label: context.tr('lists')),
      NavItem(
          icon: Icons.bar_chart_outlined,
          activeIcon: Icons.bar_chart_rounded,
          label: context.tr('statistics')),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      appBar: AppBar(
        title: Text(_titleFor(_index, en)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: context.tr('search'),
            onPressed: () => _openSearch(context),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: context.tr('settings'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: usePill
          ? Stack(
              children: [
                Positioned.fill(child: pageArea),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: LiquidGlassNavBar(
                    items: navItems,
                    index: _index,
                    onTap: (i) => setState(() => _index = i),
                  ),
                ),
                Positioned(
                  right: 20,
                  bottom: 96,
                  child: FloatingActionButton(
                    heroTag: 'quickAddPill',
                    tooltip: context.tr('new_reminder'),
                    onPressed: () => _quickAddSheet(context),
                    child: const Icon(Icons.add_rounded),
                  ),
                ),
              ],
            )
          : pageArea,
      floatingActionButton: usePill
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _quickAddSheet(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('new_reminder')),
            ),
      bottomNavigationBar: usePill
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              backgroundColor:
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
              destinations: [
                NavigationDestination(
                    icon: const Icon(Icons.home_rounded),
                    label: context.tr('today')),
                NavigationDestination(
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: context.tr('calendar')),
                NavigationDestination(
                    icon: const Icon(Icons.list_alt_rounded),
                    label: context.tr('lists')),
                NavigationDestination(
                    icon: const Icon(Icons.bar_chart_rounded),
                    label: context.tr('statistics')),
              ],
            ),
    );
  }

  String _titleFor(int i, bool en) {
    switch (i) {
      case 0:
        return context.tr('app_name');
      case 1:
        return context.tr('calendar');
      case 2:
        return context.tr('lists');
      case 3:
        return context.tr('statistics');
      default:
        return '';
    }
  }

  void _openSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _ReminderSearchDelegate(context),
    );
  }

  void _quickAddSheet(BuildContext context) {
    final controller = TextEditingController();
    final en = context.read<SettingsProvider>().settings.language == AppLanguage.en;
    bool listening = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> submit() async {
            final text = controller.text.trim();
            if (text.isEmpty) return;
            final parsed = NlpService.instance.parse(text);
            final provider = context.read<ReminderProvider>();
            final reminder = Reminder(
              title: parsed.title,
              dueDate: parsed.dueDate,
              hasTime: parsed.hasTime,
              priority: parsed.priority,
            );
            final saved = await provider.saveReminder(reminder);
            if (!ctx.mounted) return;
            Navigator.of(ctx).pop();
            if (saved.dueDate == null) {
              // Si no se detecto fecha, abrimos el editor completo.
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ReminderEditScreen(reminder: saved),
              ));
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        autofocus: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                          hintText: en
                              ? 'e.g. tomorrow at 5 pm call mom'
                              : 'ej. manana a las 5 pm llamar a mama',
                          prefixIcon: const Icon(Icons.bolt_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      onPressed: () async {
                        final ok = await VoiceService.instance.init();
                        if (!ok) return;
                        setSheetState(() => listening = true);
                        await VoiceService.instance.listen(
                          localeId: en ? 'en_US' : 'es_ES',
                          onResult: (text, finalResult) {
                            controller.text = text;
                            if (finalResult) setSheetState(() => listening = false);
                          },
                        );
                      },
                      icon: Icon(listening
                          ? Icons.mic_rounded
                          : Icons.mic_none_rounded),
                      tooltip: en ? 'Voice dictation' : 'Dictado por voz',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const ReminderEditScreen(),
                          ));
                        },
                        icon: const Icon(Icons.tune_rounded),
                        label: Text(en ? 'Full editor' : 'Editor completo'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: submit,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(context.tr('add')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Delegado de busqueda con filtros y orden.
class _ReminderSearchDelegate extends SearchDelegate<Reminder?> {
  final BuildContext context;
  _ReminderSearchDelegate(this.context);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: () => query = '',
        ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    // No modificamos el provider durante el build: lo hacemos en el
    // siguiente frame para evitar "setState during build".
    if (provider.query != query) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => provider.setQuery(query));
    }
    final results = provider.searchAndFilter();
    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(context.tr('no_results')),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: results.length,
      itemBuilder: (context, i) {
        final r = results[i];
        final list = provider.listById(r.listId);
        return ReminderCard(
          reminder: r,
          listName: list?.name,
          listColor: list?.color,
          onTap: () {
            close(context, r);
            Navigator.of(this.context).push(MaterialPageRoute(
              builder: (_) => ReminderEditScreen(reminder: r),
            ));
          },
          onComplete: () => provider.completeReminder(r.id!, completed: !r.isCompleted),
        );
      },
    );
  }
}
