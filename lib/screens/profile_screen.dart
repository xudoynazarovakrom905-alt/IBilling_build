import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ibilling/app_images.dart';
import 'package:ibilling/screens/contracts/home/the_most_top_design.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String selectedLanguage = 'en';

  final Color backgroundColor = const Color.fromRGBO(20, 20, 22, 1);
  final Color cardColor = const Color.fromRGBO(40, 40, 43, 1);
  final Color accentColor = const Color.fromRGBO(22, 127, 112, 1);

  // Barcha tarjimalar
  final Map<String, Map<String, String>> translations = {
    'uz': {
      'profile': 'Profil',
      'date': "Tug'ilgan sana:",
      'phone': 'Telefon raqami:',
      'email': 'E-mail:',
      'language': 'Tilni tanlang',
      'cancel': 'Bekor qilish',
      'done': 'Tayyor',
      'job': 'Grafik dizayner • IQ Education',
    },
    'ru': {
      'profile': 'Профиль',
      'date': 'Дата рождения:',
      'phone': 'Номер телефона:',
      'email': 'Электронная почта:',
      'language': 'Выберите язык',
      'cancel': 'Отмена',
      'done': 'Готово',
      'job': 'Графический дизайнер • IQ Education',
    },
    'en': {
      'profile': 'Profile',
      'date': 'Date of birth:',
      'phone': 'Phone number:',
      'email': 'E-mail:',
      'language': 'Choose a language',
      'cancel': 'Cancel',
      'done': 'Done',
      'job': 'Graphic designer • IQ Education',
    },
  };

  String getText(String key) {
    return translations[selectedLanguage]?[key] ?? key;
  }

  String get selectedLanguageName {
    if (selectedLanguage == 'uz') return "O'zbek (Lotin)";
    if (selectedLanguage == 'ru') return 'Русский';
    return 'English (USA)';
  }

  String get selectedFlag {
    if (selectedLanguage == 'uz') return '🇺🇿';
    if (selectedLanguage == 'ru') return '🇷🇺';
    return '🇺🇸';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          SafeArea(child: TheMostTopDesign(titles: getText('profile'))),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(right: 12, left: 12, top: 15),
                child: Column(
                  children: [
                    // Profile card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile header
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Container(
                                  color: Color.fromRGBO(42, 42, 45, 1),
                                  child: SvgPicture.asset(
                                    AppImages.vector,
                                    color: Color.fromRGBO(0, 167, 149, 1),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Otabek Abdusamatov',
                                      style: TextStyle(
                                        color: Color.fromRGBO(22, 127, 112, 1),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      getText('job'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Date
                          _profileInfo(
                            title: getText('date'),
                            value: '16.09.2001',
                          ),

                          const SizedBox(height: 12),

                          // Phone
                          _profileInfo(
                            title: getText('phone'),
                            value: '+998 97 721 06 89',
                          ),

                          const SizedBox(height: 12),

                          // Email
                          _profileInfo(
                            title: getText('email'),
                            value: 'predatorhunter041@gmail.com',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Language button
                    GestureDetector(
                      onTap: _showLanguageDialog,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                selectedLanguageName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),

                            Text(
                              selectedFlag,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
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
    );
  }

  // Profile information
  Widget _profileInfo({required String title, required String value}) {
    return Row(
      children: [
        const SizedBox(width: 12),

        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$title ',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),

                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: Color.fromRGBO(170, 170, 170, 1),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Language dialog
  void _showLanguageDialog() {
    String temporaryLanguage = selectedLanguage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            String dialogText(String key) {
              return translations[temporaryLanguage]?[key] ?? key;
            }

            return Dialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dialogText('language'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Uzbek
                    _languageOption(
                      flag: '🇺🇿',
                      language: "O'zbek (Lotin)",
                      selected: temporaryLanguage == 'uz',
                      onTap: () {
                        dialogSetState(() {
                          temporaryLanguage = 'uz';
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    // Russian
                    _languageOption(
                      flag: '🇷🇺',
                      language: 'Русский',
                      selected: temporaryLanguage == 'ru',
                      onTap: () {
                        dialogSetState(() {
                          temporaryLanguage = 'ru';
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    // English
                    _languageOption(
                      flag: '🇺🇸',
                      language: 'English (USA)',
                      selected: temporaryLanguage == 'en',
                      onTap: () {
                        dialogSetState(() {
                          temporaryLanguage = 'en';
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                dialogText('cancel'),
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedLanguage = temporaryLanguage;
                              });

                              Navigator.pop(context);
                            },
                            child: Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                dialogText('done'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Language option
  Widget _languageOption({
    required String flag,
    required String language,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(flag, style: const TextStyle(fontSize: 18)),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              language,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),

          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? accentColor : Colors.grey,
                width: 2,
              ),
            ),
            child: selected
                ? Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
