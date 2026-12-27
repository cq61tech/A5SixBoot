# A5SixBoot

A5/A5X cihazlarda (iPad2,1-2,7, iPad3,1-3,3, iPhone4,1, iPod5,1) iOS 8.4.1 yanında iOS 6.x kurmayı hedefleyen rootful uygulama.

## v0.0.1

Yalnızca iPad2,2 üzerinde test edilmesi planlanıyor; diğer cihazlar doğrulanmadı.

Salt okunur: cihaz bilgisi, `statfs`, sahte GPT raporu, yerel IPSW/manifest kontrolü ve DRY_RUN planı. Bölümleme, kurulum, boot, jailbreak ve hacktivate uygulanmaz.

Yerel dosyalar: `/var/mobile/Media/A5SixBoot/`

## Derleme

GitHub Actions `build` iş akışı `.deb` dosyasını `a5sixboot-deb` artifact'i olarak üretir. Kullanılanlar: theos/theos, L1ghtmann/llvm-project iOS araç zinciri, theos/sdks `iPhoneOS12.4.sdk` (hedef 8.0, armv7).

## Plan

| Sürüm | Kapsam |
| --- | --- |
| 0.1 | IPSW hazırlığı |
| 0.2 | RAM'den kloader testi |
| 0.3 | Boot zinciri ve DeviceTree doğrulaması |
| 0.4 | Bölümleme |
| 0.5 | iOS 6.1.3 kurulumu ve boot |
| 0.6 | Jailbreak, hacktivate, kaldırma |

### Jailbreak (0.6)

1. Hazır rootfs'e, kaynağı ve lisansı doğrulanmış 6.1.3 untether dosyaları (aday: p0sixspwn) eklenir.
2. Cydia bootstrap arşivi sahiplik ve izinler korunarak açılır.
3. `fstab` ikinci bölümlere göre yazılır.
4. Her dosya SHA-256 ile kontrol edilir; ana sistem bölümlerine yazılmaz.

### Hacktivate (0.6, deneysel)

Varsayılan kapalıdır. Hazırlanan iOS 6 rootfs'inden `/Applications/Setup.app` silinir. Bunun tek başına yeterli olup olmadığı cihazda doğrulanacak.

## Üçüncü taraf bileşenler (henüz dahil değil)

| Bileşen | Lisans |
| --- | --- |
| kloader | GPL-2.0-or-later |
| iBoot32Patcher | GPL-3.0-or-later |
| xpwn | GPL-3.0 |
| gptfdisk | GPL-2.0, sürüm koşulu doğrulanması gerekiyor |
| hfs_resize | GPL, sürümü doğrulanması gerekiyor |
| fixkeybag | doğrulanması gerekiyor |

## Lisans

GPL-3.0-or-later. Metin `LICENSE` dosyasında.
