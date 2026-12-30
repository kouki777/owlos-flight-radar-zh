# v0.18.1-zh.1

**[简体中文](../README.md)　·　[日本語](../README.ja.md)**

## 中文

第一个中文版，基于原版 OWLOS Flight Radar **0.18.1**，适用于 **ESP32-2432S028R**（2.8 寸，单 micro-USB）。

| 文件 | 给谁用 |
| --- | --- |
| `flight-radar-zh-v0.18.1-zh.1-windows.zip` | Windows。先解压，再双击 `1-烧录雷达.bat` |
| `flight-radar-zh-v0.18.1-zh.1-merged.bin` | macOS / Linux，用 esptool 写到 `0x0` |

- 这里的固件和实际在板子上运行过的是同一份文件。屏幕、触摸、Wi-Fi、定位和实时飞机数据已在真机上使用过。
- 校准触摸时，屏幕上写的是“按住不放”，正确做法是**按住一秒再松手**。`main` 分支已改正。
- 烧录会清空板子上原有的程序和设置。

## 日本語

OWLOS Flight Radar **0.18.1** をベースにした最初の中国語版です。対象は **ESP32-2432S028R**（2.8 インチ、micro-USB 1 端子）。画面と書き込みツールの表示は中国語のみです。

| ファイル | 対象 |
| --- | --- |
| `flight-radar-zh-v0.18.1-zh.1-windows.zip` | Windows。展開してから `1-烧录雷达.bat` をダブルクリック |
| `flight-radar-zh-v0.18.1-zh.1-merged.bin` | macOS / Linux。esptool で `0x0` に書き込み |

- 実機で動作させたものと同一のファームウェアです。液晶、タッチ、Wi-Fi、位置設定、リアルタイムの機体データを実機で使用しています。
- タッチ調整の画面には「押し続ける」と表示されますが、正しくは**約 1 秒押して指を離します**。`main` ブランチでは修正済みです。
- 書き込むと、ボードに入っていたプログラムと設定は消えます。

## SHA-256

```
7ba9162c1b96c080a0f0aa31be69b22b9d445a3132c3ff8a981e5144ffbaf229  flight-radar-zh-v0.18.1-zh.1-windows.zip
d056934970880743afc5715458aded0a889b931aaea53583b489656e75a93d4e  flight-radar-zh-v0.18.1-zh.1-merged.bin
```
