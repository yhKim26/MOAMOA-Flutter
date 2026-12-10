import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/current_group.dart';
import '../providers/group_providers.dart';
import '../widgets/group_design.dart';
import '../widgets/group_icon.dart';
import '../widgets/group_mark.dart';

/// 모임 화면 쉘. 헤더·탭바를 고정하고 탭 콘텐츠를 [child] 위치에 렌더합니다.
class MeetingShell extends StatelessWidget {
  const MeetingShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _MeetingHeader(),
            Expanded(child: child),
            const _MeetingTabs(),
          ],
        ),
      ),
    );
  }
}

class _MeetingHeader extends ConsumerWidget {
  const _MeetingHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(groupProvider.select((s) => s.currentGroup));
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          _HeaderButton(
            icon: 'home_back',
            size: 36,
            iconSize: 18,
            label: '내 모임 목록',
            onPressed: () => context.go('/groups'),
          ),
          const SizedBox(width: 10),
          GroupMark(
            name: current?.group.name ?? '',
            size: 36,
            photo: null,
            backgroundColor: GroupDesign.darkRaised,
            cornerRadius: 12,
            textStyle: GroupDesign.body.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              current?.group.name ?? '모임 홈',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GroupDesign.heading,
            ),
          ),
          const SizedBox(width: 8),
          const _HeaderButton(icon: 'home_bell', label: '알림 · 준비 중'),
          if (current?.canManageGroup ?? false) ...[
            const SizedBox(width: 8),
            _HeaderButton(
              icon: 'home_gear',
              label: '모임 설정',
              onPressed: () => context.push('/groups/settings'),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.size = 40,
    this.iconSize = 20,
  });

  final double size;
  final double iconSize;
  final String icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: SizedBox(
      width: size,
      height: size,
      child: IconButton(
        style: IconButton.styleFrom(
          backgroundColor: GroupDesign.fill,
          disabledBackgroundColor: GroupDesign.fill,
        ),
        onPressed: onPressed,
        icon: GroupIcon(icon, size: iconSize),
      ),
    ),
  );
}

class _MeetingTabs extends ConsumerWidget {
  const _MeetingTabs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = ref.watch(
      groupProvider.select((s) => s.currentGroup?.group.id),
    );
    final location = GoRouterState.of(context).matchedLocation;

    return Container(
      height: 64,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GroupDesign.fill)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      child: Row(
        children: [
          _MeetingTab(
            icon: 'home',
            label: '홈',
            isSelected: location == '/groups/home',
            onTap: () => context.go('/groups/home'),
          ),
          _MeetingTab(
            icon: 'home_calendar',
            label: '일정',
            isSelected: location.contains('/schedules'),
            onTap: groupId != null
                ? () => context.push('/meetings/$groupId/schedules')
                : null,
            tooltip: groupId == null ? '모임을 선택해주세요' : '일정',
          ),
          _MeetingTab(
            icon: 'home_megaphone',
            label: '공지',
            isSelected: location.contains('/notices'),
            onTap: groupId != null
                ? () => context.go('/meetings/$groupId/notices')
                : null,
            tooltip: groupId == null ? '모임을 선택해주세요' : '공지',
          ),
          const _MeetingTab(
            icon: 'wallet',
            label: '회비',
            tooltip: '회비 · 준비 중',
          ),
          const _MeetingTab(
            icon: 'home_user',
            label: '내 정보',
            tooltip: '내 정보 · 준비 중',
          ),
        ],
      ),
    );
  }
}

class _MeetingTab extends StatelessWidget {
  const _MeetingTab({
    required this.icon,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.tooltip,
  });

  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final String? tooltip;

  Color get _color => isSelected ? GroupDesign.ink : GroupDesign.muted;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: isSelected,
      enabled: onTap != null || isSelected,
      child: Tooltip(
        message: tooltip ?? label,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GroupIcon(icon, size: 24, color: _color),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: GroupDesign.tab.copyWith(color: _color),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
