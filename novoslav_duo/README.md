
# Novoslav Duo (Flutter)

Prosty kurs języka **Novoslav** w stylu Duolingo. Wybór alfabetu (łaciński, cyrylica, hebrajski), podstawowe lekcje, punkty XP i zapisywanie postępu.

## Szybki start

1. Zainstaluj Flutter: https://docs.flutter.dev/get-started/install
2. Na Androidzie włącz tryb dewelopera i debugowanie USB.
3. W katalogu projektu:
   ```bash
   flutter pub get
   flutter run
   # aby zbudować .apk (release):
   flutter build apk
   # wynik:
   build/app/outputs/flutter-apk/app-release.apk
   ```

## Struktura

- `lib/main.dart` — start aplikacji
- `lib/screens/` — ekrany (Onboarding, Home, Lesson, Exercise)
- `lib/models/` — modele danych
- `lib/services/` — postęp i logika powtórek
- `assets/data/lessons.json` — zestaw lekcji i ćwiczeń

## Licencja
MIT
