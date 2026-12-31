import 'package:PiliFocus/common/assets.dart';
import 'package:PiliFocus/common/constants.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Align(
      alignment: const Alignment(0, -0.25),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    Assets.logo,
                    width: 44,
                    height: 44,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      Constants.appName,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Material(
                color: colors.primaryContainer.withValues(alpha: 0.35),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: colors.primary.withValues(alpha: 0.24),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => Get.toNamed('/search'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: colors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '搜索视频、UP 主、BV 号或链接',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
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
