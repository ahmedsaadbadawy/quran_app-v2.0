import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/constants.dart';
import 'package:quran_app/cubits/change_theme_cubit/change_theme_cubit.dart';
import '../tabs/page_tab.dart';
import '../tabs/ayat_tab.dart';
import '../tabs/reciters_tab/reciters_tab.dart';
import '../widgets/greetings.dart';

class MyHomeView extends StatelessWidget {
  const MyHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: DefaultTabController(
        length: 3,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // Main SliverAppBar that will collapse on scroll
            SliverAppBar(
              // ignore: deprecated_member_use
              backgroundColor: Theme.of(context).colorScheme.background,
              automaticallyImplyLeading: false,
              elevation: 0,
              floating: true, // Appears as soon as the user scrolls up
              pinned: false, // Does not stay visible when fully collapsed
              // Example height
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.all(0),
                title: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      // if (MediaQuery.of(context).size.width > 365)
                      //   const SizedBox(width: 24),
                      Text(
                        'Quran App',
                        style: GoogleFonts.poppins(
                          fontSize:
                              MediaQuery.of(context).size.width < 365 ? 16 : 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).highlightColor,
                        ),
                      ),
                      const Spacer(),
                      // Using BlocBuilder to get the theme state for the icon color
                      BlocBuilder<ChangeThemeCubit, ChangeThemeState>(
                        builder: (context, themeState) {
                          ThemeMode tm = ThemeMode.light;
                          if (themeState is ChangeThemeLight) {
                            tm = ThemeMode.light;
                          } else if (themeState is ChangeThemeDark) {
                            tm = ThemeMode.dark;
                          }
                          return PopupMenuButton<String>(
                            icon: Icon(
                              Icons.menu,
                              color: tm == ThemeMode.dark
                                  ? Colors.white
                                  : const Color.fromARGB(255, 130, 128, 128),
                            ),
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                  value: 'LightMode', child: Text('LightMode')),
                              PopupMenuItem(
                                  value: 'DarkMode', child: Text('DarkMode')),
                            ],
                            onSelected: (value) {
                              if (value == 'LightMode') {
                                BlocProvider.of<ChangeThemeCubit>(context)
                                    .changeTheme(ThemeState.light);
                              } else if (value == 'DarkMode') {
                                BlocProvider.of<ChangeThemeCubit>(context)
                                    .changeTheme(ThemeState.dark);
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Greetings(),
              ),
            ),
            // This SliverAppBar will stay pinned at the top when the main one collapses
            SliverAppBar(
              pinned: true,
              elevation: 0,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              automaticallyImplyLeading: false,
              shape: Border(
                bottom: BorderSide(
                  width: 3,
                  color: const Color(0xFFAAAAAA).withOpacity(.1),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(0),
                child: customTabBar(context),
              ),
            )
          ],
          body: const TabBarView(
            children: [PageTab(), AyatTab(), RecitersTab()],
          ),
        ),
      ),
    );
  }

  TabBar customTabBar(BuildContext context) {
    return TabBar(
      indicatorColor: primary,
      unselectedLabelColor: Theme.of(context).hintColor,
      labelColor: Theme.of(context).highlightColor,
      indicatorWeight: 3,
      indicatorSize: TabBarIndicatorSize.tab,
      tabs: [
        Tab(
          child: Text(
            'Page',
            style: GoogleFonts.poppins(
              fontSize: MediaQuery.of(context).size.width < 365 ? 12 : 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Tab(
          child: Text(
            'Ayat',
            style: GoogleFonts.poppins(
              fontSize: MediaQuery.of(context).size.width < 365 ? 12 : 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Tab(
          child: Text(
            'Reciters',
            style: GoogleFonts.poppins(
              fontSize: MediaQuery.of(context).size.width < 365 ? 12 : 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
