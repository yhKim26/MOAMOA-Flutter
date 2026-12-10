import 'package:go_router/go_router.dart';

import '../../../features/notice/presentation/pages/notice_list_page.dart';
import 'pages/group_edit_page.dart';
import 'pages/group_form_page.dart';
import 'pages/group_home_page.dart';
import 'pages/group_invite_page.dart';
import 'pages/group_joined_page.dart';
import 'pages/group_list_page.dart';
import 'pages/group_members_page.dart';
import 'pages/group_settings_page.dart';
import 'pages/meeting_shell.dart';

final List<RouteBase> groupRoutes = [
  // 모임 쉘: 헤더·탭바를 공유하는 탭 화면들
  ShellRoute(
    builder: (context, state, child) => MeetingShell(child: child),
    routes: [
      GoRoute(
        path: '/groups/home',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: GroupHomePage()),
      ),
      GoRoute(
        path: '/meetings/:meetingId/notices',
        pageBuilder: (context, state) => NoTransitionPage(
          child: NoticeListPage(
            meetingId: int.parse(state.pathParameters['meetingId']!),
          ),
        ),
      ),
    ],
  ),

  // 쉘 밖 그룹 화면들
  GoRoute(
    path: '/groups/:groupId/members',
    redirect: (_, state) {
      final id = int.tryParse(state.pathParameters['groupId'] ?? '');
      return id == null || id <= 0 ? '/groups' : null;
    },
    builder: (_, state) =>
        GroupMembersPage(groupId: int.parse(state.pathParameters['groupId']!)),
  ),
  GoRoute(
    path: '/groups/settings',
    builder: (context, state) => const GroupSettingsPage(),
  ),
  GoRoute(
    path: '/groups/edit',
    builder: (context, state) => const GroupEditPage(),
  ),
  GoRoute(
    path: '/groups/joined',
    builder: (context, state) => const GroupJoinedPage(),
  ),
  GoRoute(
    path: '/groups/created',
    builder: (context, state) => const GroupInvitePage(created: true),
  ),
  GoRoute(
    path: '/groups/invite',
    builder: (context, state) => const GroupInvitePage(),
  ),
  GoRoute(path: '/groups', builder: (context, state) => const GroupListPage()),
  GoRoute(
    path: '/groups/create',
    builder: (context, state) => const GroupFormPage(isJoining: false),
  ),
  GoRoute(
    path: '/groups/join',
    builder: (context, state) => const GroupFormPage(isJoining: true),
  ),
];
