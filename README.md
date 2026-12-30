# 🌙 Tadabbur Daily

**Méditation quotidienne du Coran avec tafsir, journal de réflexion et audio**

Application Flutter pour méditer un verset chaque jour, avec journal personnel et rappels quotidiens.

## ✨ Fonctionnalités

- 📖 **Verset du jour**, avec choix parmi les 114 sourates
- ✈️ **Lecture hors ligne** : texte arabe, traductions FR/EN, notes et tafsir français embarqués
- 📚 **Tafsir** : Al-Mukhtasar en français dans l'application (mode FR), lien vers Quran.com
- 🔖 **Notes de traduction**, avec appels de note discrets
- 🔊 **Audio** (Mishary Alafasy), connexion nécessaire
- 📝 **Journal** : ce qui m'a marqué, comment je m'y identifie, mon du'a
- 👁️ **Écran de relecture** d'une méditation, séparé de la modification
- 🔥 **Statistiques** : série, total, graphique sur 7 jours, historique par mois
- ⭐ **Favoris groupés par sourate**, retrait par glissement avec annulation
- 🔗 **Partage**, 🔔 **notifications**, 🌓 **thème clair/sombre**, 🌐 **FR/EN**
- 💾 **Données locales** (Hive), export PDF, nettoyage (+90 jours), suppression totale

## 🚀 Installation

Prérequis : Flutter 3.11.1 ou supérieur, Android SDK ou Xcode.

```bash
git clone <repository-url>
cd tadabbur_daily
flutter pub get
flutter run
```

Signature Android : créer `android/key.properties` (ne jamais le commiter).

```properties
keyAlias=my-key-alias
keyPassword=***
storeFile=key.jks
storePassword=***
```

## 📥 Données embarquées

Les fichiers de `assets/` sont versionnés. Pour les actualiser avant une publication :

```bash
dart run tool/download_quran.dart    # assets/quran/
dart run tool/download_tafsir.dart   # assets/tafsir/fr/
```

`download_quran.dart` lit les noms des sourates dans `tool/surahs_api.json`
(réponse de `https://api.alquran.cloud/v1/surah`). Résultat attendu : 6236 versets.

## 📜 Sources et conditions

Texte tiré de [QuranEnc.com](https://quranenc.com) :

- Traduction française : Muhammad Hamidullah, version 1.0.5
- Traduction anglaise : Saheeh International (`english_saheeh`), version à compléter
- Tafsir : traduction française d'Al-Mukhtasar, Centre d'études coraniques (Tafsir), version 1.0.0

Audio : Al Quran Cloud (Mishary Alafasy).

Conditions : texte intégral et non modifié, source et version affichées, contenu gratuit,
dernière version reprise avant chaque publication.

## 🏗️ Architecture

```
lib/
├── main.dart
├── models/            # verse.dart, journal_entry.dart
├── screens/           # home, dashboard, journal, entry_view, favorites, settings
├── services/          # quran, local_quran, tafsir, storage, notification, export, language_provider
├── utils/format.dart  # dates et langue
└── widgets/           # french_tafsir_section, translation_notes, translation_text
assets/
├── quran/             # 1.json à 114.json + surahs.json
└── tafsir/fr/         # 1.json à 114.json
tool/                  # scripts de téléchargement
```

## 📦 Dépendances principales

hive_flutter, google_fonts, just_audio, flutter_local_notifications, timezone,
share_plus, url_launcher, fl_chart, shimmer, http (scripts).

## 🧪 Qualité

```bash
flutter analyze
flutter test
dart format lib test tool
```

## 📱 Build

```bash
flutter build appbundle --release   # Google Play
flutter build ios --release         # puis Xcode : ios/Runner.xcworkspace
```

## 📝 Licence

Code propriétaire, tous droits réservés. Les textes restent soumis aux conditions de leurs sources.
