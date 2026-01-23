import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

/// 语言设置页面 - 对齐 iOS LanguageSettingsViewController
class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  String _selectedLanguage = 'en';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get current locale
    final locale = Localizations.localeOf(context);
    if (locale.languageCode == 'zh') {
      if (locale.scriptCode == 'Hant' || locale.countryCode == 'HK' || locale.countryCode == 'TW') {
        _selectedLanguage = 'zh_Hant';
      } else {
        _selectedLanguage = 'zh_Hans';
      }
    } else {
      _selectedLanguage = 'en';
    }
  }

  void _selectLanguage(String code) {
    setState(() {
      _selectedLanguage = code;
    });
    
    // Show coming soon message for now
    // TODO: Implement actual locale change via provider
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Language change will take effect after app restart'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final languages = [
      _LanguageData(code: 'en', name: 'English', nativeName: 'English'),
      _LanguageData(code: 'zh_Hans', name: 'Simplified Chinese', nativeName: '简体中文'),
      _LanguageData(code: 'zh_Hant', name: 'Traditional Chinese', nativeName: '繁體中文'),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.myLanguage),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: languages.length,
          itemBuilder: (context, index) {
            final lang = languages[index];
            final isSelected = _selectedLanguage == lang.code;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF007AFF)
                      : Colors.white.withValues(alpha: 0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _selectLanguage(lang.code),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.nativeName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lang.name,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF007AFF),
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LanguageData {
  final String code;
  final String name;
  final String nativeName;

  const _LanguageData({
    required this.code,
    required this.name,
    required this.nativeName,
  });
}
