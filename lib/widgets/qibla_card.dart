import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:quran_app/widgets/tasbeh_card.dart';
 // 👈 the full page with QiblaCompass

class QiblaCard extends StatelessWidget {
  const QiblaCard({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        final snackBar = SnackBar(
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          content: AwesomeSnackbarContent(
              title: 'Tez orada',
              message: "Qiblani aniqlash imkoni qo'shiladi",
              contentType: ContentType.warning
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      },
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.teal,
          borderRadius: BorderRadius.circular(16),

        ),
        child: const Center(
          child: Text(
            'Qiblani ko‘rsatish',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),

        ),
      ),
    );
  }
}

