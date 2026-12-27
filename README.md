# A5SixBoot

A rootful app that aims to install iOS 6.x alongside iOS 8.4.1 on A5/A5X devices (iPad2,1-2,7, iPad3,1-3,3, iPhone4,1, iPod5,1).

## v0.0.1

Read-only: device information, `statfs`, GPT report, local IPSW/manifest check and a DRY_RUN plan. Partitioning, installation, booting, jailbreak and hacktivate are not implemented.

The build succeeds but has not been tested on a device. Testing is planned on iPad2,2 only; other models are unverified.

Local files: `/var/mobile/Media/A5SixBoot/`

## Building

The `build` GitHub Actions workflow produces the `.deb` as the `a5sixboot-deb` artifact. It uses theos/theos, the L1ghtmann/llvm-project iOS toolchain and `iPhoneOS12.4.sdk` from theos/sdks (deployment target 8.0, armv7).

## Roadmap

| Version | Scope |
| --- | --- |
| 0.1 | IPSW preparation |
| 0.2 | kloader test from RAM |
| 0.3 | Boot chain and DeviceTree verification |
| 0.4 | Partitioning |
| 0.5 | iOS 6.1.3 installation and boot |
| 0.6 | Jailbreak, hacktivate, removal |

### Jailbreak (0.6)

1. Add 6.1.3 untether files with verified source and license (candidate: p0sixspwn) to the prepared rootfs.
2. Extract the Cydia bootstrap archive, preserving ownership and permissions.
3. Write `fstab` for the second set of partitions.
4. Check every file with SHA-256; never write to the host system partitions.

### Hacktivate (0.6, experimental)

Off by default. Deletes `/Applications/Setup.app` from the prepared iOS 6 rootfs. Whether this alone is sufficient still has to be verified on a device.

## Third-party components (not included yet)

| Component | License |
| --- | --- |
| kloader | GPL-2.0-or-later |
| iBoot32Patcher | GPL-3.0-or-later |
| xpwn | GPL-3.0 |
| gptfdisk | GPL-2.0, version terms need verification |
| hfs_resize | GPL, version needs verification |
| fixkeybag | needs verification |

## License

GPL-3.0-or-later. See `LICENSE`.
