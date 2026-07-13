import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import 'routes.dart';
import 'providers/product_search_provider.dart';
import 'providers/wholesaler_list_provider.dart';
import 'providers/add_wholesaler_provider.dart';
import 'theme/app_theme.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  void toggleLocale() {
    _locale = _locale.languageCode == 'en' ? const Locale('gu') : const Locale('en');
    notifyListeners();
  }

  void setLocale(Locale newLocale) {
    _locale = newLocale;
    notifyListeners();
  }
}

class WholesalePriceFinderApp extends StatelessWidget {
  const WholesalePriceFinderApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ProductSearchProvider()),
        ChangeNotifierProvider(create: (_) => WholesalerListProvider()),
        ChangeNotifierProvider(create: (_) => AddWholesalerProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              return Scaffold(
                backgroundColor: Colors.grey[100],
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: ClipRect(child: child),
                    ),
                  ),
                ),
              );
            },
            
            // Localization Configuration
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('gu'),
            ],

            // Theme Configuration (Custom Minimalist Theme)
            theme: AppTheme.lightTheme,

            // Routing
            initialRoute: AppRoutes.home,
            routes: AppRoutes.routes,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
