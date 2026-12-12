import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_event.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../data/home_repository.dart';
import 'bloc/home_bloc.dart';
import 'bloc/home_event.dart';
import 'bloc/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (BuildContext context) => HomeBloc(
        context.read<HomeRepository>(),
      )..add(const HomeItemsRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final userName = context.select<AuthBloc, String?>(
      (AuthBloc bloc) => switch (bloc.state) {
        AuthAuthenticated(:final user) => user.name,
        _ => null,
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(userName == null ? 'Home' : 'Hello, $userName'),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: BlocConsumer<HomeBloc, HomeState>(
        listenWhen: (HomeState previous, HomeState current) =>
            current.status == HomeStatus.loaded &&
            current.errorMessage != null &&
            current.errorMessage != previous.errorMessage,
        listener: (BuildContext context, HomeState state) {
          final message = state.errorMessage;
          if (message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (BuildContext context, HomeState state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == HomeStatus.failure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      state.errorMessage ?? 'Something went wrong.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        context
                            .read<HomeBloc>()
                            .add(const HomeItemsRequested());
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final bloc = context.read<HomeBloc>();
              final done = bloc.stream.firstWhere(
                (HomeState next) => next != state,
              );
              bloc.add(const HomeItemsRefreshed());
              await done;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.items.length,
              itemBuilder: (BuildContext context, int index) {
                final item = state.items[index];
                return CheckboxListTile(
                  value: item.isCompleted,
                  onChanged: (_) {
                    context.read<HomeBloc>().add(HomeItemToggled(item.id));
                  },
                  title: Text(
                    item.title,
                    style: TextStyle(
                      decoration: item.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Text(item.subtitle),
                  controlAffinity: ListTileControlAffinity.leading,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
