# Audit Performa Rust & Kesiapan Guest Android 16 (Nestbox)

Dokumen ini merangkum audit terhadap source code `nestbox-main.zip` (versi `0.6.4`) serta perubahan yang diterapkan di paket ini.

## 1. Kondisi Bahasa & Kode Saat Ini

Core runtime Nestbox **sudah ditulis dalam Rust** (68 file `.rs` di `runtime/`):
- `runtime/nb-shim/` (`trap.rs` 2.425 baris, `fs.rs` 2.155 baris, `binder.rs`, `net.rs`, `ebpf.rs`)
- `runtime/nb-supervisor/` (`nb-run.rs` 2.327 baris, `broker.rs`, `bpfmaps.rs`, `vintf.rs`, `rompkg.rs`)
- `runtime/nb-binder/` (`lib.rs` 2.038 baris)
- `runtime/nb-abi/`, `runtime/nb-loader/`, `runtime/nb-mem/`

Bagian yang **bukan Rust**:
- `runtime/nb-a32/` (C++ / Dynarmic 32-bit translator: `syscalls.cpp` 60 KB, `ahead.cpp` 31 KB, `thread.cpp` 30 KB, `signals.cpp` 25 KB, `memory.cpp` 22 KB)
- `renderer/` (C++: port `emugl` OpenGL ES + `nb/nb_render.cpp` 15 KB)
- `app/` (Kotlin/Compose: UI, `VmService.kt`, `DisplayActivity.kt`, `ApkCheck.kt`, `Library.kt`)
- `guest/` (komponen AOSP guest, mis. `audio_hw.c` 25 KB)
- `tools/` (script Python untuk build/testing)

## 2. Prioritas Optimasi Rust

1. **Release profile Rust (sudah diterapkan di `runtime/Cargo.toml`)**
   - Sebelumnya: `opt-level = 2`, tanpa `lto`, default `codegen-units = 16`.
   - Sekarang: `opt-level = 3`, `lto = "thin"`, `codegen-units = 1`.
   - Dampak: mengoptimalkan jalur panas (*hot path*) di `nb-shim`, `nb-binder`, dan `nb-supervisor` tanpa mengubah perilaku kode.
2. **Bagian yang layak dioptimasi / dipindah bertahap**
   - `nb-shim/src/fs.rs` & `trap.rs`: kurangi alokasi heap (`String`/`PathBuf`) pada translasi path & syscall yang paling sering dipanggil.
   - `nb-binder/src/lib.rs`: minimalkan copy buffer pada transaksi binder kecil.
   - `app/src/main/java/org/nestbox/app/ApkCheck.kt`: jika import APK besar terasa lambat.
3. **Bagian yang tidak disarankan ditulis ulang ke Rust sekarang**
   - `renderer/` (`emugl`/ANGLE C++): sangat terikat ABI driver GPU & upstream Google.
   - `runtime/nb-a32/` (Dynarmic C++): JIT ARM32->ARM64 jauh lebih efektif dioptimalkan lewat patch Dynarmic.
   - `app/` UI Compose (Kotlin): bukan bottleneck FPS virtual phone.

## 3. Status & Gap Menuju Android 16 (API 36) sebagai Guest

**Host Android 16:** sudah didukung (`compileSdk = 36`, `targetSdk = 36`, 16 KB page alignment di `runtime/.cargo/config.toml`).
**Guest Android 16 (`virtual phone`):** belum tersedia di upstream (saat ini 4.4, 5.1, 7.1, 9, 11, 12, 13).

Perubahan persiapan yang **sudah ditambahkan**:
- Starter device tree di `guest/device/nbox16_arm64/` (`AndroidProducts.mk`, `BoardConfig.mk`, `nbox16_arm64.mk`) dengan target 64-bit arm64 dan `TARGET_MAX_PAGE_SIZE_SUPPORTED := 16384`.
- `Library.androidVersion(36)` di Kotlin sudah memetakan API 36 -> `"16"`.

Gap yang **masih harus diselesaikan sebelum Android 16 Guest bisa boot**:
1. **Build ROM AOSP 16 (`.nbrom`)**: tidak bisa dilakukan di HP atau runner GitHub Actions gratis karena membutuhkan server Linux dengan ~300 GB disk dan RAM besar (lihat `guest/build.sh`).
2. **BPF / `netd` / `tethering` (API 34–36)**: audit `runtime/nb-supervisor/src/bpfmaps.rs` dan `runtime/nb-shim/src/ebpf.rs` agar cocok dengan ukuran struct & map pin Android 16.
3. **VINTF & Kernel Matrix**: verifikasi `runtime/nb-supervisor/src/vintf.rs` terhadap `compatibility_matrix` Android 16.
4. **ART Service & APEX**: `rompkg::precompiled_path` sudah mengantisipasi pembersihan `.odex/.vdex/.art` ala Android 14+, tetapi path APEX flattened di Android 16 tetap perlu diuji saat ROM sudah tersedia.
5. **`RomCatalog.kt`**: sengaja belum ditambahkan entry download `nbox-16-arm64` agar tidak memunculkan link mati sebelum file `.nbrom` tersedia.

## 4. Build APK via GitHub Actions (In-Place Update)

Workflow `.github/workflows/build-apk.yml` sudah ditambahkan dengan:
- `submodules: true` (Dynarmic & Boost) dan cache `build/angle-arm64`
- Auto-increment `versionCode` via `github.run_number` (`-PnbVersionCode=...`)
- Support persistent release keystore dari GitHub Secrets:
  - `KEYSTORE_BASE64`
  - `KEYSTORE_PASSWORD`
  - `KEY_ALIAS`
  - `KEY_PASSWORD`
- Jika secret belum diisi, build otomatis memakai debug keystore.
