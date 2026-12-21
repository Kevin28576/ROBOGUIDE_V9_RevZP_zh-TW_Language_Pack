// 將 ROBOGUIDE 的 zh（簡體）衛星資源組件轉成 zh-TW（繁體）
// 用法: Hant.exe <zh 資料夾> <輸出 zh-TW 資料夾>
using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Reflection.Emit;
using System.Resources;
using System.Runtime.InteropServices;
using System.Text;

static class Hant
{
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    static extern int LCMapStringEx(string locale, uint flags, string src, int srcLen,
        StringBuilder dest, int destLen, IntPtr ver, IntPtr res, IntPtr param);
    const uint LCMAP_TRADITIONAL_CHINESE = 0x04000000;

    // 台灣慣用詞。依序套用：同一段內先長後短，後面的規則會作用在前面規則的結果上
    static readonly string[,] Terms = {
        // --- 單字（LCMapString 沒轉或轉錯的）
        {"特征","特徵"}, {"合并","合併"}, {"合並","合併"}, {"并","並"}, {"于","於"}, {"后","後"}, {"么","麼"}, {"涂","塗"}, {"采","採"}, {"注冊","註冊"},
        {"這里","這裡"}, {"那里","那裡"}, {"哪里","哪裡"}, {"里面","裡面"}, {"復制","複製"},

        // --- 一般電腦用語
        {"文件夾","資料夾"}, {"文件","檔案"}, {"默認值","預設值"}, {"默認","預設"}, {"缺省","預設"},
        {"設置","設定"}, {"菜單欄","選單列"}, {"菜單","選單"}, {"窗口","視窗"}, {"鼠標","滑鼠"},
        {"軟件","軟體"}, {"軟體包","套件"}, {"硬件","硬體"}, {"數據","資料"}, {"信息","訊息"},
        {"另存為","另存新檔"}, {"保存","儲存"}, {"存儲","儲存"}, {"打開","開啟"}, {"視圖","檢視"},
        {"工具欄","工具列"}, {"狀態欄","狀態列"}, {"標題欄","標題列"}, {"圖標","圖示"},
        {"以太網","乙太網路"}, {"網絡","網路"}, {"在線","線上"}, {"加載","載入"}, {"卸載","解除安裝"},
        {"創建","建立"}, {"新建","新增"}, {"添加","新增"}, {"對象","物件"}, {"光標","游標"},
        {"坐標","座標"}, {"用戶","使用者"}, {"字體","字型"}, {"屏幕","螢幕"}, {"分辨率","解析度"},
        {"打印","列印"}, {"導入","匯入"}, {"導出","匯出"}, {"運行","執行"}, {"激活","啟用"},
        {"兼容","相容"}, {"服務器","伺服器"}, {"客戶端","用戶端"}, {"文本","文字"},
        {"點擊","按一下"}, {"單擊","按一下"}, {"雙擊","按兩下"}, {"界面","介面"}, {"質量","品質"},
        {"支持","支援"}, {"內存","記憶體"}, {"硬盤","硬碟"}, {"磁盤","磁碟"}, {"刷新","重新整理"},
        {"選中","選取"}, {"粘貼","貼上"}, {"拷貝","複製"}, {"撤銷","復原"}, {"重做","取消復原"},
        {"幫助","說明"}, {"線程","執行緒"}, {"進程","製程"}, {"變量","變數"}, {"常量","常數"},
        {"端口","連接埠"}, {"串口","序列埠"}, {"地址","位址"}, {"范圍","範圍"}, {"搜索","搜尋"},
        {"查找","尋找"}, {"信號","訊號"}, {"視頻","影片"}, {"緩存","快取"}, {"隊列","佇列"},
        {"賬戶","帳戶"}, {"賬號","帳號"}, {"登錄","登入"}, {"注銷","登出"}, {"模塊","模組"},
        {"插件","外掛"}, {"擴展","擴充"}, {"鏈接","連結"}, {"通信","通訊"}, {"獲取","取得"},
        {"列表","清單"}, {"圖像","影像"}, {"復選框","核取方塊"}, {"對話框","對話方塊"},
        {"選項卡","索引標籤"}, {"標簽","標籤"}, {"快捷鍵","快速鍵"}, {"拖拽","拖曳"},
        {"字符串","字串"}, {"字符","字元"}, {"數組","陣列"}, {"布爾","布林"}, {"函數","函式"},
        {"代碼","程式碼"}, {"腳本","指令碼"}, {"調試","偵錯"}, {"調用","呼叫"}, {"跳轉","跳至"},
        {"構建","建構"}, {"日志","日誌"}, {"計算機","電腦"}, {"實時","即時"}, {"最優化","最佳化"}, {"優化","最佳化"},
        {"常規","一般"}, {"優先級","優先順序"}, {"自定義","自訂"}, {"模板","範本"}, {"快捷","快速"}, {"位圖","點陣圖"}, {"二進制","二進位"}, {"十六進制","十六進位"}, {"字節","位元組"}, {"設備","裝置"}, {"接口","介面"}, {"採集","擷取"}, {"採樣","取樣"}, {"滾動條","捲軸"}, {"滾動","捲動"}, {"控件","控制項"}, {"組合框","下拉式方塊"}, {"檔案名稱","\u0002"}, {"檔案名","檔名"}, {"\u0002","檔案名稱"}, {"掩碼","遮罩"}, {"驅動器","磁碟機"}, {"序列號","序號"}, {"教程","教學"}, {"演示","示範"}, {"超時","逾時"}, {"遠程","遠端"}, {"本地","本機"}, {"互聯網","網際網路"}, {"響應","回應"}, {"算法","演算法"}, {"重啟","重新啟動"}, {"發送","傳送"}, {"重置","重設"}, {"復位","重設"}, {"頻率帶寬","頻率頻寬"},

        // --- 程式相關（「程序」→「程式」要在「應用」之前）
        {"程序","程式"}, {"應用程式","\u0001"}, {"應用","套用"}, {"\u0001","應用程式"},

        // --- 機器人與自動化用語
        {"傳感器","感測器"}, {"傳送帶","輸送帶"}, {"托板","棧板"}, {"托盤","棧板"}, {"碼垛","堆疊"},
        {"卸垛","拆垛"}, {"布置","配置"}, {"電機","馬達"}, {"報警","警報"}, {"寄存器","暫存器"},
        {"工裝","治具"}, {"去毛刺","去毛邊"}, {"激光","雷射"}, {"周期","週期"}, {"跟蹤","追蹤"},
        {"標定","校正"}, {"宏","巨集"}, {"仿真","模擬"}, {"許可證","授權"},
    };

    static string ToHant(string s)
    {
        if (string.IsNullOrEmpty(s)) return s;
        var sb = new StringBuilder(s.Length * 2 + 16);
        int n = LCMapStringEx("zh-TW", LCMAP_TRADITIONAL_CHINESE, s, s.Length, sb, sb.Capacity, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
        string t = n > 0 ? sb.ToString(0, n) : s;
        for (int i = 0; i < Terms.GetLength(0); i++) t = t.Replace(Terms[i, 0], Terms[i, 1]);
        return t;
    }

    static int Main(string[] args)
    {
        string src = args[0], dst = args[1];
        Directory.CreateDirectory(dst);
        var tw = new CultureInfo("zh-TW");
        int files = 0, strings = 0, changed = 0, failed = 0;
        var log = new StringBuilder();

        foreach (var path in Directory.GetFiles(src, "*.resources.dll"))
        {
            try
            {
                var asm = Assembly.Load(File.ReadAllBytes(path));
                var an = asm.GetName();
                var name = new AssemblyName(an.Name) { Version = an.Version, CultureInfo = tw };
                var ab = AppDomain.CurrentDomain.DefineDynamicAssembly(name, AssemblyBuilderAccess.Save, dst);
                string fileName = an.Name + ".dll";
                var mb = ab.DefineDynamicModule(an.Name, fileName);

                foreach (var resName in asm.GetManifestResourceNames())
                {
                    var newName = resName.EndsWith(".zh.resources")
                        ? resName.Substring(0, resName.Length - ".zh.resources".Length) + ".zh-TW.resources"
                        : resName;
                    var ms = new MemoryStream();
                    using (var input = asm.GetManifestResourceStream(resName))
                    {
                        if (!resName.EndsWith(".resources")) { input.CopyTo(ms); }
                        else
                        {
                            var rr = new ResourceReader(input);
                            var rw = new ResourceWriter(ms);
                            var keys = new List<string>();
                            var e = rr.GetEnumerator();
                            while (e.MoveNext()) keys.Add((string)e.Key);
                            foreach (var k in keys)
                            {
                                string type; byte[] data;
                                rr.GetResourceData(k, out type, out data);
                                if (type == "ResourceTypeCode.String")
                                {
                                    string v = ReadString(data);
                                    string h = ToHant(v);
                                    strings++;
                                    if (h != v) changed++;
                                    rw.AddResource(k, h);
                                }
                                else rw.AddResourceData(k, type, data);
                            }
                            rw.Generate();
                        }
                    }
                    ms.Position = 0;
                    mb.DefineManifestResource(newName, ms, ResourceAttributes.Public);
                }
                ab.Save(fileName);
                // DefineDynamicAssembly 產生的檔名就是 <Name>.dll，與原始檔名一致
                files++;
            }
            catch (Exception ex)
            {
                failed++;
                log.AppendLine(Path.GetFileName(path) + ": " + ex.Message);
            }
        }
        Console.WriteLine("files={0} strings={1} changed={2} failed={3}", files, strings, changed, failed);
        if (log.Length > 0) Console.WriteLine(log);
        return failed == 0 ? 0 : 1;
    }

    // ResourceTypeCode.String 的原始資料：7-bit 長度前綴 + UTF-8
    static string ReadString(byte[] data)
    {
        using (var br = new BinaryReader(new MemoryStream(data), Encoding.UTF8)) return br.ReadString();
    }
}
