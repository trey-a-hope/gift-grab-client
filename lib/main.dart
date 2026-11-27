import 'dart:async';

import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_grab_client/core/di_container.dart';
import 'package:gift_grab_client/core/logging.dart';
import 'package:gift_grab_client/data/configuration/gap_sizes.dart';
import 'package:gift_grab_client/data/configuration/signal_observer.dart';
import 'package:gift_grab_client/data/constants/globals.dart';
import 'package:gift_grab_client/gift_grab_client_app.dart';
import 'package:gift_grab_client/presentation/cubits/group_refresh/group_refresh.dart';
import 'package:gift_grab_client/presentation/services/modal_service.dart';
import 'package:gift_grab_client/util/window_manager_util.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nakama/nakama.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:universal_platform/universal_platform.dart';
import 'package:signals/signals_flutter.dart';

// TODO (Trey) - Add timeout for clerk auth request
late PackageInfo packageInfo;
void main() async {
  // debugPaintSizeEnabled = true;
  SignalsObserver.instance = SignalObserver(logger);

  WidgetsFlutterBinding.ensureInitialized();
  packageInfo = await PackageInfo.fromPlatform();
  await WindowManagerUtil.init();

  // Initialze Nakama Module Client
  final _ = getNakamaClient(
    host: Globals.nakamaClientHost,
    serverKey: Globals.nakamaClientServerKey,
    httpPort: Globals.nakamaClientHttpPort,
    ssl: UniversalPlatform.isWeb,
  );

  await Hive.initFlutter();

  runApp(
    ClerkAuth(config: Globals.clerkAuthConfig, child: const AppInitializer()),
  );
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final authState = ClerkAuth.of(context, listen: false);
      await configureDependencies(clerkAuthState: authState);

      await _initEnvVars();
      setState(() => _isInitialized = true);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsetsGeometry.all(GapSizes.xlGap.mainAxisExtent),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Lottie.network(
                'https://lottie.host/a470a89f-73ab-4c17-9c93-f41cba57289c/Cs3tJzRAcQ.json',
              ),
            ),
          ),
        ),
      );
    }

    return const MyAppPage();
  }
}

class MyAppPage extends StatelessWidget {
  const MyAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ModalService>(create: (context) => ModalService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<GroupRefreshCubit>(
            create: (context) => GroupRefreshCubit(),
          ),
        ],
        child: const GiftGrabClientApp(),
      ),
    );
  }
}

Future<void> _initEnvVars() async {}
