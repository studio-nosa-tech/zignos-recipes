# zignos-recipes

ZIGNOS のレシピツリー(Gentoo の gentoo/gentoo リポジトリ相当)。

## コミュニティ

質問は [Discord](https://discord.gg/YSVZM5jH75) または
[ZIGNOS フォーラム](https://github.com/studio-nosa-tech/zignos/discussions)、
レシピの不具合は [Issue](https://github.com/studio-nosa-tech/zignos-recipes/issues) へ。

## チャンネル構成

レシピツリーは3つのリリースチャンネルを持つ。各チャンネルは同じ
`core/` / `main/` / `desktop/` 構造を持つ。

```
zignos-recipes/
├── stable/{core,main,desktop}     # 安定版。既定。stage3 に同梱
├── testing/{core,main,desktop}    # 次期 stable の検証。Live ISO のベース
└── unstable/{core,main,desktop}   # 開発中の最新版
```

| チャンネル | パッケージ数 | 内容 |
|---|---|---|
| `stable/` | **452** | 安定版。`zpkg` の既定。stage3 に同梱 |
| `testing/` | **462** | stable 候補。まずここで検証する。Live ISO のベース |
| `unstable/` | **462** | 開発中。破壊的変更を含み得る |
| **合計** | **1376** | stable は LTS 系列、testing/unstable は新しい依存を含む |

`core/` と `main/` はチャンネル間で同じ内容を基本とする。ただし **`core/linux`
はチャンネルごとに系列が分岐**する: stable は Linux LTS、testing は最新安定版、
unstable は mainline / RC。**`desktop/` も分岐**し、stable は LTS/旧安定系列、
testing は最新安定版、unstable は RC / beta / git snapshot を含む挑戦的な構成になる。

変更は必ず **Unstable → Testing → Stable** の順に検証する。Stable は LTS
ブランチのため、Testing の最新版をそのまま入れるのではなく、検証済みの
変更を LTS へバックポートする。逆流はさせない。

各チャンネル内の内訳:

| カテゴリ | stable | testing / unstable | 内容 |
|---|---|---|---|
| `core/` | **78** | **78** | ベースシステム + ビルドツール一式(base.list の大半) |
| `main/` | **113** | **115** | CLI・システム管理パッケージ + firmware(好みで追加インストール) |
| `desktop/` | **261** | **269** | GUI(KDE Plasma 6 / KF6 / Qt6 / Xwayland+GLX / Mesa / PipeWire / plasma-nm / powerdevil / UDisks2 / KDE アプリ / Spectacle / kio-extras / Flatpak + xdg-desktop-portal / Tessa) |
| **合計** | **452** | **462** | うち **39 が `zignos-build/base.list` のトップレベル** |

`base.list` はトップレベルだけを列挙する(Gentoo の `@system` 相当の最小構成)。
依存と makedepends は zpkg が解決して自動で入れる。sudo / doas / SSH / エディタは
すべて任意インストール。

### core/(78)

autoconf bash bc binutils bison bubblewrap busybox bzip2 ca-certificates chrony cmake coreutils dbus
dhcpcd diffutils doas e2fsprogs eudev elfutils file findutils flex gawk gcc gdbm gettext gperf
glibc gmp go grep groff grub gzip inetutils initscripts initramfs kbd kmod libcap
libevent libffi libpipeline libxcrypt linux linux-headers linux-pam m4 make
man-db man-pages meson mpc mpdecimal mpfr ncurses ninja openrc openssh
openssl patch pcre2 perl pkgconf procps python3 readline sed shadow tar
texinfo tzdata util-linux xz zlib zpkg zstd

### main/(stable 113 / testing 115 / unstable 115)

curl expat fastfetch git htop iproute2 less libmnl nano rsync sudo tmux vim wget which
dmidecode dosfstools efibootmgr efivar iw jq libnl libpcap lshw linux-firmware lsof ncdu pciutils
smartmontools socat strace sysstat tcpdump tree unzip wpa_supplicant zip

networkmanager networkmanager-wifi
# CLI tools added in M30 (network / build / archive / monitoring)
ethtool iputils iperf mtr nmap whois
automake ccache fzf github-cli libtool lua sqlite
7zip brotli entr lz4 nnn pigz pv
age btop moreutils restic wireguard-tools xxhash zsh

# System tools added in M31 (signing / cron / firewall / debug)
cronie cpio fuse3 gdb glib gnupg
libassuan libgcrypt libgpg-error libksba libnftnl lm-sensors
logrotate nftables npth pinentry popt screen sshfs

# M46 storage / graphics libraries
cryptsetup exiv2 json-c keyutils libarchive libatasmart libblockdev
libbytesize libnvme lvm2 poppler

# LLVM toolchain and Mesa CLC helpers (Firefox source build / iris)
llvm spirv-headers spirv-tools spirv-llvm-translator

### desktop/(stable 252 / testing 260 / unstable 260)

M44 で KF6 + KWin + Plasma 最小、M45 で音声・ネットワーク・電源、M46 で
UDisks2 と KDE アプリを実装。
最初のデスクトップ環境として **KDE Plasma 6 (Wayland)** を導入する。
デスクトップ本体と KDE アプリは **`plasma-meta`** と **`kde-applications`** に
分ける(`plasma-meta` はアプリを含めず、`kde-applications` は Plasma 本体に
依存しない)。

チャンネル方針:

- `stable/desktop` — Linux 6.18.65 LTS / **Plasma 6.4.6** / Qt 6.8.5 LTS /
  KF6 6.18 / Gear 25.04.3 / Mesa 26.2.7
- `testing/desktop` — Linux 7.3.6 / Plasma 6.8.3 / Qt 6.11.3 / KF6 6.32 /
  Gear 26.08.3 / Mesa 26.3.1
- `unstable/desktop` — Linux 7.4-rc3、Gear 26.11.80 beta。
  Qt 6.12 / KF6 6.33 / Plasma 6.9 は Plasma 6.9 と同時に移行するため、
  現時点では Testing と同じ Qt 6.11.3 / KF6 6.32 / Plasma 6.8.3 / Mesa 26.3.1
  を使う(Mesa main は QEMU softpipe の KWin 検証が通るまで保留)

昇格順は **Unstable → Testing → Stable**。Stable は LTS へバックポートする。

実装済み(M43 基盤 + M44):

- `duktape 2.7.0` — polkit 128 の JavaScript エンジン
- `python-markupsafe 3.0.3` / `python-jinja2 3.1.6` — elogind の Meson ビルド用
- `elogind 257.16` — logind/seat マネージャ(KWin の DRM/seat に必須)
- `polkit 128` — 認可フレームワーク(polkitd アカウント付き)
- **Linux-PAM 1.7.3 は `core/` に移動**し、shadow を PAM 対応にした
  (`/etc/pam.d` の login/su/passwd 等も shadow が同梱)
- `wayland 1.25.0` / `wayland-protocols 1.49` / `libxkbcommon 1.13.2` /
  `xkeyboard-config 2.45` — Wayland クライアント基盤
- `libdrm 2.4.134` / `libevdev 1.13.7` / `mtdev 1.1.7` / `libinput 1.32.0` /
  `pixman 0.46.4` — DRM・入力・描画
- `libpng 1.6.59` / `libjpeg-turbo 3.2.1` / `freetype 2.15.0` /
  `harfbuzz 15.1.0` / `fontconfig 2.18.4` / `dejavu-fonts 2.37` — フォント
- `libglvnd 1.7.0` + `mesa 26.2.7` — EGL/GLES。Gallium ドライバは
  `VIDEO_CARDS` で選ぶ(`iris` / `crocus` / `i915` / `virgl`、`softpipe` は常に同梱)。
  Mesa 26 の DRI megadriver (`dril`)を作るため `platforms=wayland,x11` でビルドし、
  `virtio_gpu` / `kms_swrast` / `swrast` を導入
- `qtbase 6.8.5` — QtCore/Gui/Widgets/DBus/Network。Plasma 向けに xcb を有効化し、
  EGL + OpenGL ES 2 でビルド。`qtshadertools` / `qtdeclarative` / `qtwayland` /
  `qtsvg` / `qttools` / `qt5compat` / `qtpositioning` / `qtlocation` /
  `qtsensors` も追加
- **ECM 6.18.0 + KF6 6.18.0** — KConfig / KCoreAddons / KIO / KCMUtils /
  KRunner / KWallet / KPackage / KDeclarative / KNewStuff / KSvg など
- **Plasma 6.4.6** — KWin / plasma-workspace / plasma-desktop /
  plasma-integration / breeze / kscreenlocker / kscreen / systemsettings /
  kglobalacceld / kactivitymanagerd / aurorae / qqc2-breeze-style など
- **Xwayland 24.1.15** / xkbcomp 1.4.7 / libXfont2 2.0.10 / libfontenc 1.1.10 /
  libxshmfence 1.3.3 — ksmserver は Wayland でも xcb を要求するため必須
- **M45 音声** — `alsa-lib 1.2.16.1` / `libpulse 17.0` / `libsndfile 1.2.2` /
  `pipewire 1.6.11` / `wireplumber 0.5.19` / `pulseaudio-qt 1.7.0` /
  `plasma-pa 6.4.6`。PipeWire は Plasma の XDG autostart から起動する
- **M45 ネットワーク/電源** — `networkmanager` の polkit 化、`plasma-nm`、
  `modemmanager` + `modemmanager-qt`、`upower` + OpenRC サービス、`powerdevil`
- **M45 アプリ/設定** — `kirigami-addons`、壁紙、`polkit-kde-agent-1`、
  Konsole / Dolphin / KCalc / Filelight 25.04.3
- **M45 GLX** — `libglvnd` の X11/GLX、Mesa `glx=dri`、`libXxf86vm`、
  Xwayland `glx=true`。Mesa は `libGL`/`libGLX_mesa` を導入
- **M46 ストレージ** — `libatasmart 0.19` / `libblockdev 3.2.2`
  (part/fs/loop/swap/mdraid/crypto/nvme)/ `udisks2 2.10.2`。暗号・NVMe のため
  `cryptsetup 2.8.8` / `lvm2 2.03.44` / `libnvme 1.16.2` / `json-c 0.19` /
  `keyutils 1.6.3` / `libbytesize 2.12` を追加。D-Bus 起動を確認済み
- **M46 アプリ** — `libarchive 3.8.11` + Ark、Kate、Gwenview(Exiv2 0.28.9 /
  LCMS2 2.16 / kImageAnnotator 0.7.2 / kColorPicker 0.3.1)、Okular
  (Poppler 25.04.0)、KWalletManager
- **M50 Spectacle** — stable は Spectacle 6.4.6 + OpenCV 4.14.0
  (core/imgproc のみ)。testing / unstable は Spectacle 6.8.3 で、
  OpenCV の代わりに KQuickImageEditor 0.7.0.1(Highway 1.4.0 使用)と
  Tesseract 5.5.4 / Leptonica 1.87.0 を要求する。OCR 用に
  `tessdata`(tessdata_fast の eng / jpn / jpn_vert / osd)を同梱し、
  Tesseract の既定データ位置を `/usr/share/tessdata` にする。
  Prison は Spectacle の `PrisonScanner` のため scanner を有効化し、
  stable は Prison 6.18 + ZXing-cpp 1.4.0(BitMatrix / MultiFormatWriter)、
  testing / unstable は Prison 6.32 + ZXing-cpp 3.1.1 を使う
- **M50 kio-extras** — stable 25.04.3 / testing 26.08.3 / unstable 26.11.80。
  archive / fish / info / man / thumbnail / recent / 検索などの KIO worker を
  追加し、Samba / MTP / AFC / NFS / libproxy は未導入のため無効。
  testing / unstable は libssh があるため SFTP worker もビルドする
- **M50 録画** — KPipeWire のビルドに FFmpeg 8.0.3(共有ライブラリのみ)と
  libva 2.24.1(DRM/Wayland バックエンド)を追加。ソフトウェア VP8/VP9/H.264
  エンコーダ(libvpx / openh264)は未導入のため、録画は VAAPI か
  エンコーダ追加後の利用になる
- **M51 zpkg の自己更新** — `core/zpkg 0.3.2` はソースアーカイブ
  `zignos-zpkg-0.3.2.tar.xz` を recipe ディレクトリに同梱し、bootstrap 専用の
  `/sources/zignos-zpkg` が無い通常システムでも `zpkg upgrade zpkg` が
  ビルドできる。アーカイブが無い bootstrap 用に `/sources/zignos-zpkg` へ
  フォールバックする
- **M51 新規依存の自動導入** — `zpkg upgrade` は計画の `KindInstall`
  (新しく必要になった依存)を先にビルド・インストールし、その後で
  アップグレード対象を全ビルド→インストールする。新しい makedepends を
  必要とするパッケージのビルドが依存未導入で失敗しない
- **M51 initscripts r27** — 既定の `/etc/zpkg/sync.conf` が git モードの
  ため、`git` を initscripts の依存に追加。0.3.2 の新規依存導入で
  git が自動インストールされる
- **zpkg 0.3.3 ビルドキャッシュ** — 既定ではインストール成功後に work dir と
  ビルドに使ったソースアーカイブを削除し、binpkg を作らない。保持する場合は
  `build.conf` の `KEEP_WORKDIR=1` / `BUILD_BINPKG=1` / `KEEP_SOURCES=1`
  (または同名の環境変数)を使う。新しいビルドが成功すると、同じパッケージの
  古い work dir と古い binpkg は削除される
- **KF6 翻訳ツール** — KF6 / Plasma の `ecm_install_po_files_as_qm` は
  `Qt6LinguistTools`(qttools)を必要とする。ECM の makedepends に `qttools` を
  追加し、kconfig などがクリーンな環境で
  `Could NOT find Qt6LinguistTools` で失敗するのを防ぐ
- **Breeze の KCMUtils** — Breeze の kdecoration 設定プラグインは
  `kcmutils_generate_desktop_file` と `KF6::KCMUtils` を使うため、
  `breeze` の depends / makedepends に `kcmutils` を追加
- **KCMUtils の Kirigami** — kcmutils 6.32 は `org.kde.kirigami` QML
  モジュールを必須とするため、`kcmutils` の depends / makedepends に
  `kirigami` を追加
- **knighttime の不足依存** — knighttime 6.8.3 は Qt6 Positioning と
  KF6 Config / CoreAddons / DBusAddons / Holidays を要求するため、
  depends に `qtpositioning` / `kconfig` / `kcoreaddons` / `kdbusaddons` /
  `kholidays` を追加。kholidays のビルドには `flex` / `bison` も必要
- **kscreen の不足依存** — kscreen は KF6 Svg / KCMUtils / XmlGui / Crash、
  Plasma / PlasmaQuick(`libplasma`)、LayerShellQt、Plasma5Support、
  Qt Wayland / Wayland Protocols を要求するため depends に追加
- **plasma5support の不足依存** — KF6 Notifications / Solid / Service /
  IdleTime / KIO と Qt Quick/Qml を追加。testing / unstable ではさらに
  UnitConversion / Holidays も要求するため `kunitconversion` /
  `kholidays` を追加
- **Plasma の依存監査** — stable 6.4.6 / testing・unstable 6.8.3 の
  CMakeLists の REQUIRED とレシピを突き合わせ、aurorae / kscreenlocker /
  kwin / libksysguard / libplasma / milou / plasma-workspace /
  systemsettings の不足依存を追加
- **日本語入力** — `fonts-noto` / `fonts-noto-extra` / `fonts-noto-cjk` /
  `fonts-noto-emoji`、`fcitx5` / `fcitx5-qt` / `fcitx5-gtk` /
  `fcitx5-configtool`、`mozc` を追加。mozc は `USE=fcitx5` が必須で、
  fcitx/mozc フォークを Bazel でビルドし、fcitx5 アドオン・mozc_server・
  mozc_tool を導入する。依存として `libuv` / `fribidi` / `cairo` / `pango` /
  `gdk-pixbuf` / `nlohmann-json` / `iso-codes` も追加。fcitx5 は 5.1.23 で、
  SVG 描画のため `librsvg` を要求する。fcitx5-gtk は GTK 3 の IM モジュール
  (`im-fcitx5.so`) をビルドし、post_install で immodules.cache を再生成する
- **Discord の Wayland IME** — Electron の Discord は Wayland で入力メソッドを
  使うため、ランチャーから `--enable-features=UseOzonePlatform
  --ozone-platform=wayland --enable-wayland-ime` を渡す (discord r1)。
  X11 セッションでは従来どおり Xwayland で起動する
- **Rust / librsvg** — `rust` 1.100.0(公式バイナリを bootstrap として導入)、
  `cargo-c` 0.10.26、`librsvg` 2.63.4 を追加。Rust 本体のソースビルドは
  LLVM 込みで非常に重いため、まず公式ツールチェーンをパッケージ化している
- **GTK3 / Firefox** — `libXinerama` / `at-spi2-core` / `gtk3` を追加。
  Firefox は `firefox-bin` / `firefox-esr-bin`(Mozilla 公式の ja バイナリ)と
  `firefox` / `firefox-esr`(ソースビルド)の4系統を用意し、相互に conflicts
  で排他する。ソースビルドは `llvm`(公式 Clang/LLD バイナリ)、`nodejs`、
  `nasm`、`rust` を使って `mach build` する
- **Discord** — `discord` 1.0.170(Discord 公式の Linux パッケージ)を追加。
  上流の配布物は 4.3MB のインストーラ stub で、初回起動時に本体(約 466MB)を
  `~/.config/discord` へダウンロードする。レシピは stub・デスクトップファイル・
  アイコンを `/opt/discord` に配置し、上流の `postinst.sh` は使わない。
  実行時依存として Electron が要求する `nspr` 4.41 / `nss` 3.134 /
  `libnotify` 0.8.9 / `libcups` 2.4.20 を追加した。NSS は gyp + ninja で
  ビルドするため `gyp` 0.22.4 を main に追加し、システム NSPR / SQLite に
  リンクする。libcups はライブラリコンポーネントのみをビルドする
  (cupsd なし、TLS / DNSSD / DBus / PAM なし)
- **plasma-workspace の systemd 検出** — elogind が同梱する `systemd.pc` を
  CMake が本物の systemd と誤認し、`kcms/autostart/unit.cpp` が存在しない
  `<systemd/sd-journal.h>` をインクルードして失敗していた。
  `pkg_check_modules(SYSTEMD "systemd")` の直後に `SYSTEMD_FOUND=FALSE` を
  固定し、startkde の systemd ユニットもインストールしない。あわせて
  KTextEditor を要求する interactiveconsole を全バージョンで無効化する
  パッチ文字列を 6.8 系にも一致するよう修正した
- **zpkg 0.3.4 / VIDEO_CARDS** — Mesa の Gallium ドライバを個人の GPU に
  合わせて選べるよう、`VIDEO_CARDS`(`ZPKG_VIDEO_CARDS`)を追加した。
  `zpkg video-cards iris` で `/etc/zpkg/make.conf` に書き込み、Mesa を
  `zpkg install -f mesa` で再ビルドする。未指定時は従来どおり
  `virgl softpipe`。`video_cards` ファイルを持つレシピだけが binpkg キーと
  `zpkg upgrade --newuse` の比較対象になる。`video_cards_iris?pkg` の
  条件付き依存にも対応
- **zpkg 0.4.0 / SAT 依存解決** — 決定的バックトラックを CDCL SAT に置き換え、
  複数バージョン・スロットを同時に解決する。`foo@14` / `>=foo@14-1.2` の
  アトム、`name@slot/` と `versions/` のレシピ配置、インストール済み
  conflict の置換、unsat core 診断、slot 単位の remove / prune に対応。
  ソースアーカイブを `zignos-zpkg-0.4.0.tar.xz` に更新した
- **zpkg 0.5.0 / ZIGNOS MENU** — Gentoo overlay 相当の追加レシピリポジトリに
  対応した。`zpkg overlay add/list/sync/remove` が git・tarball・ディレクトリを
  取得し、有効なオーバーレイを公式ツリーより先に検索する。公式オーバーレイは
  `zignos-menu`(ZIGNOS MENU、apps / games / tools)で、
  `zpkg overlay add zignos-menu` だけで登録できる。`overlay.conf` の
  CATEGORIES / CHANNELS、PRIORITY、署名検証と generation ロールバック対策、
  インストール済みメタデータと provenance への由来記録に対応。
  ソースアーカイブを `zignos-zpkg-0.5.0.tar.xz` に更新した
- **eMMC / NVMe インストール対応** — Live DVD のインストーラーで
  `/dev/mmcblk*`(eMMC/SD)と `/dev/nvme*` を選択できるようにした。カーネルに
  MMC / MMC_BLOCK / SDHCI(SDHCI_PCI・SDHCI_ACPI・CQHCI)を組み込み、NVMe と
  同様に initramfs なしで起動できる。Live の initramfs は `/sys/block` を
  走査して起動メディアを探すため、SATA/USB/virtio/NVMe/eMMC のどこに
  書き込んだ ISO からでも起動する。インストーラーは eMMC の boot0/rpmb
  パーティションを対象から除外し、パーティション名の `p`
  (`mmcblk0p1` / `nvme0n1p1`)を扱う
- **Plasma Login の greeter** — PLM は greeter に `XDG_RUNTIME_DIR` を渡さず、
  ラッパーが `/run/user/621` を作ろうとするが `/run/user` は root 所有で
  作成できない。initd の `start_pre` と post_install で
  `/run/user/<plasmalogin uid>` を 0700 で作成するようにした
- **Mesa の実機 Intel 対応** — `VIDEO_CARDS=iris` で Mesa の `iris`
  Gallium ドライバをビルドできるようにした。Mesa 26 の Iris は CLC を使うため
  `llvm` 23.1.6、`spirv-headers`、`spirv-tools`、
  `spirv-llvm-translator` 23.1.3 を追加し、`video_cards_iris?pkg` の
  条件付き makedepends で自動導入する。llvm は `/usr/lib/llvm-23/lib` を
  ld.so.conf.d に追加する。QEMU 向けの既定は `virgl,softpipe` のまま。
  KWin の `iris: driver missing` はこれで解消する
- **M46 クリーン root の依存修正** — stage3 からデスクトップを入れると
  開発 chroot では見えなかった実行時依存が欠けるため、`libtool` に libltdl
  (`--enable-ltdl-install`)を追加して `libcanberra` から依存、`kwin` に
  `xwayland` / `kglobalacceld` / `qttools`、`xwayland` に `xkbcomp`、
  `kiconthemes` に `breeze-icons`、`breeze` に `frameworkintegration`、
  `plasma-workspace` に `kunitconversion`、`libksysguard` に `lm-sensors`、
  `python3` に `mpdecimal` を追加。`plasma-meta` に `dejavu-fonts` を入れ、
  `fc-cache -f` を post_install で実行する
- **M46 日本語フォント** — `desktop/ipaex-fonts 00401`(IPAex Gothic /
  Mincho)を追加し、`plasma-meta` から依存。`fc-cache -f` を post_install で
  実行する。`fc-match :lang=ja` が IPAexGothic を返し、Kate で日本語表示を確認
- **M46 MIME データベース** — `desktop/shared-mime-info 2.4` を追加し、
  `kservice` から依存。post_install で `update-mime-database` を実行する。
  MIME データベースが無いと KService が `Service type not found` を出し、
  Dolphin のファイル種別/アイコンが解決できない
- `plasma-meta` / `kde-applications` — Plasma 本体とアプリのメタレシピ。
  M46 の `kde-applications` は Konsole / Dolphin / KCalc / Filelight / Kate /
  Ark / Gwenview / Okular / KWalletManager。M50 で Spectacle と kio-extras を
  追加。`plasma-meta` は UDisks2、DejaVu / IPAex フォントを含む
- **Flatpak / xdg-desktop-portal** — `flatpak 1.18.4` と依存の
  `ostree 2026.7` / `appstream 1.2.3` / `gpgme 2.3.1` / `json-glib` /
  `libseccomp` / `libfyaml` / `xmlb` / `xdg-dbus-proxy`、および
  `xdg-desktop-portal 1.18.4` と `xdg-desktop-portal-kde`
  (stable 6.4.6 / testing・unstable 6.8.3)を追加。systemd を使わないため
  ポータルは D-Bus アクティベーションで起動する。システムヘルパー用の
  `flatpak` アカウントは initscripts r30 で追加し、FUSE はカーネル内蔵
  (`CONFIG_FUSE_FS=y`)に変更して `/dev/fuse` を起動時から用意する。
  qtbase は KDE ポータルの印刷対応のため CUPS を有効化し、kwin は
  画面共有 (ScreenCast) のため PipeWire を依存に追加して再ビルドした
- **Tessa 0.2.5** — Zig 製のタイル型 Wayland コンポジタ。ビルドに
  `zig 0.17.1`、`wlroots 0.20.2`(DRM + libinput、GLES2)、
  `scenefx 0.5`(ブラー/角丸/影)、`libseat 0.9.3`(elogind バックエンド)を
  追加。セッション用に `xcursorgen 1.0.9` / `xcursor-themes 1.0.7` も同梱し、
  `/usr/share/wayland-sessions/tessa.desktop` と `tessa-session` を導入する。
  ZIGNOS には systemd user manager が無いため、セッションラッパーが
  D-Bus セッションバスを起動する
- **Tessa の X11 / 画面共有** — `xwayland-satellite 0.8.3`(Rust。bindgen の
  ため llvm の libclang と GCC ヘッダを使う)と
  `xdg-desktop-portal-wlr 0.9.0`(sd-bus は libelogind、INI パーサに
  `inih 0.63`)。Tessa は PATH 上の satellite を自動起動し、`tessa.portal`
  から wlr ポータルを使う

`initscripts` は r17 で `elogind` / `polkit` の OpenRC サービスを同梱する
(どちらも opt-in)。r18 では `/usr/sbin/zignos-fstab`(マウント情報から
`/etc/fstab` を生成)と boot の `root-rw` サービス(fstab の UUID 不一致で
`/` が read-only になった場合に実デバイスで remount)を追加した。
r19 は `/etc/os-release` を 2026.11.20-alpha に、r20 は SDDM 用の
`sddm` アカウントを、r21 は sshd 起動時の OpenSSH 未導入チェックを追加した。
r22 は `video` / `render` / `input` / `audio` などの標準グループ、r23 は
`shadow` グループ、r25 は SDDM と Plasma Login Manager が共有する
`org.freedesktop.DisplayManager.conf` の D-Bus ポリシーを追加した。
r26 は `/etc/zpkg/sync.conf`(既定の GitHub リポジトリ、git モード)を
同梱し、`/etc/passwd` / `/etc/group` をパッケージで上書きせず
`/usr/share/zignos/base-accounts/` から不足分だけを post_install で
マージするようにした。r27 は git モードの sync.conf に必要な `git` を
依存に追加した。M48 で SDDM 0.21 を全チャンネル、
`plasma-login-manager` 6.8.3 を testing / unstable に追加している。
M49 で zpkg 0.3.1 の git sync と base の git 2.56.1 を追加し、
M51 で zpkg 0.3.2 の自己更新と新規依存の先行導入を追加した。
r30 は Flatpak システムヘルパー用の `flatpak` アカウント(UID/GID 622)を
`/etc/passwd` / `/etc/group` に追加した。r31 は `/etc/shells` を同梱し、
SDDM の自動ログインが `pam_shells` で失敗しないようにした。

設計メモは `zignos` リポジトリの `docs/desktop-kde.md`、公開サマリは
サイトの `/docs/desktop/`。

## 構成と運用

- `stable/` — 既定。stage3 / イメージにはこのサブツリーだけが同梱される
- `testing/` — stable 候補。まずここでビルド・起動を確認する
- `unstable/` — 開発中。破壊的変更を含み得る
- 選択は zpkg 側の `/etc/zpkg/make.conf` の `CHANNEL=`(既定 `stable`)。
  `zpkg channel testing` で切り替え、`zpkg upgrade -p` で差分を確認する
- 変更は **unstable → testing → stable** の順に昇格させる。各チャンネルで
  version / revision は独立して上げる。**同じ version+revision のまま内容を
  変えると binpkg キャッシュが衝突する**ため、内容を変えたら必ず revision を
  上げる
- `base.list` が「ベースシステムとは何か」の唯一の定義
  (`zignos-build/base.list` 参照)。チャンネルには依存しない
- インストール済みシステムでは `/usr/share/zignos/recipes/<channel>/` として
  使う。`zpkg` は `ZPKG_REPOS` 未設定時に選択チャンネルの `core` / `main` /
  `desktop` を自動的に探す

## レシピ形式

各パッケージはディレクトリ型(KISS 式)。

| ファイル | 必須 | 内容 |
|---|---|---|
| `version` | 必須 | 版数(単一行) |
| `sources` | 必須* | ソース URL(1行1個、`#ファイル名` fragment でキャッシュ名指定可) |
| `checksums` | 必須* | sha256(sources と同数) |
| `build` | 必須 | ビルドスクリプト(恒久 shell、destroot 契約) |
| `depends` | 任意 | 実行時依存(**1行1パッケージ**)。`flag?pkg` の条件付き依存可 |
| `makedepends` | 任意 | ビルド時のみの依存(1行1パッケージ)。`video_cards_iris?pkg` も可 |
| `postdepends` | 任意 | 選択上必要な実行時依存。ビルド順には入れない(PDEPEND 相当) |
| `rebuild_after` | 任意 | このパッケージが plan 内で入ったら、全インストール後に再ビルドするトリガ |
| `build_network` | 任意 | `1` / `0` でビルド時ネットワークをグローバル設定より優先 |
| `update.conf` | 任意 | `zpkg bump` の上流検出メタデータ。無い場合は `version` と `sources` から自動推論 |
| `upgrade_warning` | 任意 | `zpkg upgrade` が実行前に表示する注意メッセージ(複数行可) |
| `revision` | 任意 | レシピ改訂番号(`-rN`)。**内容を変えたら上げる**(binpkg キーが変わり upgrade で配信される) |
| `slot` / `provides` / `conflicts` | 任意 | 共存スロット / virtual 提供 / 競合。slot は `<name>@<slot>/` ディレクトリ名でも指定できる |
| `iuse` | 任意 | このレシピが理解する USE フラグ(タイポ検出に使われる) |
| `video_cards` | 任意 | このレシピが `VIDEO_CARDS` を使うことを示すマーカー。内容は対応カードの一覧 |
| `post_install` / `post_remove` | 任意 | インストール/削除直後に実行されるフック |
| 資産ファイル | 任意 | `x86_64-generic.config`・`logo.txt`・`config.jsonc`・`sudoers`・パッチなど(build から `$ZPKG_RECIPE_DIR` で参照) |

### 複数バージョン・スロット

```
<repo>/<name>/...                         # slot 0(従来)。slot ファイルで変更可
<repo>/<name>@<slot>/...                  # ディレクトリ名で slot を固定
<repo>/<name>/versions/<variant>/...      # 同一 slot の複数バージョン
<repo>/<name>@<slot>/versions/<variant>/...
```

各 variant は `version` / `revision` / `build` を持つ通常のレシピ。`versions/` は
直下に `version` が無い場合だけ使う。1 slot にインストールできるのは 1 バージョン
なので、複数バージョンを同時に使う場合は slot を分ける(`openssl@1.1` /
`openssl@3` など)。`@` はパッケージ名で予約。依存は `foo@14`、
`>=foo@14-2.0` のように slot を指定できる。

詳細は zignos リポジトリの [docs/design-pkg.md](https://github.com/studio-nosa-tech/zignos/blob/main/docs/design-pkg.md)。

### バージョン更新メタデータ (update.conf)

`zpkg bump` は `update.conf` があればそれを優先し、無ければレシピの
`version` と単一の `sources` から検出方法を自動推論する。GitHub の
archive / release URL と、版を含むファイル名・版ディレクトリの一覧 URL に
対応するため、全チャンネルの全レシピが `--check` の対象になる。推論できない
メタパッケージ・複数ソース・コミット固定・独自形式のタグだけが `manual` に
なり、`update.conf` を置けば検出に参加できる。`TYPE=manual` は明示的な除外。
これが、**誰でも開発に協力できるわかりやすい仕組み**になっている。

形式とキーは [zpkg の README](https://github.com/studio-nosa-tech/zpkg/blob/main/README.md)
を参照。このツリーで明示的に `update.conf` を置いているレシピは次のとおり
(2026-11-30)。

| レシピ | TYPE | 備考 |
|---|---|---|
| `core/linux` | kernel | stable `SERIES=6.18` / testing `7.3` / unstable `mainline` + `PRERELEASE=1`。`COMPANION=linux-headers` |
| `core/linux-headers` | manual | linux の COMPANION で更新。単独では自動検出しない |
| `core/zpkg` | self | `--source` と明示バージョンで自己更新 |
| `desktop/mesa` | url | stable `SERIES=26.2` / testing・unstable `26.3`(上流ブランチを維持) |
| `desktop/hwdata` | github | タグ `v0.413` 形式 |
| `desktop/tessa` | github | タグ `v0.2.5` 形式 |
| `main/curl` | url | 全チャンネルで最新の 8.x を追跡 |
| `main/github-cli` | github | `cli/cli` のタグ `v2.106.0` 形式 |

これ以外のレシピは、推論できるものは `update.conf` 無しで自動推論される。
推論できないものは `manual` になる。KDE Plasma や Qt のように版ディレクトリを
持つ上流は、親ディレクトリの一覧から同じ系列の更新を探す。

`github-cli` は `gh` を提供し、`zpkg bump --pr` が PR を直接作成するために
使う(未導入でもブランチの push と compare URL の表示までは行う)。

更新の流れ:

1. `zpkg bump --check --channel testing` で候補を確認する
2. `zpkg bump mesa --channel testing --apply --build` で適用・ビルド検証する
3. 必要なら `--commit`(または `--build --pr --yes`)でレビュー用ブランチを作る
4. 起動確認後に unstable → testing → stable の順で昇格する

全レシピをまとめて適用する場合は `--all-packages` を使う。`manual` / `blocked`
などのレシピは変更せずに一覧へ残り、`--pr` なら適用分が 1 本の PR にまとまる。
`--build` は depends / makedepends の不足を先に検出し、該当レシピを `blocked`
にして他を続行する。

```sh
zpkg bump --all-packages --channel testing --apply --build
zpkg bump --all-packages --all-channels --apply --build --pr --yes
```

`SERIES` は上流がブランチを維持するパッケージだけに設定する。curl / hwdata
のように最新版しか保守されないものは `SERIES` を置かず、チャンネルごとに
適用時期を選ぶ。`BUILD_REWRITE` は既定で有効。`$ZPKG_SRC/foo-1.2` のような
ハードコードされたソースディレクトリは自動で書き換えるが、書き換えできない
形ならエラーで停止する。

`revision` は新バージョン適用時に削除される(チャンネル固有の改訂は引き継が
ない)。同じ版でレシピだけ直したときは従来どおり revision を上げる。

### 依存の最低バージョン検査 (pkgconfig.map)

`zpkg bump --apply` は新しいソースの `configure.ac` / `CMakeLists.txt` /
`meson.build` から最低依存バージョンを抽出し、`depends` / `makedepends` に
ある依存が tree の版で満たせるか確認する。不足していれば recipe を書かずに
停止する(`--ignore-requirements` で上書き可能)。明示パッケージの
`--check --check-deps` でも同じ検査ができる。

pkg-config / CMake のモジュール名とレシピ名の対応はツリー直下の
`pkgconfig.map` に書く。zpkg に組み込みの既定表があり、このファイルが
上書きする。

```
# module recipe
libxml-2.0 libxml2
x11 libX11
xrandr libXrandr
```

対応が見つからないモジュールは警告になり、ブロックしない。条件付き依存や
ビルドオプションで無効化される依存の誤検知を避けるため、**そのレシピの
`depends` / `makedepends` に実際に宣言されている依存だけ**をブロック対象に
する。soname 変更の検出は未対応(別途、ビルド成果物の比較を検討)。

### 二段ビルド (postdepends / rebuild_after)

elogind と polkit のように相互にビルド依存する組み合わせでは、`postdepends`
を使うと選択上は依存させたままビルド順の循環を避けられます。`rebuild_after`
は「このパッケージが同じ plan に入ったら、全インストール後に owner を
再ビルドする」トリガです。

- 1 回目はトリガ無しでビルドし、2 回目を最終成果物にする
- 1 回目の binpkg は保存しない
- `post_install` は 1 回目と 2 回目の両方で実行されるため冪等にする
- トリガは同じ plan 内のパッケージだけ
- ヘッダ/ABI を変える用途には使えない(依存パッケージのビルド順は変えない)
- `zpkg build`(インストールしない)は二段ビルドしない

elogind は `rebuild_after=polkit` だけを使い、polkit は Plasma 側が引く。
stage3/base に polkit を強制しない。

## VIDEO_CARDS

GPU ドライバは個人の環境で異なるため、Mesa の Gallium ドライバは
`VIDEO_CARDS` で選ぶ(Gentoo 方式)。`/etc/zpkg/make.conf` の
`VIDEO_CARDS=`、または環境変数 `ZPKG_VIDEO_CARDS` で指定し、ビルドには
`ZPKG_VIDEO_CARDS` として渡される。

```sh
# 実機の Intel GPU (Skylake 以降)
zpkg video-cards iris

# QEMU / virtio-gpu
zpkg video-cards virgl
```

`zpkg video-cards` は現在の設定を表示し、引数で追加、`-card` で削除する。
変更後は Mesa を再ビルドする。

```sh
zpkg install -f mesa
```

Mesa が対応する主な値:

| 値 | 内容 |
|---|---|
| `iris` / `intel` / `i965` | Intel Gen8 以降(Skylake 以降) |
| `crocus` | Intel Gen4-7 |
| `i915` | Intel Gen3 |
| `virgl` / `virtio_gpu` | QEMU / virtio-gpu |
| `radeonsi` / `amdgpu` | AMD GCN 以降 |
| `r600` | AMD R600/7000 |
| `llvmpipe` | LLVM ベースのソフトウェア |
| `softpipe` / `swrast` | ソフトウェア(常に同梱) |

未指定時の Mesa は `virgl softpipe` をビルドする。`iris` / `crocus` は
Mesa の CLC を使うため `llvm` / `spirv-headers` / `spirv-tools` /
`spirv-llvm-translator` を makedepends として自動導入する。`radeonsi` /
`r600` / `llvmpipe` は `llvm` のみ必要。Mesa の binpkg キーには
`VIDEO_CARDS` が含まれる(`video_cards` ファイルを持つレシピのみ)。
変更後に `zpkg upgrade --newuse` を実行すると Mesa が再ビルド対象になる。

## 署名

`main` への各コミットは、レシピツリー全体の manifest に署名して push する。
秘密鍵はリポジトリに置かず、**オフライン USB** で管理する。
鍵の生成手順と fingerprint の扱いは [`keys/README.md`](keys/README.md) を参照。

```sh
# 変更を作り、いったん全部 stage する(未追跡ファイルを残さない)
git add -A

# USB をマウントして署名(manifest と .sig が更新・stage される)
ZIGNOS_SIGNING_KEY=/media/zignos-signing/zignos-recipes.key \
  scripts/sign-recipes.sh

# コミットし、push 前に検証
git commit -m "..."
scripts/verify-recipes.sh
git push origin main
```

- `recipes.manifest` — 全チャンネルの全 regular file の path / sha256 / size / mode
- `recipes.manifest.sig` — manifest の実バイト列への Ed25519 署名
- `keys/recipes-signing.pub` — 検証に使う公式公開鍵(秘密鍵はコミットしない)
- `generation` は前回から自動で +1、期限は既定 180 日
- 変更が無くても期限前に再署名コミットが必要
- CI(`.github/workflows/verify-recipes.yml`)が `main` への push で
  `scripts/verify-recipes.sh` と同じ検証を行う
- `git config core.hooksPath .githooks` を一度実行すると、`main` への push 前に
  pre-push フックが同じ検証を行う

外部コントリビューターの PR は署名できないため、レビュー後にメンテナが
マージし、そのコミットで署名を付ける。`zpkg sync` は manifest の署名・
全ファイル・余計なファイルを検証してからツリーを置換する。
公式鍵の公開前は、未署名ツリーに `--allow-unsigned` が必要。

## 再現性

zpkg は build 時に `SOURCE_DATE_EPOCH`(既定 `946684800` = 2000-01-01)と
`KBUILD_BUILD_TIMESTAMP` / `KBUILD_BUILD_USER` / `KBUILD_BUILD_HOST` /
`PYTHONHASHSEED=0` を渡し、レシピを `umask 022` で実行する。binpkg の
tar/gzip の mtime は固定される。

レシピ側でも、時刻やホスト名を埋め込むツールには次のように明示する。

- Go: `go build -trimpath -buildvcs=false`(`stable/core/zpkg`。各チャンネル共通)
- initramfs: `find | sort`、mtime を `SOURCE_DATE_EPOCH` に統一、`gzip -n`
  (`stable/core/initramfs/zignos-mkinitramfs`。各チャンネル共通)
- 生成物に日付を書くスクリプトは `SOURCE_DATE_EPOCH` を使う

```sh
zpkg build --repro-check <pkg>   # 2 回ビルドして manifest を比較
```

詳細は zignos リポジトリの
[docs/reproducibility.md](https://github.com/studio-nosa-tech/zignos/blob/main/docs/reproducibility.md)。

## 現在の状態

- ツールチェーン(LFS 13.1-systemd 由来: GCC 16.2.0 / Glibc 2.44 / Binutils 2.47 /
  Bash 5.3 / Coreutils 9.11 / Go 1.27.4)は **全 sha256 を実ダウンロードして検証済み**
  (2026-11-15)。以降に追加したパッケージも同様に実ダウンロードで sha256 を確定している
- `build` スクリプトは LFS の手順を zpkg の destroot 契約(`$ZPKG_DESTROOT` に成果物を
  置く)に翻訳したもの。**テストスイートは一律スキップ**
- OpenSSL 4.0 互換パッチを `python3` / `wget` がレシピ同梱している(OpenSSL 4 で削除された
  fixed-version TLS method のガード。`makedepends: patch` で自家パッチを当てる)
- **カーネルは `x86_64_defconfig` + `stable/core/linux/x86_64-generic.config`**。起動系
  (ACPI/APIC、SATA AHCI、NVMe、MMC/SDHCI(eMMC)、USB、VT/VGA/simpledrm、ext4、virtio、
  主要 NIC)は組み込み、GPU/WiFi/追加 NIC はモジュール。`make modules_install` +
  `kmod depmod` までレシピが行う
- **initramfs は busybox ベース**(`stable/core/initramfs`)。`busybox` は initramfs 用に
  **静的リンク**(`CONFIG_STATIC=y`)、`zignos-mkinitramfs` が `/boot/initramfs.img` を生成し、
  `/init` が `root=UUID=` を解決して `switch_root` する
- **`stable/core/kmod 34.3`** が modprobe/depmod を提供。eudev が uevent を受けて
  libkmod 経由で起動時・ホットプラグ時のモジュールを自動ロードする
- **`stable/main/linux-firmware`(20261019)は base.list 外**: tarball 約 1.0 GiB、導入 約 2.0 GiB
  (7793 ファイル)で 12G イメージの空き(~3.9 GiB)に対して大きすぎる。実機では
  `zpkg install linux-firmware` で導入する(kernel 側は該当ドライバ + `CONFIG_FW_LOADER`
  が必要。`make dedup` は rdfind 未導入のため未使用)
- LFS からの意図的な差分: coreutils の i18n パッチと **bootstrap 時の**
  autoconf/automake チェーン省略、tar の acl パッチ省略、bzip2 の docs パッチ省略、
  systemd 系なし(init は OpenRC)。autoconf(core)/ automake・libtool(main)は
  最終システム用のレシピとして用意してある(M14/M30)。詳細は zignos-build/bootstrap.sh の
  ヘッダーコメント
- cross ビルドの一時ツール群(LFS ch5/ch6/ch7)はレシピ化せず zignos-build の
  `stage0.sh` / `stage1.sh` が担当する。zpkg は最終システムにのみ使う
