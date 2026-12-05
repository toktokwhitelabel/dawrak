import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

void showAppSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.ink,
        duration: const Duration(seconds: 3),
      ),
    );
}
