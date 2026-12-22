import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:home/theme/theme.dart';
import 'package:passwords/bloc/app_bloc/app_bloc.dart';
import 'package:passwords/router/router.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:passwords/util/debouncer.dart';
import 'package:passwords/util/totp.dart';

enum _PasswordCopyOption { username, password, totp }

@RoutePage()
class PasswordsScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<PasswordsScreen> createState() => _PasswordsScreenState();
}

class _PasswordsScreenState extends State<PasswordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 300);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passwords')),
      body: Column(
        children: [
          Padding(
            padding: .fromLTRB(
              context.tokens.spaceLg,
              context.tokens.spaceLg,
              context.tokens.spaceLg,
              0,
            ),
            child: AppTextField(
              controller: _searchController,
              label: 'Search passwords',
              textInputAction: TextInputAction.search,
              onChanged: (_) => _debouncer.run(() => setState(() {})),
            ),
          ),
          Expanded(
            child: BlocBuilder<AppBloc, AppState>(
              builder: (context, state) {
                if (state is! UnlockedAppState) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Filter on URLs for now
                final filtered = state.passwords.where((password) {
                  final query = _searchController.text.toLowerCase();
                  if (query.isEmpty) return true;
                  return password.url.toLowerCase().contains(query);
                }).toList();

                return ListView.separated(
                  padding: .all(context.tokens.spaceLg),
                  itemCount: filtered.length,
                  separatorBuilder: (context, _) =>
                      SizedBox(height: context.tokens.spaceSm),
                  itemBuilder: (context, index) {
                    final password = filtered[index];

                    return AppListTile(
                      key: ValueKey(password.id),
                      onTap: () => context.router.push(
                        AddPasswordRoute(entry: password),
                      ),
                      onLongPress: () async {
                        final confirm = await AppDialogs.confirm(
                          context,
                          title: 'Delete password',
                          message:
                              'Are you sure you want to delete this password?',
                        );

                        if (confirm != true || !context.mounted) return;

                        context.read<AppBloc>().add(
                          AppDeletePasswordEvent(id: password.id),
                        );
                      },
                      title: password.url,
                      subtitle: password.username,
                      leading: Icon(
                        Icons.language,
                        color: context.colors.primary,
                      ),
                      trailing: PopupMenuButton<_PasswordCopyOption>(
                        clipBehavior: .antiAlias,
                        tooltip: 'Copy username or password',
                        icon: const Icon(Icons.copy),
                        color: context.colors.surfaceContainerLow,
                        surfaceTintColor: Colors.transparent,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(context.tokens.radiusMd),
                        ),
                        menuPadding: .zero,
                        borderRadius: .circular(context.tokens.radiusMd),
                        onSelected: (option) async {
                          try {
                            final value = switch (option) {
                              .username => password.username,
                              // Need to add set clipboard data as password
                              .password => password.password,
                              .totp => TOTP.generateTotp(password.totpSecret),
                            };

                            await Clipboard.setData(ClipboardData(text: value));

                            if (!context.mounted) return;

                            AppSnackbar.success(
                              context,
                              'Copied ${option.name}',
                            );
                          } catch (_) {
                            AppSnackbar.error(
                              context,
                              'Failed to copy ${option.name}',
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: .username,
                            child: Text('Copy username'),
                          ),
                          const PopupMenuItem(
                            value: .password,
                            child: Text('Copy password'),
                          ),
                          if (password.totpSecret.isNotEmpty)
                            const PopupMenuItem(
                              value: .totp,
                              child: Text('Copy TOTP'),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.router.push(AddPasswordRoute()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
