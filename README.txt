IBilling source bundle

This source bundle was assembled from the Dart files, pubspec details, and SVG assets already supplied for IBilling.

Included:
- 34 Dart source files
- 23 supplied SVG icons
- pubspec.yaml with the project's supplied dependencies

Integration corrections made:
- ContractsScreen now uses the single ContractsBloc provided in main.dart instead of creating a second independent Bloc.
- Load More now reveals all remaining contracts/invoices after one press, rather than requiring repeated presses.
- AppImages.activeTime now points to the actual uploaded filename active_time.svg.

Run from the existing Flutter project folder:
  flutter pub get
  flutter run

Important verification note:
The Flutter SDK is not installed in this build environment, so flutter analyze, pub get, and an emulator build could not be run here. The archive contains the app's lib/, assets/, and pubspec.yaml source bundle; it does not replace the existing Android/iOS platform folders or signing configuration.
