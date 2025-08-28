import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/surah_service.dart';
import '../../widgets/detail_view_dropdown_menu.dart';
import 'surah_container_with_audio_slider.dart';

class ReciterDetailScreen extends StatelessWidget {
  final Map<String, String> reciter;

  const ReciterDetailScreen({super.key, required this.reciter});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.background,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Row(children: [
          const DetailViewDropdownMenu(
              //listofSurah: listofSurah, surahNum: surahNum
              ),
          const Spacer(),
          Text(
            reciter["name"]!,
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ]),
      ),
      body: Padding(
        padding:
            const EdgeInsets.only(left: 15, right: 15, top: 20, bottom: 20),
        child: FutureBuilder(
          future: SurahService().getAllSurahs(),
          builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
            if (!snapshot.hasData) {
              //print('snapshot = ${snapshot.error}');
              return Container();
            } else {
              return ListView.separated(
                itemBuilder: (BuildContext context, int index) {
                  return Padding(
                    padding: const EdgeInsetsGeometry.symmetric(vertical: 16),
                    child: SurahContainerWithAudioSlider(
                        surahModel: snapshot.data[index],
                        audioUrl:
                            "https://cdn.islamic.network/quran/audio-surah/128/${reciter["identifier"]!}/${index + 1}.mp3"),
                  );
                },
                itemCount: snapshot.data.length,
                separatorBuilder: (BuildContext context, int index) {
                  return Divider(
                      color: const Color(0xFF7B80AD).withOpacity(.3));
                },
              );
            }
          },
        ),
      ),
    );
  }
}
