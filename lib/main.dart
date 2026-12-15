
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth.dart';
import 'screens/auth_screen.dart';
import 'screens/clubs.dart';
import 'screens/dashboard.dart';
import 'screens/fixtures.dart';
import 'screens/market.dart';
import 'screens/matches.dart';
import 'screens/squad.dart';
import 'screens/tactics.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthState(),
        ),
        ChangeNotifierProxyProvider<AuthState, ClubState>(
          create: (_) => ClubState(),
          update: (_, auth, club) {
            club!.attachUser(auth.uid, auth.email);
            return club;
          },
        ),
      ],
      child: const FootballApp(),
    ),
  );
}

class FootballApp extends StatelessWidget {
  const FootballApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football Manager',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const RootGate(),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();

    if (auth.loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: AppBackground(
          child: Center(
            child: UclLogo(size: 72),
          ),
        ),
      );
    }

    if (auth.email == null) {
      return const AuthScreen();
    }

    return const HomeShell();
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(onMatches: () => setState(() => _index = 3)),
      const SquadScreen(),
      const TacticsScreen(),
      const MatchesScreen(),
      const ClubsScreen(),
      const MarketScreen(),
      const FixturesScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(
        child: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SideNav(
                index: _index,
                onTap: (i) => setState(() => _index = i),
                items: const [
                  NavItem(Icons.home_rounded, 'Home'),
                  NavItem(Icons.groups_rounded, 'Squad'),
                  NavItem(Icons.sports_soccer, 'Lineup'),
                  NavItem(Icons.calendar_month_rounded, 'Matches'),
                  NavItem(Icons.shield_rounded, 'Clubs'),
                  NavItem(Icons.swap_horiz_rounded, 'Market'),
                  NavItem(Icons.emoji_events_rounded, 'UCL'),
                ],
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(
                    key: ValueKey(_index),
                    child: pages[_index],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
