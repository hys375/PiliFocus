import 'package:PiliFocus/common/style.dart';
import 'package:PiliFocus/pages/main/controller.dart';
import 'package:PiliFocus/pages/common/common_page.dart';
import 'package:PiliFocus/services/account_service.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Only construct the account-backed page after sign-in.
class LibraryTab extends StatelessWidget {
  const LibraryTab({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final account = Get.find<AccountService>();
    final theme = Theme.of(context);

    return Obx(() {
      if (account.isLogin.value) {
        return _LibraryContent(child: child);
      }
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text('登录后查看$title', style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Get.toNamed('/loginPage'),
                child: const Text('登录'),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _LibraryContent extends StatefulWidget {
  const _LibraryContent({required this.child});
  final Widget child;
  @override
  State<_LibraryContent> createState() => _LibraryContentState();
}

class _LibraryContentState extends CommonPageState<_LibraryContent> {
  @override
  Widget build(BuildContext context) {
    final main = Get.find<MainController>();
    final scroll = onBuild(
      MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeLeft: true,
        removeRight: true,
        child: widget.child,
      ),
    );
    // All library lists have a trailing safe area. Let them flow behind a floating bar.
    if (!main.useBottomNav || main.floatingNavBar) return scroll;
    final height =
        (main.enableMYBar
            ? Theme.of(context).navigationBarTheme.height ?? 80
            : kBottomNavigationBarHeight) +
        MediaQuery.viewPaddingOf(context).bottom;
    if (!main.hideBottomBar)
      return Padding(
        padding: EdgeInsets.only(bottom: height),
        child: scroll,
      );
    return Obx(() {
      final fraction = main.barOffset != null
          ? 1.0 - main.barOffset!.value / Style.topBarHeight
          : main.showBottomBar!.value
          ? 1.0
          : 0.0;
      return AnimatedPadding(
        duration: Duration(milliseconds: main.barOffset == null ? 250 : 0),
        padding: EdgeInsets.only(bottom: height * fraction),
        child: scroll,
      );
    });
  }
}
