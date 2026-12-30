<p align="center">
  <a href="downloads/"><img src="docs/images/hero-zh.png" alt="头顶的飞机，桌上的雷达。ESP32-2432S028R 小屏上运行的中文飞机雷达" width="100%"></a>
</p>

<p align="center">
  <b>简体中文</b>　·　<a href="README.ja.md">日本語</a>
</p>

<p align="center">
  <a href="downloads/"><img src="https://img.shields.io/badge/下载-v0.18.1--zh.1-62f08c?style=flat-square&labelColor=0b1a12" alt="下载"></a>
  <img src="https://img.shields.io/badge/板子-ESP32--2432S028R-ffb73d?style=flat-square&labelColor=0b1a12" alt="板子 ESP32-2432S028R">
  <img src="https://img.shields.io/badge/ESP--IDF-5.5-62f08c?style=flat-square&labelColor=0b1a12" alt="ESP-IDF 5.5">
  <a href="LICENSE"><img src="https://img.shields.io/badge/代码-MIT-62f08c?style=flat-square&labelColor=0b1a12" alt="MIT"></a>
  <a href="https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR"><img src="https://img.shields.io/badge/基于-OWLOS_Flight_Radar_0.18.1-6fd0ff?style=flat-square&labelColor=0b1a12" alt="基于 OWLOS Flight Radar 0.18.1"></a>
</p>

<br>

接上 USB，连上 Wi-Fi，这块 2.8 寸小屏就会画出此刻从你附近飞过的飞机：航班号、机型、航空公司、高度、速度、航向。点一下右上角的小房子，还能去看船舶、天气、星空和周围的无线电波。

它是 [OWLOS Flight Radar](https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR) 的简体中文版。从雷达四周的“北东南西”，到星座、航空公司和报错提示，屏幕上的文字全部换成了中文；同时附带一个双击就能用的 Windows 烧录包。

<p align="center"><img src="docs/images/demo.webp" alt="桌面、雷达、飞机详情、天气、星空、船舶、无线扫描和五种配色的演示" width="100%"></p>

<p align="center"><sub>画面由固件自己的界面代码在电脑上渲染，飞机、船舶和 Wi-Fi 名称都是演示数据。</sub></p>

<p align="center">
  <a href="#它能看什么">功能</a>　·　<a href="#和原版有什么不同">和原版的区别</a>　·　<a href="#需要什么硬件">硬件</a>　·　<a href="#快速开始">快速开始</a>　·　<a href="#使用前请注意">注意事项</a>　·　<a href="#自己编译">编译</a>　·　<a href="#数据来源和许可证">许可证</a>
</p>

<br>

## 它能看什么

<table>
  <tr>
    <td width="33%" valign="top"><img src="docs/images/screen-radar.png" alt="雷达"><br><b>雷达</b><br><sub>附近飞机的位置、尾迹和高度分色，范围 2 到 250 公里</sub></td>
    <td width="33%" valign="top"><img src="docs/images/screen-route.png" alt="飞机详情"><br><b>飞机详情</b><br><sub>机型、注册号、中文航空公司名、升降率、风和应答机编码</sub></td>
    <td width="33%" valign="top"><img src="docs/images/screen-weather.png" alt="天气"><br><b>天气</b><br><sub>一圈就是 24 小时：云、雨、风、气温、气压和空气质量</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/images/screen-sky.png" alt="星空"><br><b>星空</b><br><sub>此刻头顶的星座、行星、太阳和月亮，由板子自己计算</sub></td>
    <td valign="top"><img src="docs/images/screen-ships.png" alt="船舶"><br><b>船舶</b><br><sub>附近船只的船名、类型、航速和状态</sub></td>
    <td valign="top"><img src="docs/images/screen-wifi.png" alt="无线扫描"><br><b>无线扫描</b><br><sub>周围 2.4 GHz Wi-Fi 的信号和拥挤程度，并推荐信道</sub></td>
  </tr>
</table>

另外还有 OpenStreetMap 地图、航班列表、航班关注，以及飞机发出紧急代码、天气突变时的提醒。

<p align="center"><img src="docs/images/themes.png" alt="五种配色：荧光绿、极地蓝、琥珀黄、绯红、霓虹紫" width="100%"></p>

## 和原版有什么不同

<p align="center"><img src="docs/images/compare.png" alt="上排是英文原版，下排是中文版" width="100%"></p>

基于原版 **0.18.1**（提交 [`8f669df`](https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR/commit/8f669df)）修改。仓库的第一个提交是原版文件，第二个提交就是全部汉化，想看具体改了哪一行，对比这两个提交即可。

| 修改 | 具体内容 |
| --- | --- |
| **全部界面文字** | 菜单、设置、报错、天气、星座、船舶类型、告警都译成中文。航班号、机型代码、船名和数据源名称保持原样 |
| **版面** | 汉字比英文字母高，行距、按钮、标签和图例都重新排过，并逐页检查有没有缺字和截断 |
| **默认设置** | 荧光绿配色、高度用米、范围 30 公里、位置在东京站（公共地标，装好后改成你自己的） |
| **屏幕类型** | 默认改为单 micro-USB 版常见的 ILI9341 屏，不对可以切换 |
| **地名查询** | 优先返回中文地名 |
| **更新提示** | 关闭了“有新版本”的提示，因为按它更新会刷回英文版 |

| 新增 | 具体内容 |
| --- | --- |
| **中文字库** | 12 像素字库 10,114 字，覆盖 GB2312 和日文常用汉字，生僻地名也能显示；另有 10、14、26 像素三种，全部存在 4 MB 闪存里，不需要存储卡 |
| **航空公司中文名** | 314 家，例如 ANA 显示“全日空”，CES 显示“东方航空” |
| **Windows 一键烧录** | 自动识别板子、写入后校验、启动失败自动换兼容模式，然后在电脑上选 Wi-Fi、输入城市 |
| **三条 USB 命令** | `OWLOS SCAN` 搜 Wi-Fi，`OWLOS NET` 查联网状态，`OWLOS FIND 上海` 按地名设位置 |
| **中文预览工具** | 不用板子，在电脑上就能渲染每一页，本页的图都来自它 |

雷达、天气、星空等功能本身来自原作者，这里没有改动它们的算法和数据来源。

## 需要什么硬件

**ESP32-2432S028R**，也叫 CYD（Cheap Yellow Display）。另外只需要一根**能传数据**的 micro-USB 线。

<p align="center"><img src="docs/images/photo.jpg" alt="实机照片：手里拿着装在透明外壳里的 ESP32-2432S028R，屏幕上是中文飞机雷达" width="82%"></p>

<p align="center"><sub>实机照片。为保护隐私，地名和雷达圆盘里的地图已打码。</sub></p>

| 项目 | 规格 |
| --- | --- |
| 芯片 | ESP32 双核 240 MHz，4 MB 闪存，不需要 PSRAM |
| 屏幕 | 2.8 寸，320×240，ILI9341 |
| 触摸 | XPT2046 电阻屏，用指甲或笔尖按 |
| 串口芯片 | CH340 |
| 网络 | 2.4 GHz Wi-Fi |

> [!IMPORTANT]
> 本项目只在**单 micro-USB 版**的 ESP32-2432S028R 上实际运行过，画面约每秒 10 到 24 帧。双 USB 口和 ST7789 屏的版本可以在烧录时切换屏幕类型，但没有实测。原版支持的其他板子请用[原版固件](https://kirindenis.github.io/OWLOS-FLIGHT-RADAR/)。

## 快速开始

### Windows

1. 下载 **[flight-radar-zh-v0.18.1-zh.1-windows.zip](https://github.com/kouki777/owlos-flight-radar-zh/raw/main/downloads/flight-radar-zh-v0.18.1-zh.1-windows.zip)**，**先解压**。
2. 用 USB 线接上板子，双击 `1-烧录雷达.bat`，核对窗口里显示的串口。
3. 看到提示后**按住板子背面的 BOOT**，出现“可以松手”再放开。烧录需要 5 到 15 分钟，中途不要拔线。
4. 看一眼屏幕颜色是否正常，然后校准触摸：用指甲按住十字中心约一秒，**松手**后跳到下一个，一共五个。
5. 选择 Wi-Fi，输入密码，再输入你所在的城市。

以后换 Wi-Fi 或位置，双击 `2-改WiFi或位置.bat`，不用重新烧录。电脑认不出板子时，先安装 CH340 驱动，或者换一根 USB 线。

### macOS / Linux

下载 **[flight-radar-zh-v0.18.1-zh.1-merged.bin](https://github.com/kouki777/owlos-flight-radar-zh/raw/main/downloads/flight-radar-zh-v0.18.1-zh.1-merged.bin)**，按住 BOOT 再按一下 RST 进入下载模式，然后：

```bash
pip install esptool
esptool --chip esp32 --port /dev/ttyUSB0 --baud 115200 write_flash 0x0 flight-radar-zh-v0.18.1-zh.1-merged.bin
```

Wi-Fi 和位置在屏幕上设置：点齿轮，用屏幕键盘输入。这条命令行方式没有在真机上测试过。

## 日常操作

| 想做什么 | 怎么做 |
| --- | --- |
| 切换功能 | 点右上角小房子回到猫头鹰桌面，再点一个方块 |
| 看某架飞机 | 直接点它；面板里的“下个”看下一架，“关注”会持续留意它 |
| 缩放、旋转雷达 | 在圈内拖动缩放，沿着外圈拨动旋转 |
| 换颜色、亮度、单位、数据源 | 点右下角齿轮 |
| 重新校准触摸 | 齿轮 → 显示 → 触摸校准 |

## 使用前请注意

> [!WARNING]
> 这是桌面摆件，不是航空仪表。数据有延迟，也可能缺失，**不能用于导航、避让或任何与安全有关的判断**。

- **烧录会清空板子上原有的程序和设置。** 需要保留的先备份。
- **不要用原版网站更新。** 那里只有英文固件，会把中文版覆盖掉。
- **只支持 2.4 GHz Wi-Fi**，连不上 5 GHz 网络。
- **Wi-Fi 密码保存在板子的闪存里，没有加密。** 转让或丢弃前，用 `esptool erase_flash` 整片擦除。
- **位置会发送给数据服务器。** 查询附近的飞机、天气和地图必须用到它，只填城市就够用。
- **看不到飞机不一定是坏了。** 数据来自志愿者架设的接收站，有些地区覆盖少，可以调大范围或换一个数据源。
- **校准时不要短按 BOOT。** 这时它会切换屏幕类型；万一画面变怪，再短按几次就能切回来。
- **提 Issue 前先看一眼日志。** 烧录包的日志已经去掉 Wi-Fi 名、密码和位置，但公开之前仍建议自己检查一遍。

<details>
<summary><b>常见问题</b></summary>
<br>

| 现象 | 办法 |
| --- | --- |
| 一直提示“BOOT 还没按住” | 背面有 BOOT 和 RST 两个按键，换另一个按住 |
| 屏幕发白、反色或左右颠倒 | 脚本询问画面时选 N，会换下一种屏幕类型 |
| 点哪里都不准 | 触摸还没校准，按一下 RST，重新按五个十字 |
| 十字不跳到下一个 | 按住一秒后要松手。发布版屏幕上写的是“按住不放”，以这里为准，`main` 分支已改正 |
| 显示的是演示画面 | 还没连上 Wi-Fi，运行 `2-改WiFi或位置.bat` |

</details>

## 它是怎么工作的

```mermaid
flowchart LR
  A["adsb.lol / adsb.fi<br/>飞机"] --> E
  B["Open-Meteo<br/>天气、空气"] --> E
  C["OpenWaters<br/>船舶"] --> E
  D["OpenStreetMap<br/>地图、地名"] --> E
  E["ESP32<br/>直接请求，无中转服务器"] --> F["core/<br/>解析、计算、绘制"]
  Z["中文字库<br/>10,114 字"] --> F
  F --> G["2.8 寸屏幕<br/>逐条绘制"]
```

板子自己向各个公开服务请求数据，中间没有服务器，也不需要注册账号。

```text
core/            界面、解析和绘制，纯 C，不依赖具体板子
  zh_fonts.c     中文字库（自动生成）
  zh_airlines.c  航空公司中文名
firmware/        ESP-IDF 固件：屏幕、触摸、Wi-Fi、存储
flasher/         Windows 烧录脚本
downloads/       打包好的固件和校验值
tools/preview/   在电脑上渲染每一页
tools/zh/        下载字体、重新生成中文字库
```

## 自己编译

需要 [ESP-IDF 5.5](https://docs.espressif.com/projects/esp-idf/zh_CN/v5.5/esp32/get-started/)。

```bash
git clone https://github.com/kouki777/owlos-flight-radar-zh.git
cd owlos-flight-radar-zh/firmware
idf.py -DIDF_TARGET=esp32 -DRADAR_DISPLAY=1 build
idf.py -p COM5 flash        # 换成你的串口；这块板子需要按住 BOOT
```

改了界面文字、用到新的汉字时，重新生成字库再编译：

```bash
pip install fonttools brotli pillow
python tools/zh/get_fonts.py
python tools/zh/bake.py
```

> [!NOTE]
> `main` 分支比发布版多两处改动：改正了校准提示；加了一个可选的 `RADAR_NO_GLASS` 编译选项，给没有触摸层的同款板子用 BOOT 键操作。后者只在模拟器里试过。

## 数据来源和许可证

代码沿用原项目的 [MIT 许可证](LICENSE)，保留全部原作者署名。随附和联网获取的数据各有自己的条款：

| 内容 | 来源 | 许可 |
| --- | --- | --- |
| 飞机 | [adsb.lol](https://adsb.lol/)、[adsb.fi](https://adsb.fi/)，或自备密钥的 Flightradar24 | adsb.lol 为 ODbL，其余见各自网站 |
| 船舶 | [Open Waters AIS](https://openwaters.io/ais) | ODbL 1.0，供个人免费使用 |
| 天气、空气 | [Open-Meteo](https://open-meteo.com/) | CC BY 4.0 |
| 地图、地名 | © [OpenStreetMap](https://www.openstreetmap.org/copyright) 贡献者 | ODbL |
| 星表 `core/stars.*` | David Nash 的 [HYG 数据库](https://codeberg.org/astronexus/hyg)，本项目翻译了星名和星座名 | CC BY-SA 4.0 |
| 航空公司 `core/airlines.c` | [OpenFlights](https://openflights.org/data.php) | ODbL 1.0 |
| 10、12 像素汉字 | [缝合像素字体](https://github.com/TakWolf/fusion-pixel-font) | OFL 1.1 |
| 14、26 像素汉字 | [Noto Sans SC](https://github.com/notofonts/noto-cjk) | OFL 1.1 |

多数数据服务面向个人和非商业用途，打算做成产品出售前，请先逐个确认条款。

## 致谢

感谢 **[Denys Kirin](https://github.com/KirinDenis)** 和 [OWLOS Flight Radar](https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR) 的贡献者们。这套界面、雷达引擎和绝大部分代码都是他们的作品。喜欢的话，请也去给原项目点一颗星。

本项目是独立的中文改版，与原作者没有隶属关系。汉化造成的问题请在这里提 Issue，不要去打扰原项目。
