# Equipment Scanner

Cross-platform (iOS / Android) Flutter app that:

- Scans **GS1** and **UDI** barcodes (e.g. Data Matrix, Code 128) with the device camera
- Parses **GTIN**, **expiry (AI 17)**, **lot (AI 10)**, and **serial (AI 21)** when present
- Looks up **manufacturer** and **device** fields from [openFDA GUDID](https://open.fda.gov/apis/device/udi/) when online
- Caches results in a local **SQLite** database for use when offline

## Run

```bash
cd equipment_scanner
flutter pub get
flutter run
```

Data is for identification assistance only; follow your org’s policies and the openFDA terms of use.

## Tests

```bash
flutter test
flutter analyze
```
