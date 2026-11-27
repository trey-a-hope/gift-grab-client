import 'package:gift_grab_client/data/configuration/app_routes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_gate/phone_gate.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class GiftGrabClientApp extends StatelessWidget {
  final _font = GoogleFonts.aBeeZee;

  const GiftGrabClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = appRouter(context);

    return ShadApp.router(
      debugShowCheckedModeBanner: false,
      theme: ShadThemeData(
        brightness: Brightness.light,
        colorScheme: const ShadNeutralColorScheme.light(),
        textTheme: ShadTextTheme.fromGoogleFont(_font),
      ),
      darkTheme: ShadThemeData(
        brightness: Brightness.dark,
        colorScheme: const ShadNeutralColorScheme.dark(),
        textTheme: ShadTextTheme.fromGoogleFont(_font),
      ),
      // themeMode: ThemeMode.dark,
      title: 'Gift Grab',
      routerConfig: router,
      builder: (context, child) =>
          PhoneGate(size: MediaQuery.sizeOf(context), child: child!),
    );
  }
}
