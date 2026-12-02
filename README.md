# Zhplys

Spotify pribadi yang memutar audio streaming dari link YouTube.

## Fitur

- Tambah lagu via link YouTube (metadata otomatis)
- Library lokal (Hive)
- Player lengkap + Mini Player
- Background playback + media notification
- Playlist (buat, rename, hapus, play all)
- Shuffle & Repeat (off/all/one)
- Recently Played
- Favorit
- Pencarian lokal
- Tema gelap/terang

## Design DNA: Quiet Alive

- Satu aksen (`#C8E600`) hanya untuk elemen interaktif
- Konten (thumbnail) adalah bintang
- Background solid gelap
- Animasi hanya merespons interaksi

## Menjalankan

```bash
flutter pub get
flutter run
```

## Build APK

Gunakan GitHub Actions workflow yang sudah disiapkan, atau:

```bash
flutter build apk --release
```
