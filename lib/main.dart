import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/home/data/home_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final dio = ApiClient.create(tokenStorage);
  final authRepository = AuthRepository(dio, tokenStorage);
  final homeRepository = HomeRepository(dio);
  final authBloc = AuthBloc(authRepository)..add(const AuthCheckRequested());

  runApp(
    App(
      authRepository: authRepository,
      homeRepository: homeRepository,
      authBloc: authBloc,
    ),
  );
}

class App extends StatefulWidget {
  const App({
    super.key,
    required this.authRepository,
    required this.homeRepository,
    required this.authBloc,
  });

  final AuthRepository authRepository;
  final HomeRepository homeRepository;
  final AuthBloc authBloc;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(widget.authBloc);
  }

  @override
  void dispose() {
    _appRouter.dispose();
    widget.authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: widget.authRepository),
        RepositoryProvider<HomeRepository>.value(value: widget.homeRepository),
      ],
      child: BlocProvider<AuthBloc>.value(
        value: widget.authBloc,
        child: MaterialApp.router(
          title: 'Flutter BLoC Template',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          routerConfig: _appRouter.router,
        ),
      ),
    );
  }
}
