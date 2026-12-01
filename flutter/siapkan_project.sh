#!/bin/bash
# Membuat project Flutter "gizi_makanan" (Android + iPhone) lalu memasukkan kode aplikasi.
# Jalankan dari Terminal:  bash siapkan_project.sh
set -e
cd "$(dirname "$0")"
if [ ! -d gizi_makanan ]; then
  flutter create --org com.skripsi --project-name gizi_makanan --platforms android,ios gizi_makanan
elif [ ! -d gizi_makanan/ios ]; then
  (cd gizi_makanan && flutter create --org com.skripsi --project-name gizi_makanan --platforms ios .)
fi
cp pubspec.yaml gizi_makanan/
rm -rf gizi_makanan/lib && cp -r lib gizi_makanan/
rm -f gizi_makanan/test/widget_test.dart

# ---------- Android: izin internet + boleh http (server di laptop) ----------
M=gizi_makanan/android/app/src/main/AndroidManifest.xml
grep -q 'android.permission.INTERNET' "$M" || perl -0pi -e 's/<application/<uses-permission android:name="android.permission.INTERNET"\/>\n    <application/' "$M"
grep -q 'usesCleartextTraffic' "$M" || perl -0pi -e 's/<application/<application android:usesCleartextTraffic="true"/' "$M"
perl -0pi -e 's/android:label="gizi_makanan"/android:label="Gizi Makanan"/' "$M"

# ---------- iPhone: izin kamera, galeri, jaringan lokal, dan http ----------
P=gizi_makanan/ios/Runner/Info.plist
PB=/usr/libexec/PlistBuddy
if [ -f "$P" ] && [ -x "$PB" ]; then
  setp() { $PB -c "Delete :$1" "$P" 2>/dev/null || true; $PB -c "Add :$1 $2 $3" "$P"; }
  setp NSCameraUsageDescription string "Kamera dipakai untuk memotret hidangan makanan."
  setp NSPhotoLibraryUsageDescription string "Galeri dipakai untuk memilih foto hidangan makanan."
  setp NSLocalNetworkUsageDescription string "Aplikasi terhubung ke server deteksi di laptop pada jaringan yang sama."
  setp CFBundleDisplayName string "Gizi Makanan"
  $PB -c "Delete :NSAppTransportSecurity" "$P" 2>/dev/null || true
  $PB -c "Add :NSAppTransportSecurity dict" "$P"
  $PB -c "Add :NSAppTransportSecurity:NSAllowsArbitraryLoads bool true" "$P"
  echo "Info.plist iPhone sudah diatur."
fi

cd gizi_makanan
flutter pub get
echo ""
echo "Project siap di folder gizi_makanan."
echo "  Android : buka folder ini di Android Studio, atau jalankan: flutter run"
echo "  iPhone  : lihat PANDUAN.md Bagian D"
