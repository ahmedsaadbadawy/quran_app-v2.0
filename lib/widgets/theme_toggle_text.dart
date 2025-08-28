import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../constants.dart';
import '../cubits/change_theme_cubit/change_theme_cubit.dart';

class ThemeToggleText extends StatelessWidget {
  const ThemeToggleText({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChangeThemeCubit, ChangeThemeState>(
      builder: (context, themeState) {
        String toggleText;
        Color textColor;

        // Check the type of the state to determine the theme and text
        if (themeState is ChangeThemeLight) {
          toggleText = 'Dark Mode';
          textColor = Colors.black;
        } else if (themeState is ChangeThemeDark) {
          toggleText = 'Light Mode';
          textColor = primary;
        } else {
          // This handles the initial state or any other unexpected state
          toggleText = 'Toggle Theme';
          textColor = Colors.grey;
        }

        return GestureDetector(
          onTap: () {
            // Get the ChangeThemeCubit instance and call the changeTheme method
            final changeThemeCubit = BlocProvider.of<ChangeThemeCubit>(context);

            // Toggle the theme based on the current state
            if (themeState is ChangeThemeLight) {
              changeThemeCubit.changeTheme(ThemeState.dark);
            } else {
              changeThemeCubit.changeTheme(ThemeState.light);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              toggleText,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}
