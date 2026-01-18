import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/storage_service.dart';
import 'services/journey_service.dart';
import 'services/audio_service.dart';
import 'services/llm_service.dart';
import 'screens/home_screen.dart';
import 'screens/journeys_browser_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize services
  final storage = StorageService();
  await storage.init();

  final journeyService = JourneyService();
  await journeyService.loadJourneys();

  // Initialize LLM service (check if model exists)
  final llmService = LLMService();
  await llmService.init();

  runApp(RecoveryMirrorApp(
    storage: storage,
    journeyService: journeyService,
  ));
}

class RecoveryMirrorApp extends StatelessWidget {
  final StorageService storage;
  final JourneyService journeyService;

  const RecoveryMirrorApp({
    super.key,
    required this.storage,
    required this.journeyService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioService()),
      ],
      child: MaterialApp(
        title: 'Recovery Mirror',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: storage.hasUser()
            ? MainScreen(storage: storage, journeyService: journeyService)
            : OnboardingScreen(
                storage: storage,
                journeyService: journeyService,
                onComplete: () {
                  // Handled by Navigator in onboarding
                },
              ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final StorageService storage;
  final JourneyService journeyService;

  const MainScreen({
    super.key,
    required this.storage,
    required this.journeyService,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(storage: widget.storage, journeyService: widget.journeyService),
      JourneysBrowserScreen(storage: widget.storage, journeyService: widget.journeyService),
      ProgressScreen(storage: widget.storage),
      SettingsScreen(storage: widget.storage),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Journeys',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Progress',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
