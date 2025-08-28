import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/reciters_list.dart';
import 'reciter_detail_screen.dart';

class RecitersTab extends StatelessWidget {
  const RecitersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemBuilder: (context, index) {
        return GestureDetector(
          child: Container(
            padding:
                const EdgeInsets.only(left: 16, right: 16, top: 20, bottom: 20),
            child: Center(
              child: Text(
                '${recitersList[index]['name']}',
                style: GoogleFonts.cairo(
                  color: const Color(0xFF6918B4),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ReciterDetailScreen(reciter: recitersList[index]),
              )),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return Divider(color: const Color(0xFF7B80AD).withOpacity(.3));
      },
      itemCount: recitersList.length,
    );
  }
}
