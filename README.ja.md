<p align="center">
  <a href="downloads/"><img src="docs/images/hero-ja.png" alt="頭上の空を、机の上に。ESP32-2432S028R で動く中国語版フライトレーダー" width="100%"></a>
</p>

<p align="center">
  <a href="README.md">简体中文</a>　·　<b>日本語</b>
</p>

<p align="center">
  <a href="downloads/"><img src="https://img.shields.io/badge/ダウンロード-v0.18.1--zh.1-62f08c?style=flat-square&labelColor=0b1a12" alt="ダウンロード"></a>
  <img src="https://img.shields.io/badge/ボード-ESP32--2432S028R-ffb73d?style=flat-square&labelColor=0b1a12" alt="ボード ESP32-2432S028R">
  <img src="https://img.shields.io/badge/ESP--IDF-5.5-62f08c?style=flat-square&labelColor=0b1a12" alt="ESP-IDF 5.5">
  <a href="LICENSE"><img src="https://img.shields.io/badge/コード-MIT-62f08c?style=flat-square&labelColor=0b1a12" alt="MIT"></a>
  <a href="https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR"><img src="https://img.shields.io/badge/ベース-OWLOS_Flight_Radar_0.18.1-6fd0ff?style=flat-square&labelColor=0b1a12" alt="ベース OWLOS Flight Radar 0.18.1"></a>
</p>

<br>

USB につないで Wi-Fi を設定すると、2.8 インチの小さな画面に、いま近くを飛んでいる飛行機が現れます。便名、機種、航空会社、高度、速度、方位まで表示し、右上の家のアイコンからは、船舶、天気、星空、周囲の Wi-Fi 電波にも切り替えられます。

[OWLOS Flight Radar](https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR) を簡体字中国語にしたファームウェアです。レーダーの方位表示から星座名、航空会社名、エラーメッセージまで、画面の文字をすべて中国語に置き換え、ダブルクリックで書き込める Windows 用パッケージを付けました。

> [!NOTE]
> 画面表示と Windows 用スクリプトの案内は**中国語のみ**です。日本語表示には対応していません。

<p align="center"><img src="docs/images/demo.webp" alt="ホーム、レーダー、機体情報、天気、星空、船舶、電波スキャン、5 種類の配色のデモ" width="100%"></p>

<p align="center"><sub>画面はファームウェアの描画コードを PC 上で動かして作成しました。機体、船舶、Wi-Fi の名前はすべて架空のデモデータです。</sub></p>

<p align="center">
  <a href="#できること">機能</a>　·　<a href="#オリジナル版との違い">違い</a>　·　<a href="#必要なもの">必要なもの</a>　·　<a href="#はじめかた">はじめかた</a>　·　<a href="#ご使用の前に">注意事項</a>　·　<a href="#ビルド">ビルド</a>　·　<a href="#データの出典とライセンス">ライセンス</a>
</p>

<br>

## できること

<table>
  <tr>
    <td width="33%" valign="top"><img src="docs/images/screen-radar.png" alt="レーダー"><br><b>レーダー</b><br><sub>近くの機体の位置、航跡、高度別の色分け。表示範囲は 2〜250 km</sub></td>
    <td width="33%" valign="top"><img src="docs/images/screen-route.png" alt="機体情報"><br><b>機体情報</b><br><sub>機種、登録記号、中国語の航空会社名、昇降率、風、スコーク</sub></td>
    <td width="33%" valign="top"><img src="docs/images/screen-weather.png" alt="天気"><br><b>天気</b><br><sub>一周が 24 時間。雲、雨、風、気温、気圧、大気質をまとめて表示</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/images/screen-sky.png" alt="星空"><br><b>星空</b><br><sub>いま頭上にある星座、惑星、太陽と月。計算はボード内で完結</sub></td>
    <td valign="top"><img src="docs/images/screen-ships.png" alt="船舶"><br><b>船舶</b><br><sub>近くの船の名前、種類、速力、状態</sub></td>
    <td valign="top"><img src="docs/images/screen-wifi.png" alt="電波スキャン"><br><b>電波スキャン</b><br><sub>周囲の 2.4 GHz Wi-Fi の強さと混み具合、おすすめチャンネル</sub></td>
  </tr>
</table>

このほか、OpenStreetMap の地図、便の一覧、特定の便のウォッチ、緊急スコークや天気急変の通知も使えます。

<p align="center"><img src="docs/images/themes.png" alt="5 種類の配色：グリーン、ブルー、アンバー、レッド、パープル" width="100%"></p>

## オリジナル版との違い

<p align="center"><img src="docs/images/compare.png" alt="上段が英語のオリジナル版、下段が中国語版" width="100%"></p>

オリジナル版 **0.18.1**（コミット [`8f669df`](https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR/commit/8f669df)）がベースです。このリポジトリの最初のコミットがオリジナルのファイル、2 番目のコミットが中国語化のすべてなので、両者を比べれば変更箇所を一行単位で確認できます。

| 変更 | 内容 |
| --- | --- |
| **画面の文字すべて** | メニュー、設定、エラー、天気、星座、船の種類、警告を中国語に翻訳。便名、機種コード、船名、データ元の名称は原文のまま |
| **レイアウト** | 漢字は英字より背が高いため、行間、ボタン、ラベル、凡例を組み直し、文字の欠けや切れがないか全ページを確認 |
| **初期設定** | グリーンの配色、高度はメートル、範囲 30 km、位置は東京駅（公共のランドマーク。ご自身の場所に変更してください） |
| **液晶の種類** | micro-USB が 1 つの版に多い ILI9341 を初期値に変更。合わない場合は切り替え可能 |
| **地名検索** | 中国語の地名を優先して返すように変更 |
| **更新の通知** | 「新しいバージョンがあります」の表示を停止。案内どおりに更新すると英語版に戻ってしまうため |

| 追加 | 内容 |
| --- | --- |
| **漢字フォント** | 12 px は 10,114 字で、GB2312 と日本語でよく使う漢字をカバー。ほかに 10、14、26 px を用意し、すべて 4 MB のフラッシュに収録。SD カードは不要 |
| **航空会社の中国語名** | 314 社。例：ANA は「全日空」、CES は「东方航空」 |
| **Windows 用の書き込みツール** | ボードの自動認識、書き込み後の検証、起動に失敗したときの互換モードへの自動切り替え。続けて PC 上で Wi-Fi と都市を設定 |
| **USB コマンド 3 種** | `OWLOS SCAN` で Wi-Fi 検索、`OWLOS NET` で接続状態、`OWLOS FIND 大阪` で地名から位置を設定 |
| **中国語版プレビュー** | ボードがなくても PC で全ページを描画可能。このページの画像もこれで作成 |

レーダー、天気、星空などの機能はオリジナルの作者によるもので、計算方法やデータの取得元は変更していません。

## 必要なもの

**ESP32-2432S028R**（通称 CYD、Cheap Yellow Display）と、**データ通信に対応した** micro-USB ケーブル 1 本です。

<p align="center"><img src="docs/images/photo.jpg" alt="実機の写真：透明ケースに入れた ESP32-2432S028R の画面に、中国語版のフライトレーダーが表示されている" width="82%"></p>

<p align="center"><sub>実機の写真です。プライバシー保護のため、地名とレーダー円内の地図にはモザイクをかけています。</sub></p>

| 項目 | 仕様 |
| --- | --- |
| チップ | ESP32 デュアルコア 240 MHz、フラッシュ 4 MB、PSRAM 不要 |
| 液晶 | 2.8 インチ、320×240、ILI9341 |
| タッチ | XPT2046 抵抗膜方式。爪やペン先で押します |
| USB シリアル | CH340 |
| 通信 | 2.4 GHz Wi-Fi |

> [!IMPORTANT]
> 実機で動作を確認したのは、**micro-USB 端子が 1 つだけの** ESP32-2432S028R のみです（毎秒およそ 10〜24 フレーム）。USB 端子が 2 つある版や ST7789 液晶の版は、書き込み時に液晶の種類を切り替えられますが、未確認です。その他のボードには[オリジナル版のファームウェア](https://kirindenis.github.io/OWLOS-FLIGHT-RADAR/)をお使いください。

## はじめかた

### Windows

1. **[flight-radar-zh-v0.18.1-zh.1-windows.zip](https://github.com/kouki777/owlos-flight-radar-zh/raw/main/downloads/flight-radar-zh-v0.18.1-zh.1-windows.zip)** をダウンロードし、**必ず展開**します。
2. ボードを USB でつなぎ、`1-烧录雷达.bat`（書き込み）をダブルクリックして、表示されたポートを確認します。`Y` で進みます。
3. 黄色い案内が出たら、**ボード裏面の BOOT を押し続けます**。緑色で「可以松手」（離してよい）と出たら離します。書き込みは 5〜15 分ほどかかります。途中でケーブルを抜かないでください。
4. 画面の色が正常なら `Y`、おかしければ `N` を入力します。続いてタッチの調整です。十字の中心を爪で約 1 秒押し、**指を離すと**次の十字に進みます。全部で 5 か所です。
5. Wi-Fi を番号で選び、パスワードと都市名を入力します。都市名は日本語でもかまいません。

Wi-Fi や場所をあとから変えるときは `2-改WiFi或位置.bat` を使います。書き込み直しは不要です。ボードが認識されない場合は、CH340 ドライバーを入れるか、別のケーブルを試してください。

### macOS / Linux

**[flight-radar-zh-v0.18.1-zh.1-merged.bin](https://github.com/kouki777/owlos-flight-radar-zh/raw/main/downloads/flight-radar-zh-v0.18.1-zh.1-merged.bin)** をダウンロードし、BOOT を押したまま RST を一度押してダウンロードモードにしてから、次を実行します。

```bash
pip install esptool
esptool --chip esp32 --port /dev/ttyUSB0 --baud 115200 write_flash 0x0 flight-radar-zh-v0.18.1-zh.1-merged.bin
```

Wi-Fi と場所は、画面の歯車から画面上のキーボードで設定します。このコマンドによる書き込みは実機では未確認です。

## 使いかた

| したいこと | 操作 |
| --- | --- |
| 機能を切り替える | 右上の家のアイコンでフクロウのホームに戻り、タイルを選ぶ |
| 機体を詳しく見る | 機体をタップ。「下个」で次の機体、「关注」でウォッチ、「关闭」で閉じる |
| 拡大・縮小、回転 | レーダーの円の中をドラッグで拡大・縮小、外周に沿ってなぞると回転 |
| 配色、明るさ、単位、データ元 | 右下の歯車 |
| タッチを調整し直す | 歯車 → 显示（表示）→ 触摸校准（タッチ調整） |

## ご使用の前に

> [!WARNING]
> 机の上で楽しむためのもので、航空計器ではありません。データには遅れや欠落があります。**航法、衝突回避、その他安全に関わる判断には使用できません。**

- **書き込むと、ボードに入っていたプログラムと設定は消えます。** 必要なものは先に保存してください。
- **オリジナル版のサイトから更新しないでください。** 英語版しかないため、中国語版が上書きされます。
- **Wi-Fi は 2.4 GHz のみ**です。5 GHz には接続できません。
- **Wi-Fi のパスワードは、暗号化されずにボードのフラッシュに保存されます。** 譲渡や廃棄の前に `esptool erase_flash` で全消去してください。
- **設定した位置はデータ提供元のサーバーに送信されます。** 近くの機体、天気、地図の取得に必要なためです。都市名だけの入力でも十分に使えます。
- **飛行機が映らなくても、故障とは限りません。** データはボランティアの受信局によるもので、地域によっては少なめです。範囲を広げるか、データ元を切り替えてみてください。
- **タッチ調整中に BOOT を短く押さないでください。** 液晶の種類が切り替わります。表示が乱れたら、さらに何度か短く押すと元に戻ります。
- **Issue に貼る前にログの確認を。** 付属ツールのログからは Wi-Fi 名、パスワード、位置を除いていますが、公開前にご自身でもご確認ください。

<details>
<summary><b>困ったときは</b></summary>
<br>

| 症状 | 対処 |
| --- | --- |
| 「BOOT 还没按住」（BOOT が押されていない）と出続ける | 裏面には BOOT と RST があります。もう一方のボタンを押し続けてください |
| 画面が白っぽい、色が反転、左右が逆 | 画面の確認で `N` を選ぶと、次の種類に切り替わります |
| タップの位置がずれる | タッチが未調整です。RST を一度押して、5 つの十字を調整し直してください |
| 十字が次に進まない | 約 1 秒押したら指を離します。リリース版の画面には「押し続ける」と表示されますが、こちらが正しい手順です。`main` では修正済みです |
| デモ画面のままになる | Wi-Fi に未接続です。`2-改WiFi或位置.bat` を実行してください |

</details>

## しくみ

```mermaid
flowchart LR
  A["adsb.lol / adsb.fi<br/>飛行機"] --> E
  B["Open-Meteo<br/>天気・大気"] --> E
  C["OpenWaters<br/>船舶"] --> E
  D["OpenStreetMap<br/>地図・地名"] --> E
  E["ESP32<br/>中継サーバーなしで直接取得"] --> F["core/<br/>解析・計算・描画"]
  Z["漢字フォント<br/>10,114 字"] --> F
  F --> G["2.8 インチ液晶<br/>帯状に分割して描画"]
```

ボードが各公開サービスへ直接問い合わせます。中継サーバーもアカウント登録もありません。

```text
core/            画面、解析、描画。ボードに依存しない C のみ
  zh_fonts.c     漢字フォント（自動生成）
  zh_airlines.c  航空会社の中国語名
firmware/        ESP-IDF のファームウェア：液晶、タッチ、Wi-Fi、保存
flasher/         Windows 用の書き込みスクリプト
downloads/       ビルド済みファームウェアとチェックサム
tools/preview/   PC で全ページを描画
tools/zh/        フォントの取得と再生成
```

## ビルド

[ESP-IDF 5.5](https://docs.espressif.com/projects/esp-idf/en/v5.5/esp32/get-started/) が必要です。

```bash
git clone https://github.com/kouki777/owlos-flight-radar-zh.git
cd owlos-flight-radar-zh/firmware
idf.py -DIDF_TARGET=esp32 -DRADAR_DISPLAY=1 build
idf.py -p COM5 flash        # ポートは環境に合わせて変更。書き込み時は BOOT を押し続けます
```

画面の文言を変えて新しい漢字を使うときは、フォントを作り直してからビルドします。

```bash
pip install fonttools brotli pillow
python tools/zh/get_fonts.py
python tools/zh/bake.py
```

> [!NOTE]
> `main` ブランチには、リリース版にない変更が 2 つあります。タッチ調整の案内文の修正と、タッチパネルのない同型ボードを BOOT ボタンだけで操作するためのコンパイルオプション `RADAR_NO_GLASS` です。後者はエミュレーターでのみ試しました。

## データの出典とライセンス

コードはオリジナルと同じ [MIT ライセンス](LICENSE)で、原作者全員の著作権表示を残しています。同梱データと取得データには、それぞれの条件があります。

| 内容 | 出典 | ライセンス |
| --- | --- | --- |
| 飛行機 | [adsb.lol](https://adsb.lol/)、[adsb.fi](https://adsb.fi/)、または各自のキーによる Flightradar24 | adsb.lol は ODbL。その他は各サイトを参照 |
| 船舶 | [Open Waters AIS](https://openwaters.io/ais) | ODbL 1.0、個人利用は無料 |
| 天気・大気 | [Open-Meteo](https://open-meteo.com/) | CC BY 4.0 |
| 地図・地名 | © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors | ODbL |
| 星表 `core/stars.*` | David Nash 氏の [HYG データベース](https://codeberg.org/astronexus/hyg)。本プロジェクトで星名と星座名を翻訳 | CC BY-SA 4.0 |
| 航空会社 `core/airlines.c` | [OpenFlights](https://openflights.org/data.php) | ODbL 1.0 |
| 10・12 px の漢字 | [Fusion Pixel Font](https://github.com/TakWolf/fusion-pixel-font) | OFL 1.1 |
| 14・26 px の漢字 | [Noto Sans SC](https://github.com/notofonts/noto-cjk) | OFL 1.1 |

データ提供元の多くは個人・非商用の利用を想定しています。製品として販売する場合は、事前に各条件をご確認ください。

## 謝辞

**[Denys Kirin](https://github.com/KirinDenis) 氏**と [OWLOS Flight Radar](https://github.com/KirinDenis/OWLOS-FLIGHT-RADAR) のコントリビューターのみなさんに感謝します。画面デザイン、レーダーエンジン、そしてコードの大部分は彼らの作品です。気に入ったら、ぜひオリジナルのリポジトリにもスターをお願いします。

本プロジェクトは独立した中国語改変版で、原作者との提携関係はありません。中国語化に起因する不具合は、オリジナルではなくこちらの Issue へお寄せください。
