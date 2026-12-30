# ESP32-2432S028R 中文飞机雷达（OWLOS Flight Radar 0.18.1 汉化版）烧录脚本
#   Flash    烧录固件，然后校准触摸、选 Wi-Fi、设位置
#   Settings 只改 Wi-Fi 或位置，不重新烧固件，也不用按 BOOT
#
# 全程只打开带屏幕的这一个串口。其他串口只看名字，绝不打开。
param(
    [ValidateSet('Flash', 'Settings')]
    [string]$Mode = 'Flash'
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $Root
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

$LogDir  = Join-Path $Root 'logs'
$LogFile = Join-Path $LogDir 'flash-log.txt'
$BootLog = Join-Path $LogDir 'boot-log.txt'

$script:Sp = $null          # 打开着的串口
$script:Loader = $null      # 用这个串口控制复位和烧录
$script:Rx = ''             # 从板子收到、还没处理的文字

function Say([string]$Text, [string]$Color = 'White') { Write-Host $Text -ForegroundColor $Color }

function Log([string]$Text) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Text
    Add-Content -LiteralPath $LogFile -Value $line -Encoding UTF8
}

function Ask-YesNo([string]$Question) {
    while ($true) {
        $a = (Read-Host "$Question (Y/N)").Trim().ToUpper()
        if ($a -eq 'Y') { return $true }
        if ($a -eq 'N') { return $false }
    }
}

# 只向 Windows 查询串口清单，不会打开任何串口，也就不会让板子重启。
function Get-SerialPorts {
    $list = @()
    foreach ($d in @(Get-CimInstance -ClassName Win32_PnPEntity -Filter "PNPClass='Ports'")) {
        if ($d.Name -match '\((COM\d+)\)') {
            $list += New-Object PSObject -Property @{
                Port = $Matches[1]; Name = $d.Name; Id = $d.PNPDeviceID
            }
        }
    }
    return , $list
}

# 在 $Before 里有、在 $After 里没有的串口
function Get-Missing($Before, $After) {
    $keys = @($After | ForEach-Object { $_.Port + '|' + $_.Id })
    return , @($Before | Where-Object { $keys -notcontains ($_.Port + '|' + $_.Id) })
}

function Get-UsbModel([string]$Id) { return (($Id -split '\\')[0..1] -join '\') }

function Find-RadarBoard {
    $before = Get-SerialPorts
    # 雷达板子用 CH340 串口芯片。只有一块 CH340 时可以直接认，否则靠拔插认。
    $ch340 = @($before | Where-Object { $_.Id -match 'VID_1A86&PID_7523' })
    if ($ch340.Count -eq 1) {
        Say ''
        Say ('找到雷达板子：' + $ch340[0].Name) 'Green'
        foreach ($o in @($before | Where-Object { $_.Port -ne $ch340[0].Port })) {
            Say ('  不会碰：' + $o.Name) 'DarkGray'
            Log ('not touched: ' + $o.Name)
        }
        if (Ask-YesNo '就用它吗？（不确定就选 N，改用拔插来认）') {
            Log ('board: ' + $ch340[0].Name)
            return $ch340[0].Port
        }
    }
    Say ''
    Say '现在电脑上的串口：' 'Cyan'
    if ($before.Count -eq 0) { Say '  （一个都没有）' }
    foreach ($p in $before) { Say ('  ' + $p.Name) }
    Say ''
    Say '第 1 步：请【拔掉雷达这块板子】（带屏幕的那块）的 USB 线。' 'Yellow'
    Say '         其他 USB 设备不要动。' 'Yellow'

    $gone = @()
    $limit = (Get-Date).AddSeconds(180)
    while ($gone.Count -eq 0) {
        if ((Get-Date) -gt $limit) {
            throw '等了 3 分钟，没有串口消失。可能是 USB 线只能充电不能传数据，或者没装 CH340 驱动。'
        }
        Start-Sleep -Milliseconds 500
        $gone = Get-Missing $before (Get-SerialPorts)
    }
    Start-Sleep -Seconds 2
    $without = Get-SerialPorts
    $gone = Get-Missing $before $without
    if ($gone.Count -ne 1) {
        throw ('同时有 {0} 个串口发生变化，分不清哪块是带屏幕的板子，已停止。请只拔带屏幕那一块再试。' -f $gone.Count)
    }
    Say ('  看到了，拔掉的是：' + $gone[0].Name) 'Green'
    Say ''
    Say '第 2 步：请把它【插回去】（最好插回同一个 USB 口）。' 'Yellow'

    $new = @()
    $limit = (Get-Date).AddSeconds(180)
    while ($new.Count -eq 0) {
        if ((Get-Date) -gt $limit) { throw '等了 3 分钟，板子没有重新出现。' }
        Start-Sleep -Milliseconds 500
        $new = Get-Missing (Get-SerialPorts) $without
    }
    Start-Sleep -Seconds 2
    $now = Get-SerialPorts
    $new = Get-Missing $now $without
    if ($new.Count -ne 1) {
        throw ('同时出现了 {0} 个新串口，分不清哪块是带屏幕的板子，已停止。' -f $new.Count)
    }
    if ((Get-UsbModel $new[0].Id) -ne (Get-UsbModel $gone[0].Id)) {
        throw '插回来的和拔掉的不是同一种设备，已停止。'
    }

    $board = $new[0]
    $others = @($now | Where-Object { $_.Port -ne $board.Port })
    Say ''
    Say ('  雷达板子 = ' + $board.Name) 'Green'
    foreach ($o in $others) { Say ('  不会碰   = ' + $o.Name) 'DarkGray' }
    Log ('board: ' + $board.Name)
    foreach ($o in $others) { Log ('not touched: ' + $o.Name) }
    Say ''
    if (-not (Ask-YesNo '刚才拔插的，确定是带屏幕的雷达板子吗？')) {
        throw '你选择了“否”，已停止，没有写入任何东西。'
    }
    return $board.Port
}

Add-Type -IgnoreWarnings -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Ports;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using Microsoft.Win32.SafeHandles;

// 和 ESP32 芯片自带的烧录程序（ROM bootloader）对话，协议见乐鑫官方文档。
// 串口只在打开时设置一次。有些 CH340 驱动在反复设置串口时会报错
// “设备没有发挥作用”，esptool 就是卡在这里。
public class CydLoader
{
    const int BlockSize = 0x400;
    readonly SerialPort port;
    readonly SafeFileHandle handle;
    readonly Queue<byte> rx = new Queue<byte>();

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool EscapeCommFunction(SafeFileHandle file, uint function);

    public CydLoader(SerialPort openPort)
    {
        port = openPort;
        if (port == null) return;
        FieldInfo field = port.BaseStream.GetType().GetField("_handle", BindingFlags.NonPublic | BindingFlags.Instance);
        if (field != null) handle = field.GetValue(port.BaseStream) as SafeFileHandle;
    }

    // ---- 串口底层（测试时会被替换） ----

    // rts=true 拉低复位脚，dtr=true 拉低 BOOT 脚。直接改电平，不重新设置串口。
    protected virtual void SetLines(bool dtr, bool rts)
    {
        if (handle == null)
        {
            port.DtrEnable = dtr;
            port.RtsEnable = rts;
            return;
        }
        SetLine(dtr ? 5u : 6u);
        SetLine(rts ? 3u : 4u);
    }

    void SetLine(uint function)
    {
        for (int i = 0; i < 5; i++)
        {
            if (EscapeCommFunction(handle, function)) return;
            Thread.Sleep(20);
        }
        throw new IOException("USB line control failed, error " + Marshal.GetLastWin32Error());
    }

    protected virtual void PortWrite(byte[] data) { port.Write(data, 0, data.Length); }

    protected virtual byte[] PortRead()
    {
        int n = port.BytesToRead;
        if (n <= 0) return new byte[0];
        byte[] data = new byte[n];
        int got = port.Read(data, 0, n);
        Array.Resize(ref data, got);
        return data;
    }

    // ---- 复位 ----

    // 正常重启，运行板子里的程序
    public virtual void ResetToApp()
    {
        rx.Clear();
        SetLines(false, true);
        Thread.Sleep(150);
        SetLines(false, false);
    }

    // 复位并返回芯片开机时说的话，由它判断有没有按住 BOOT
    public virtual string ResetAndListen()
    {
        SetLines(false, true);
        Thread.Sleep(120);
        PortRead();
        rx.Clear();
        SetLines(true, false);
        Thread.Sleep(400);
        SetLines(false, false);
        Thread.Sleep(100);
        return Encoding.ASCII.GetString(PortRead());
    }

    // ---- 协议 ----

    byte NextByte(DateTime deadline)
    {
        while (rx.Count == 0)
        {
            foreach (byte b in PortRead()) rx.Enqueue(b);
            if (rx.Count > 0) break;
            if (DateTime.UtcNow > deadline) throw new TimeoutException("no reply from chip");
            Thread.Sleep(1);
        }
        return rx.Dequeue();
    }

    byte[] ReadPacket(DateTime deadline)
    {
        while (NextByte(deadline) != 0xC0) { }
        List<byte> packet = new List<byte>();
        while (true)
        {
            byte b = NextByte(deadline);
            if (b == 0xC0)
            {
                if (packet.Count == 0) continue;
                return packet.ToArray();
            }
            if (b == 0xDB)
            {
                b = NextByte(deadline);
                b = b == 0xDC ? (byte)0xC0 : (byte)0xDB;
            }
            packet.Add(b);
        }
    }

    byte[] Command(byte op, byte[] body, uint checksum, int timeoutMs, out uint value)
    {
        List<byte> raw = new List<byte>(body.Length + 8);
        raw.Add(0);
        raw.Add(op);
        raw.AddRange(BitConverter.GetBytes((ushort)body.Length));
        raw.AddRange(BitConverter.GetBytes(checksum));
        raw.AddRange(body);
        List<byte> framed = new List<byte>(raw.Count + 32);
        framed.Add(0xC0);
        foreach (byte b in raw)
        {
            if (b == 0xC0) { framed.Add(0xDB); framed.Add(0xDC); }
            else if (b == 0xDB) { framed.Add(0xDB); framed.Add(0xDD); }
            else framed.Add(b);
        }
        framed.Add(0xC0);
        PortWrite(framed.ToArray());

        DateTime deadline = DateTime.UtcNow.AddMilliseconds(timeoutMs);
        while (true)
        {
            byte[] p = ReadPacket(deadline);
            if (p.Length < 10 || p[0] != 1 || p[1] != op) continue;
            value = BitConverter.ToUInt32(p, 4);
            byte[] reply = new byte[p.Length - 8];
            Array.Copy(p, 8, reply, 0, reply.Length);
            return reply;
        }
    }

    byte[] Check(string what, byte op, byte[] body, uint checksum, int timeoutMs, int replyLength)
    {
        uint value;
        byte[] reply = Command(op, body, checksum, timeoutMs, out value);
        int at = reply.Length >= replyLength + 2 ? replyLength : 0;
        if (reply[at] != 0) throw new InvalidOperationException(what + " failed, chip error " + reply[at + 1]);
        if (at != replyLength) throw new InvalidOperationException(what + ": short reply");
        return reply;
    }

    static byte[] Words(params uint[] words)
    {
        List<byte> data = new List<byte>();
        foreach (uint w in words) data.AddRange(BitConverter.GetBytes(w));
        return data.ToArray();
    }

    public bool Sync()
    {
        byte[] body = new byte[36];
        body[0] = 7; body[1] = 7; body[2] = 0x12; body[3] = 0x20;
        for (int i = 4; i < 36; i++) body[i] = 0x55;
        PortRead();
        rx.Clear();
        try
        {
            uint value;
            Command(8, body, 0, 200, out value);
        }
        catch (TimeoutException) { return false; }
        Thread.Sleep(150);   // 芯片会连回 8 次，丢掉多余的
        PortRead();
        rx.Clear();
        return true;
    }

    public bool IsEsp32()
    {
        uint value;
        Command(0x0A, Words(0x40001000), 0, 3000, out value);
        return value == 0x00F01D83;
    }

    public void AttachFlash()
    {
        Check("attach flash", 0x0D, Words(0, 0), 0, 3000, 0);
        Check("set flash size", 0x0B, Words(0, 0x400000, 0x10000, 0x1000, 0x100, 0xFFFF), 0, 3000, 0);
    }

    // 开始写一段。芯片会先把这一段擦掉。返回要写多少块。
    public int BeginWrite(int size, uint offset)
    {
        int blocks = (size + BlockSize - 1) / BlockSize;
        Check("erase", 2, Words((uint)size, (uint)blocks, BlockSize, offset), 0, 120000, 0);
        return blocks;
    }

    public void WriteBlock(byte[] data, int index)
    {
        byte[] body = new byte[16 + BlockSize];
        Array.Copy(Words(BlockSize, (uint)index, 0, 0), body, 16);
        int start = index * BlockSize;
        uint checksum = 0xEF;
        for (int i = 0; i < BlockSize; i++)
        {
            byte b = start + i < data.Length ? data[start + i] : (byte)0xFF;
            body[16 + i] = b;
            checksum ^= b;
        }
        for (int attempt = 1; ; attempt++)
        {
            try { Check("write", 3, body, checksum, 5000, 0); return; }
            catch (TimeoutException) { if (attempt == 3) throw; }
            catch (InvalidOperationException) { if (attempt == 3) throw; }
        }
    }

    public string FlashMd5(int size, uint offset)
    {
        byte[] reply = Check("verify", 0x13, Words(offset, (uint)size, 0, 0), 0, 60000, 32);
        return Encoding.ASCII.GetString(reply, 0, 32).ToLowerInvariant();
    }
}
'@

function Close-Port {
    if ($null -ne $script:Sp) { try { $script:Sp.Close() } catch { } }
    $script:Sp = $null
    $script:Loader = $null
}

# 打开雷达的串口。被占用、USB 断开都会说明情况并等待，而不是直接失败。
function Open-Port([string]$Port) {
    if ($Port -notmatch '^COM\d+$') { throw '内部错误：没有指定串口。' }
    Close-Port
    $told = ''
    $limit = (Get-Date).AddMinutes(5)
    while ((Get-Date) -lt $limit) {
        $here = @(Get-SerialPorts | Where-Object { $_.Port -eq $Port }).Count -gt 0
        if (-not $here) {
            if ($told -ne 'gone') {
                Say "  $Port 从电脑上消失了，USB 线可能松了。请把线插紧，或者换一根线。" 'Yellow'
                Log 'usb: port disappeared'
                $told = 'gone'
            }
            Start-Sleep -Seconds 1
            continue
        }
        $sp = New-Object System.IO.Ports.SerialPort($Port, 115200)
        $sp.Encoding = [Text.Encoding]::UTF8
        $sp.DtrEnable = $false
        $sp.RtsEnable = $false
        $sp.ReadBufferSize = 65536
        $sp.WriteTimeout = 5000
        try {
            $sp.Open()
            [GC]::SuppressFinalize($sp.BaseStream)   # 拔线时 .NET 会在这里崩溃
            $script:Sp = $sp
            $script:Loader = New-Object CydLoader($sp)
            return
        }
        catch {
            $e = $_.Exception
            while ($null -ne $e.InnerException) { $e = $e.InnerException }
            if ($told -ne 'busy') {
                Say "  打不开 $Port：$($e.Message)" 'Yellow'
                Say '  请关掉连着雷达板子的其他软件（之前的黑窗口、串口监视器、Arduino IDE 等）。我会一直重试。' 'Yellow'
                Log ('usb: open failed: ' + $e.Message)
                $told = 'busy'
            }
            Start-Sleep -Seconds 1
        }
    }
    throw "等了 5 分钟还是打不开 $Port。"
}

# 不停地替用户按 RST，直到发现 BOOT 被按住。
function Connect-Loader([string]$Port) {
    Say ''
    Say '================ 现在请按住 BOOT ================' 'Yellow'
    Say '  板子背面有两个小按键：BOOT 和 RST（或 EN）。' 'Yellow'
    Say '  按住 BOOT 不放就行，不用按 RST，也不用按回车。' 'Yellow'
    Say '  分不清就先按住其中一个，等 5 秒看下面的提示，不对再换另一个。' 'Yellow'
    Say '=================================================' 'Yellow'
    $last = ''
    $limit = (Get-Date).AddMinutes(5)
    while ((Get-Date) -lt $limit) {
        try {
            $text = $script:Loader.ResetAndListen()
            $state = 'quiet'
            if ($text -match 'waiting for download') { $state = 'loader' }
            elseif ($text -match 'boot:0x1') { $state = 'app' }
            if ($state -ne 'app') {
                for ($i = 0; $i -lt 5; $i++) {
                    if ($script:Loader.Sync()) {
                        Say '  √ 进入烧录模式了！现在可以松手。' 'Green'
                        Log 'loader: connected'
                        return
                    }
                }
            }
            if ($state -ne $last) {
                Log "loader: waiting, state=$state"
                if ($state -eq 'app') { Say '  · 板子在正常启动，BOOT 还没按住。如果你正按着一个键，换另一个。' }
                elseif ($state -eq 'quiet') { Say '  · 板子没有出声，你按住的多半是 RST，换另一个。' }
                else { Say '  · BOOT 按对了，继续按住……' 'Green' }
                $last = $state
            }
        }
        catch {
            Log ('loader: usb error: ' + $_.Exception.Message)
            Say '  · USB 断了一下，正在重新连接。按键时请扶稳板子，别碰到线。' 'Yellow'
            Open-Port $Port
        }
    }
    throw '等了 5 分钟，没有等到 BOOT 被按住。没有写入任何东西，可以随时再运行一次。'
}


# $Set：firmware（正常速度）或 firmware\兼容模式（闪存慢一档，给挑剔的板子用）
function Write-Firmware([string]$Port, [string]$Set) {
    $dir = Join-Path $Root $Set
    $blank = New-Object byte[] 0x7000               # 清掉旧程序留下的设置
    for ($i = 0; $i -lt $blank.Length; $i++) { $blank[$i] = 0xFF }
    $parts = @(
        @(0x1000, 'bootloader.bin'), @(0x8000, 'partitions.bin'), @(0x9000, ''), @(0x10000, 'radar.bin')
    ) | ForEach-Object {
        $data = if ($_[1]) { [IO.File]::ReadAllBytes((Join-Path $dir $_[1])) } else { $blank }
        New-Object PSObject -Property @{ Offset = $_[0]; Name = $_[1]; Data = $data }
    }
    $total = ($parts | ForEach-Object { $_.Data.Length } | Measure-Object -Sum).Sum
    $md5 = [Security.Cryptography.MD5]::Create()

    if ($null -eq $script:Sp) { Open-Port $Port }
    for ($try = 1; $try -le 6; $try++) {
        Connect-Loader $Port
        try {
            if (-not $script:Loader.IsEsp32()) { throw '这块板子的芯片不是普通 ESP32，不像那块带屏幕的板子。' }
            $script:Loader.AttachFlash()
            Say ''
            Say '正在烧录（要 5 到 15 分钟，开头擦除时会停十几秒），别拔线，也别点这个窗口……' 'Cyan'
            $done = 0
            $shown = -1
            foreach ($p in $parts) {
                $blocks = $script:Loader.BeginWrite($p.Data.Length, $p.Offset)
                for ($b = 0; $b -lt $blocks; $b++) {
                    $script:Loader.WriteBlock($p.Data, $b)
                    $at = $done + [Math]::Min(($b + 1) * 1024, $p.Data.Length)
                    $percent = [int][Math]::Floor($at * 100 / $total)
                    if ($percent -ne $shown) {
                        $bar = ('#' * [int][Math]::Floor($percent / 4)).PadRight(25, '-')
                        Write-Host ("`r  [{0}] {1,3}%" -f $bar, $percent) -NoNewline
                        $shown = $percent
                    }
                }
                $want = ([BitConverter]::ToString($md5.ComputeHash($p.Data)) -replace '-', '').ToLowerInvariant()
                if ($script:Loader.FlashMd5($p.Data.Length, $p.Offset) -ne $want) { throw "$($p.Name) 校验不一致" }
                $done += $p.Data.Length
            }
            Write-Host ''
            Say '  √ 烧录完成，校验通过。' 'Green'
            Log "$Set written and verified, try $try"
            return
        }
        catch {
            Write-Host ''
            $why = $_.Exception
            while ($null -ne $why.InnerException) { $why = $why.InnerException }
            Log "write try $try failed: $($why.Message)"
            if ($why.Message -match '不是普通 ESP32') { throw $why.Message }
            Say "  中途断了：$($why.Message)" 'Yellow'
            Say '  没关系，板子不会坏，从头再来一次。' 'Yellow'
            Open-Port $Port
        }
    }
    throw '试了 6 次还是没烧完。多半是 USB 线或 USB 口不稳，换一根线、换电脑后面的 USB 口再试。'
}

# ---- 和运行中的雷达通过 USB 串口说话 ----

# 把收到的文字存进日志，去掉 Wi-Fi 名称、位置和网址，然后清空。
function Clear-Rx {
    if ($script:Rx -ne '') {
        $t = $script:Rx -replace 'OWLOS CFG [^\n]*', 'OWLOS CFG ***' -replace 'network "[^"]*"', 'network "***"' -replace 'hex=[0-9a-f]+', 'hex=***' -replace '(?m)^OWLOS (PLANE|SEL)[^\n]*\n?', '' -replace '"(lat|lon|gs)":-?[\d.]*', '"$1":***' `
            -replace 'OWLOS HOME ok [^\n]*', 'OWLOS HOME ok ***' -replace 'home -?\d+\.\d+ -?\d+\.\d+', 'home ***' -replace 'where home is: HTTP (\d+)[^\n]*', 'where home is: HTTP $1 ***' `
            -replace 'https?://\S+', 'url ***' -replace '\b\d+\.\d+\.\d+\.\d+\b', 'ip ***'
        Add-Content -LiteralPath $BootLog -Value $t -Encoding UTF8
        $script:Rx = ''
    }
}

$Crash = 'assert failed|Guru Meditation|abort\(\) was called|CORE DUMP START|flash read err|invalid header'

# 等到板子发来符合 $Pattern 的内容；等不到就返回 $null。
function Wait-Rx([string]$Pattern, [double]$Seconds) {
    $limit = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $limit) {
        $script:Rx += $script:Sp.ReadExisting()
        $m = [regex]::Match($script:Rx, $Pattern)
        if ($m.Success) { return $m }
        if ($script:Rx -match $Crash) {
            Log ('board crashed: ' + $Matches[0])
            throw 'CRASH'
        }
        Start-Sleep -Milliseconds 100
    }
    return $null
}

function Send-Board([string]$Command) {
    Clear-Rx
    $script:Sp.Write($Command + "`n")
}

# 板子忙的时候可能听不到，没回应就再问
function Ask-Board([string]$Command, [string]$Pattern, [double]$Seconds, [int]$Times = 3) {
    for ($i = 1; $i -le $Times; $i++) {
        Send-Board $Command
        $m = Wait-Rx $Pattern $Seconds
        if ($m) { return $m }
    }
    return $null
}

# 返回：$true 在跑，$false 起不来
function Open-Board([string]$Port) {
    Say ''
    Say '正在启动雷达……' 'Cyan'
    if ($null -eq $script:Sp) { Open-Port $Port }
    for ($i = 1; $i -le 3; $i++) {
        [void]$script:Sp.ReadExisting()
        $script:Rx = ''
        $script:Loader.ResetToApp()     # 等于按一次 RST
        try {
            [void](Wait-Rx 'OWLOS READY|app_init: ELF' 8)
            $m = Ask-Board 'OWLOS HELLO' 'OWLOS READY flight-radar (\S+)' 4 4
            if ($m) {
                Say '  √ 雷达已经在跑了。' 'Green'
                Log ('boot: running, version ' + $m.Groups[1].Value)
                return $true
            }
        }
        catch { if ($_.Exception.Message -ne 'CRASH') { throw } }
        if ($script:Rx -match 'waiting for download') { Say '  请松开 BOOT。' 'Yellow' }
        Log "boot: try $i failed"
        Clear-Rx
    }
    return $false
}

function Get-WifiList {
    $done = Ask-Board 'OWLOS SCAN' 'wifi_scan done count=(-?\d+)' 25 2
    if (-not $done) { Log 'wifi: scan timeout'; return , @() }
    $best = @{}
    foreach ($m in [regex]::Matches($script:Rx, 'wifi_ap rssi=(-?\d+) open=([01]) hex=([0-9a-f]+)')) {
        $hex = $m.Groups[3].Value
        $rssi = [int]$m.Groups[1].Value
        if (-not $best.ContainsKey($hex) -or $best[$hex].Rssi -lt $rssi) {
            $bytes = New-Object byte[] ($hex.Length / 2)
            for ($i = 0; $i -lt $bytes.Length; $i++) { $bytes[$i] = [Convert]::ToByte($hex.Substring($i * 2, 2), 16) }
            $best[$hex] = New-Object PSObject -Property @{
                Rssi = $rssi; Open = ($m.Groups[2].Value -eq '1'); Name = [Text.Encoding]::UTF8.GetString($bytes)
            }
        }
    }
    $list = @($best.Values | Sort-Object -Property Rssi -Descending)
    Log ('wifi: scan found ' + $list.Count)
    return , $list
}

# 密码只经过这台电脑和 USB 线，不写进日志，也不留在文件夹里。
function Read-Password {
    while ($true) {
        $secure = Read-Host 'Wi-Fi 密码（显示为星号；直接回车=返回列表）' -AsSecureString
        $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
        try { $pw = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
        finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
        if ($pw -eq '') { return $null }
        $n = [Text.Encoding]::UTF8.GetByteCount($pw)
        if ($n -ge 8 -and $n -le 63) { return $pw }
        Say '  Wi-Fi 密码应该是 8 到 63 位，请重新输入。' 'Red'
    }
}

function To-Json([string]$s) { return $s.Replace('\', '\\').Replace('"', '\"') }

function Send-Setting([string]$Json) {
    $m = Ask-Board ('OWLOS SET ' + $Json) 'OWLOS (OK|ERR[^\n]*)' 8 3
    if (-not $m -or $m.Groups[1].Value -ne 'OK') {
        Log ('setting refused: ' + $(if ($m) { $m.Groups[1].Value.Trim() } else { 'no answer' }))
        throw '板子没有保存设置，请再运行一次“2-改WiFi或位置”。'
    }
}

# 返回 $true：连上了
function Set-Wifi {
    $list = $null
    while ($true) {
        if ($null -eq $list) {
            Say ''
            Say '雷达正在搜索附近的 Wi-Fi（十秒左右）……' 'Cyan'
            $list = Get-WifiList
        }
        Say ''
        if ($list.Count -eq 0) { Say '  没有搜到 Wi-Fi。' 'Yellow' }
        for ($i = 0; $i -lt $list.Count; $i++) {
            $w = $list[$i]
            $level = if ($w.Rssi -ge -60) { '信号强' } elseif ($w.Rssi -ge -75) { '信号中' } else { '信号弱' }
            $lock = if ($w.Open) { '，无密码' } else { '' }
            Say ('  {0,2})  {1}   （{2}{3}）' -f ($i + 1), $w.Name, $level, $lock)
        }
        Say '   0)  先不联网（只能看演示画面，以后可以在屏幕上设置）' 'DarkGray'
        Say '   R)  重新搜索' 'DarkGray'
        $a = (Read-Host '输入你家 Wi-Fi 前面的数字，按回车').Trim().ToUpper()
        if ($a -eq 'R') { $list = $null; continue }
        if ($a -eq '0') { Log 'wifi: skipped'; return $false }
        $n = 0
        if (-not [int]::TryParse($a, [ref]$n) -or $n -lt 1 -or $n -gt $list.Count) { Say '  没有这个选项。' 'Red'; continue }
        $w = $list[$n - 1]
        $pw = ''
        if (-not $w.Open) {
            Say ('  选了：' + $w.Name) 'Green'
            $pw = Read-Password
            if ($null -eq $pw) { continue }
        }
        Send-Setting ('{"ssid":"' + (To-Json $w.Name) + '","pass":"' + (To-Json $pw) + '"}')
        $pw = $null
        Say ''
        Say '正在连 Wi-Fi（最多一分钟）……' 'Cyan'
        $why = 0
        $limit = (Get-Date).AddSeconds(60)
        while ((Get-Date) -lt $limit) {
            $m = Ask-Board 'OWLOS NET' 'OWLOS NET up=(\d) why=(\d) sky=(\d) planes=(\d+)' 4 1
            if ($m -and $m.Groups[1].Value -eq '1') {
                Say '  √ Wi-Fi 连上了。' 'Green'
                Log 'wifi: up'
                return $true
            }
            if ($m) { $why = [int]$m.Groups[2].Value }
            Start-Sleep -Seconds 2
        }
        Log "wifi: not up, why=$why"
        if ($why -eq 2) { Say '  没连上，多半是密码不对。' 'Yellow' } else { Say '  没连上。离路由器近一点，或者换一个 2.4GHz 的 Wi-Fi 试试。' 'Yellow' }
        if (-not (Ask-YesNo '重新选一次 Wi-Fi 吗？')) { return $false }
    }
}

function Set-Home {
    while ($true) {
        Say ''
        Say '雷达要知道你在哪里，才能显示你头顶的飞机。' 'Cyan'
        Say '输入城市和区就够了，中文、英文、日文都行，比如：北京 朝阳区、上海、大阪、Osaka。'
        $a = (Read-Host '你在哪里？（直接回车 = 不改，新板子默认是东京站）').Trim()
        if ($a -eq '') { Log 'home: kept'; return }
        $a = $a -replace '[\r\n]', ' '
        if ([Text.Encoding]::UTF8.GetByteCount($a) -gt 60) { Say '  太长了，只写城市和区就行。' 'Red'; continue }
        Say '  正在查找……'
        $m = Ask-Board ('OWLOS FIND ' + $a) 'OWLOS HOME (none|ok "([^"]*)" "([^"]*)")' 45 1
        if (-not $m) { Log 'home: no answer'; Say '  没有查到结果，可能是网络慢，再试一次。' 'Yellow'; continue }
        if ($m.Groups[1].Value -eq 'none') { Log 'home: not found'; Say '  没找到这个地方，换个写法试试（比如只写城市名，或者用英文）。' 'Yellow'; continue }
        $where = (@($m.Groups[3].Value, $m.Groups[2].Value) | Where-Object { $_ }) -join ' '
        Log 'home: set'
        if ($where -eq '') { $where = $a }
        if (Ask-YesNo ('  找到了：' + $where + '。对吗？')) { return }
    }
}

function Set-Screen {
    Say ''
    Say '看一眼屏幕：应该是【黑底绿格子，左上角一个十字，下面写着“触摸校准”】。' 'Cyan'
    $screen = 0
    while (-not (Ask-YesNo '画面对吗？（发白、颜色反了、字左右颠倒都选 N）')) {
        $screen = ($screen + 1) % 3
        Send-Setting ('{"screen":' + $screen + '}')
        Start-Sleep -Seconds 2
        Say '  换了一种屏幕类型，再看一眼。' 'Green'
    }
    Log "screen ok, type=$screen"
}

function Wait-Touch {
    Say ''
    Say '接着校准触摸：用【指甲或笔尖】按住屏幕上的十字中心一秒，松手后它会跳到下一个，一共 5 个。' 'Cyan'
    Say '做完这里会自动继续。想跳过就在这个窗口按一下回车。' 'DarkGray'
    $limit = (Get-Date).AddMinutes(5)
    $skip = $false
    while (-not $skip -and (Get-Date) -lt $limit) {
        # 板子回答 1 = 还在等十字，0 = 已经校准完
        $m = Ask-Board 'OWLOS SKY ON' 'OWLOS ALIGN (\d)' 3 1
        if ($m -and $m.Groups[1].Value -eq '0') {
            Send-Board 'OWLOS SKY OFF'
            Say '  √ 触摸校准好了。' 'Green'
            Log 'touch: aligned'
            return
        }
        for ($i = 0; $i -lt 10 -and -not $skip; $i++) {
            Start-Sleep -Milliseconds 100
            try { if ([Console]::KeyAvailable) { $skip = [Console]::ReadKey($true).Key -eq 'Enter' } } catch { }
        }
    }
    Send-Board 'OWLOS SKY OFF'
    Send-Board 'OWLOS SKIP'
    Log 'touch: skipped'
    Say '  先跳过了。以后可以在屏幕上点：齿轮 → 显示 → 触摸校准。' 'Yellow'
}

function Show-Sky {
    Say ''
    Say '正在等第一批飞机（最多一分钟）……' 'Cyan'
    $limit = (Get-Date).AddSeconds(60)
    while ((Get-Date) -lt $limit) {
        $m = Ask-Board 'OWLOS NET' 'OWLOS NET up=(\d) why=(\d) sky=(\d) planes=(\d+)' 4 1
        if ($m -and $m.Groups[1].Value -eq '1' -and $m.Groups[3].Value -eq '1') {
            $n = [int]$m.Groups[4].Value
            Log "sky: ok, planes=$n"
            if ($n -gt 0) { Say "  √ 收到实时数据，现在附近有 $n 架飞机！" 'Green' } else { Say '  √ 收到实时数据，这会儿附近没有飞机，把范围调大一点就能看到。' 'Green' }
            return
        }
        Start-Sleep -Seconds 3
    }
    Log 'sky: no data yet'
    Say '  还没拿到飞机数据，它会自己一直重试。过几分钟还是没有，可以在屏幕的设置里换一个数据源。' 'Yellow'
}

# ---- main ----
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
Remove-Item -LiteralPath $BootLog -Force -ErrorAction SilentlyContinue
$exitCode = 0
try {
    Log "==== start, mode=$Mode ===="
    Say '=== 中文飞机雷达 ===' 'Cyan'
    $port = Find-RadarBoard
    if ($Mode -eq 'Flash') {
        Write-Firmware $port 'firmware'
        $ok = Open-Board $port
        if (-not $ok) {
            Say ''
            Say '这块板子的闪存跟不上正常速度，换兼容模式再烧一次就好。' 'Yellow'
            Log 'boot failed, using the slow set'
            Write-Firmware $port 'firmware\兼容模式'
            $ok = Open-Board $port
        }
        if (-not $ok) { throw '烧好了但没有启动成功。日志在 logs 文件夹里，可以带着它到 GitHub 提 Issue。' }
        Set-Screen
        Wait-Touch
    }
    elseif (-not (Open-Board $port)) {
        throw '雷达没有回应。如果这块板子还没烧过雷达，请先运行“1-烧录雷达”。'
    }
    if (Set-Wifi) {
        Set-Home
        Show-Sky
    }
    Say ''
    Say '全部完成。以后只要给它供电就会自己跑。' 'Green'
    Log 'DONE'
}
catch {
    $exitCode = 1
    $msg = $_.Exception.Message
    if ($msg -eq 'CRASH') { $msg = '板子运行时重启了。日志在 logs 文件夹里，可以带着它到 GitHub 提 Issue。' }
    Say ''
    Say ('停止：' + $msg) 'Red'
    Log ('STOPPED: ' + $msg)
}
finally {
    Clear-Rx
    Close-Port
}
exit $exitCode
