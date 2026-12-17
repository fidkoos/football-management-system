import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth.dart';
import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/club_picker.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
        // The game state follows the signed-in user: it loads/saves their progress in Firestore.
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

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(child: Center(child: UclLogo(size: 72))),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final ready = context.select<ClubState, bool>((s) => s.ready);
    final chosen = context.select<ClubState, bool>((s) => s.clubChosen);

    if (auth.loading) return const _Splash();
    if (auth.email == null) return const AuthScreen();
    if (!ready) return const _Splash(); // loading the saved game from Firestore
    if (!chosen) return const ClubPickerScreen(first: true); // new player: choose a club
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
    final clubName = context.select<ClubState, String>((s) => s.clubName);

    final pages = <Widget>[
      DashboardScreen(onMatches: () => setState(() => _index = 3)),
      const SquadScreen(),
      const TacticsScreen(),
      const MatchesScreen(),
      const ClubsScreen(),
      const MarketScreen(),
      const FixturesScreen(),
      ClubPickerScreen(first: false, onChosen: () => setState(() => _index = 0)),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(
        child: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SideNav(
                club: clubName,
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
                  NavItem(Icons.flag_rounded, 'My Club'),
                ],
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}