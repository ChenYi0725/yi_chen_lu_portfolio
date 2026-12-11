import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:yi_chen_lu_protfolio/page/about_page.dart';
import 'package:yi_chen_lu_protfolio/page/assistant_page.dart';
import 'package:yi_chen_lu_protfolio/page/contact_page.dart';
import 'package:yi_chen_lu_protfolio/page/dance_page.dart';
import 'package:yi_chen_lu_protfolio/page/home_page.dart';
import 'package:yi_chen_lu_protfolio/page/opera_page.dart';
import 'package:yi_chen_lu_protfolio/page/paperwork_page.dart';
import 'package:yi_chen_lu_protfolio/page/resume_page.dart';
import 'package:yi_chen_lu_protfolio/page/theatre_page.dart';

GoRoute _noTransitionRoute(String path, WidgetBuilder builder) => GoRoute(
  path: path,
  pageBuilder: (context, state) =>
      NoTransitionPage<void>(key: state.pageKey, child: builder(context)),
);

final GoRouter router = GoRouter(
  routes: [
    _noTransitionRoute('/', (context) => HomePageWrapper()),
    _noTransitionRoute('/theatre', (context) => TheatrePage()),
    _noTransitionRoute('/opera', (context) => OperaPage()),
    _noTransitionRoute('/dance', (context) => DancePage()),
    _noTransitionRoute('/assistant', (context) => AssistantPage()),
    _noTransitionRoute('/paperwork', (context) => PaperworkPage()),
    _noTransitionRoute('/about', (context) => AboutPage()),
    _noTransitionRoute('/contact', (context) => ContactPage()),
    _noTransitionRoute('/resume', (context) => ResumePage()),
  ],
);
