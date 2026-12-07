import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/aurora_background.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../feedback/presentation/widgets/owner_avatar.dart';
import '../bloc/console_bloc.dart';
import '../widgets/entry_tile.dart';
import '../widgets/export_card.dart';
import '../widgets/export_success_sheet.dart';
import '../widgets/stat_tile.dart';

class ConsolePage extends StatelessWidget {
  const ConsolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ConsoleBloc>()..add(const ConsoleStarted()), child: const _ConsoleView());
  }
}

class _ConsoleView extends StatelessWidget {
  const _ConsoleView();

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthBloc>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.surface,
        title: const Text('Sign out?'),
        content: const Text(
          'Collected reports stay encrypted on this device. Only this Google account can sign back in.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok ?? false) auth.add(const AuthSignOutPressed());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final owner = context.select((AuthBloc b) => b.state.owner);

    return MultiBlocListener(
      listeners: [
        BlocListener<ConsoleBloc, ConsoleState>(
          listenWhen: (a, b) => b.message != null && a.message != b.message,
          listener: (context, s) => AppToast.show(context, s.message!, tone: ToastTone.error),
        ),
        BlocListener<ConsoleBloc, ConsoleState>(
          listenWhen: (a, b) => a.export != ExportStatus.success && b.export == ExportStatus.success,
          listener: (context, s) async {
            final bloc = context.read<ConsoleBloc>();
            await showExportSuccessSheet(context, s.lastExport!, onOpen: () => bloc.add(const ExportOpenPressed()));
            bloc.add(const ExportDismissed());
          },
        ),
      ],
      child: Scaffold(
        body: AuroraBackground(
          intensity: 0.6,
          child: SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        CircleIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back to reports',
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        Text('Owner console', style: context.text.titleMedium),
                        const Spacer(),
                        CircleIconButton(
                          icon: Icons.logout_rounded,
                          tooltip: 'Sign out',
                          onTap: () => _confirmSignOut(context),
                        ),
                      ],
                    ),
                  ),
                ),
                if (owner != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          OwnerAvatar(owner: owner, size: 60),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(owner.name, style: context.text.titleLarge, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 2),
                                Text(owner.email, style: context.text.bodyMedium, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(Icons.verified_rounded, size: 14, color: p.success),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Device owner',
                                      style: context.text.labelMedium?.copyWith(color: p.success, letterSpacing: 0.2),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, curve: AppMotion.emphasized),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: BlocSelector<ConsoleBloc, ConsoleState, (int, int, int)>(
                      selector: (s) => (s.stats.total, s.stats.today, s.stats.withMedia),
                      builder: (context, stats) => Row(
                        children: [
                          Expanded(
                            child: StatTile(label: 'Total', value: stats.$1, icon: Icons.inbox_rounded),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatTile(label: 'Today', value: stats.$2, icon: Icons.today_rounded),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatTile(label: 'With media', value: stats.$3, icon: Icons.perm_media_rounded),
                          ),
                        ].staggered(),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: BlocBuilder<ConsoleBloc, ConsoleState>(
                      buildWhen: (a, b) => a.export != b.export || a.stats.total != b.stats.total,
                      builder: (context, s) => ExportCard(
                        count: s.stats.total,
                        status: s.export,
                        onExport: () => context.read<ConsoleBloc>().add(const ExportPressed()),
                      ),
                    ).animate().fadeIn(delay: 250.ms, duration: 400.ms).slideY(begin: 0.1, curve: AppMotion.emphasized),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
                  sliver: SliverToBoxAdapter(
                    child: Text('RECENT REPORTS', style: context.text.labelMedium?.copyWith(letterSpacing: 1.4)),
                  ),
                ),
                BlocBuilder<ConsoleBloc, ConsoleState>(
                  buildWhen: (a, b) => a.entries != b.entries || a.loading != b.loading,
                  builder: (context, s) {
                    if (s.loading) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }
                    if (s.entries.isEmpty) return const SliverToBoxAdapter(child: _EmptyReports());
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      sliver: SliverList.separated(
                        itemCount: s.entries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) =>
                            EntryTile(entry: s.entries[i])
                                .animate()
                                .fadeIn(delay: (40 * i.clamp(0, 8)).ms, duration: 350.ms)
                                .slideX(begin: 0.06, delay: (40 * i.clamp(0, 8)).ms, curve: AppMotion.emphasized),
                      ),
                    );
                  },
                ),
                SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 32)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on List<Widget> {
  List<Widget> staggered() => [
    for (final (i, w) in indexed)
      w is Expanded
          ? Expanded(
              child: w.child
                  .animate()
                  .fadeIn(delay: (100 + i * 50).ms, duration: 380.ms)
                  .scale(begin: const Offset(0.92, 0.92), delay: (100 + i * 50).ms, curve: AppMotion.spring),
            )
          : w,
  ];
}

class _EmptyReports extends StatelessWidget {
  const _EmptyReports();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      child: Column(
        children: [
          Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(shape: BoxShape.circle, color: p.accentSoft),
                child: Icon(Icons.inbox_outlined, color: p.accent, size: 32),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -5, duration: 1400.ms, curve: Curves.easeInOut),
          const SizedBox(height: 16),
          Text('No reports yet', style: context.text.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Hand the phone to someone and they’ll show up here the moment they hit submit.',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
