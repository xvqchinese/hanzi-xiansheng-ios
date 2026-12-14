//
//  RootView.swift
//  RefreshExample
//
//  Created by SunSet on 14-6-24.
//  Copyright (c) 2014年 zhaokaiyuan. All rights reserved.
//

import UIKit
import StoreKit

/// 个人中心等新增文案的双语开关：中文系统显示中文，其余显示英文
func PC(_ zh: String, _ en: String) -> String
{
    return (Locale.preferredLanguages.first ?? "").hasPrefix("zh") ? zh : en
}

class SettingRootController: UITableViewController, UMSocialUIDelegate {
    
    let titles = [
        ["0", Lang("✅如何开启“鼎氏输入法“？")],
        //["1", "日常短语"],
        //["2", "节日短语"],
        ["3", Lang("👥用户词库管理")],
        ["31", Lang("🌐词库在线更新")],
        ["32", Lang("🎨输入法皮肤")],
        ["33", Lang("🔧输入法设置")],
        //["32", "键盘/输入模式选择"],
        //["4", "官方新闻"],
        //["5", "检查更新"],
        //["6", "输入法帮助"],
        //["7", "输入法定制开发"],
        ["81", Lang("📚输入法使用说明")],
        ["82", Lang("🏢学校")],
        ["84", Lang("📖教材")],
        ["83", Lang("♥️与朋友分享")],
        ["8", Lang("ℹ️联系我们")],
        //["90", "--测试--"],
        ["9", Lang("输入法异常日志")]
    ]
    
    let appKey = "57ad89d1e0f55a08ef0023e4"
    let appUrl = "http://www.xvqchinese.com/dsv2/txz/share.php?os=ios";

    var registerNav : UINavigationController?

    @objc func closeRegister()
    {
        self.registerNav?.dismiss(animated: true, completion: { self.tableView.reloadData() })
    }

    func alertMsg(_ m: String)
    {
        let a = UIAlertController(title: "提示", message: m, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "好", style: .default, handler: nil))
        self.present(a, animated: true, completion: nil)
    }

    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.hidesBottomBarWhenPushed = false
        self.navigationItem.title = Lang("home_title")
        let backItem = UIBarButtonItem(title: Lang("返回"), style: .plain, target: self, action: Selector("onBackPage"))
        self.navigationItem.setLeftBarButtonItems([backItem], animated: true)
        //self.tableView.separatorStyle = UITableViewCellSeparatorStyle.None
        self.tableView.backgroundColor = UIColor.white
        
        self.tableView.register(UITableViewCell.self, forCellReuseIdentifier: "settingTableViewCell")
        
        UMSocialData.setAppKey(appKey)
        
        //设置微信AppId、appSecret，分享url
        UMSocialWechatHandler.setWXAppId("wx2b6f1864dd24eb22", appSecret: "1b608e42bf37822857f5627908c03daf", url: appUrl)
        
        //设置手机QQ 的AppId，Appkey，和分享URL，需要#import "UMSocialQQHandler.h"
        UMSocialQQHandler.setQQWithAppId("1105533349", appKey: "esbyszo80MS5L4ym", url: appUrl)

        //打开新浪微博的SSO开关，设置新浪微博回调地址，这里必须要和你在新浪微博后台设置的回调地址一致。需要 #import "UMSocialSinaSSOHandler.h"
        let rurl = "http://sns.whalecloud.com/sina2/callback"
        UMSocialSinaSSOHandler.openNewSinaSSO(withAppKey: "682958140", secret: "9fbcf6bef17cc01003a54e42ea4215d0", redirectURL: rurl)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.hidesBottomBarWhenPushed = false
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle
    {
        return UIStatusBarStyle.lightContent
    }
    
    
    override func numberOfSections(in tableView: UITableView) -> Int
    {
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        if section == 0 { return 1 }
        if loadStringFileFromGroup("eLog.txt") != nil
        {
            return self.titles.count
        }
        return self.titles.count - 1
    }

    func rowText(_ t: [String]) -> String
    {
        switch Int(t[0]) ?? -1
        {
        case 100:
            let n = KeychainLogin.name()
            let who = (KeychainLogin.isDone() && !n.isEmpty) ? n : (KeychainLogin.isDone() ? PC("游客（未登录）", "Guest") : PC("未登录", "Not signed in"))
            return PC("👤 个人中心：", "👤 Account: ") + who + PC(" · 已解锁 ", " · ") + String(L1Store.unlockedChars()) + PC(" 字", " characters unlocked")
        default:
            return t[1]
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = UITableViewCell(style: UITableViewCell.CellStyle.default, reuseIdentifier: nil)
        cell.selectionStyle = UITableViewCell.SelectionStyle.default
        cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        cell.textLabel?.textColor = UIColor.black
        cell.textLabel?.numberOfLines = 0
        if indexPath.section == 0
        {
            cell.textLabel?.text = self.rowText(["100", PC("👤 个人中心", "👤 Account")])
            cell.tag = 100
        }
        else
        {
            let t = self.titles[indexPath.row]
            cell.textLabel?.text = self.rowText(t)
            cell.tag = Int(t[0]) ?? 0
        }
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        let cell = tableView.cellForRow(at: indexPath)
        cell?.isSelected = false

        if indexPath.section == 0
        {
            self.navigationController?.pushViewController(PersonalCenterView(), animated: true)
            return
        }

        switch(cell!.tag)
        {
        case 0:
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(CommonWebView(url: "", title: Lang("help_title"), scalesPage: true), animated: true)
            break
            
        case 1: // 日常短语
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(DailyPhr(), animated: true)
            break
            
        case 2: // 节日短语
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(HolidayPhr(), animated: true)
            break
            
        case 3: // 用户词库
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(UserViewController(), animated: true)
            break
            
        case 31: // 词库在线升级
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(DBUpdate(), animated: true)
            break
            
        case 32:
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(ThemesView(), animated: true)
            break
            
        case 33:
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(SettingsView(root: settingsCreateRoot()), animated: true)
            break
            
        case 6: // 帮助
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(HelpView(), animated: true)
            break
            
        case 8: // 关于
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(AboutView(), animated: true)
            break
            
        case 81:    // online 说明书
            self.hidesBottomBarWhenPushed = true
            let web = CommonWebView(url: "http://www.xvqchinese.com/dsv2/user_manual/?os=ios&lang=\(Lang("lang"))", title: Lang("说明书"), scalesPage: false)
            web.pageZoom = 1.0
            self.navigationController?.pushViewController(web, animated: true)
            break
            
        case 82: // 学院
            self.hidesBottomBarWhenPushed = true
            let web = CommonWebView(url: "http://www.xvqchinese.com/", title: Lang("学校"), scalesPage: false)
            web.pageZoom = 1.0
            self.navigationController?.pushViewController(web, animated: true)
            break
            
        case 84: // 教材商店
            self.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(TextbookView(), animated: true)
            break

        case 83:
            self.share()
            break;

        case 9: // 输入法异常日志
            self.navigationController?.pushViewController(LogView(), animated: true)
            break
            
        case 90:
            UIApplication.shared.openURL(URL(string: "DWIMEMM.MMApp.ext://open-config-app")!)
            break
            
        default:
            break
        }
    }
    
    func share()
    {
        let title = "汉字先生";

        // 朋友圈
        UMSocialData.default().extConfig.wxMessageType = UMSocialWXMessageTypeWeb;
        
        // qq
        UMSocialData.default().extConfig.qqData.title = title
        UMSocialData.default().extConfig.qqData.url = self.appUrl
        UMSocialData.default().extConfig.qqData.qqMessageType = UMSocialQQMessageTypeDefault;

        // qq 空间
        UMSocialData.default().extConfig.qzoneData.title = title;
        UMSocialData.default().extConfig.qzoneData.url = self.appUrl

        // weibo
        //UMSocialData.default().extConfig.sinaData
        
        UMSocialSnsService.presentSnsIconSheetView(self,
            appKey: appKey,
            shareText: "最新专利助学工具，外国朋友学中文必备！\(self.appUrl)",
            shareImage: UIImage(named: "AppIcon"),
            shareToSnsNames: [UMShareToWechatSession,UMShareToWechatTimeline,UMShareToQQ,UMShareToQzone, UMShareToSina],
            delegate: self)
    }

    func didSelectSocialPlatform(platformName: String!, withSocialData socialData: UMSocialData!)
    {
        if platformName == UMShareToSina
        {
            MyLog(platformName)
        }
    }
    
    func didFinishGetUMSocialDataInViewController(response: UMSocialResponseEntity!)
    {
        MyLog("response : \(response)")
    }
    
    
    
    
    

    @objc func onBackPage()
    {
        if let nav = self.navigationController, nav.viewControllers.count > 1 { nav.popViewController(animated: true) }
        else { self.dismiss(animated: true, completion: nil) }
    }

}

// MARK: - 教材商店（Textbook）

// 教材是一个可持续增加的内购/导流列表：
// 默认内置一条（汉字先生教材）；今后新增教材只需改远程 textbook.json，无需改代码。
// 远程数据地址：http://www.xvqchinese.com/dsv2/textbook.json
// 结构：[{"title":"…","sub":"…","image":"http://…png","url":"http://…","tag":"Kindle"}]
struct TextbookItem {
    var title: String
    var sub: String
    var image: String
    var url: String
    var tag: String
}

// 教材卡片：上面一张封面图，下面书名、一行说明，最下面是可点的链接
class TextbookCell: UITableViewCell {

    let cover = UIImageView()
    let titleLabel = UILabel()
    let subLabel = UILabel()
    let linkLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        let songB = UIFont(name: "Songti SC Bold", size: 18) ?? UIFont.boldSystemFont(ofSize: 18)
        let song = UIFont(name: "Songti SC", size: 13) ?? UIFont.systemFont(ofSize: 13)

        cover.contentMode = .scaleAspectFit
        cover.backgroundColor = UIColor(white: 0.97, alpha: 1)
        cover.layer.borderWidth = 1
        cover.layer.borderColor = UIColor(white: 0.9, alpha: 1).cgColor

        titleLabel.font = songB
        titleLabel.textColor = UIColor(white: 0.1, alpha: 1)
        subLabel.font = song
        subLabel.textColor = UIColor(white: 0.45, alpha: 1)
        subLabel.numberOfLines = 2
        linkLabel.font = UIFont.systemFont(ofSize: 13)
        linkLabel.textColor = UIColor(red: 0.0, green: 0.45, blue: 0.85, alpha: 1)
        linkLabel.numberOfLines = 1

        contentView.addSubview(cover)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subLabel)
        contentView.addSubview(linkLabel)
    }
    required init?(coder: NSCoder) { fatalError() }

    func setItem(_ it: TextbookItem) {
        titleLabel.text = it.title
        subLabel.text = it.sub
        linkLabel.text = it.url.replacingOccurrences(of: "https://", with: "")
        cover.image = nil
        cover.tag = 0
        guard let u = URL(string: it.image), !it.image.isEmpty else { return }
        let cur = it.image
        cover.accessibilityIdentifier = cur
        URLSession.shared.dataTask(with: u) { data, _, _ in
            guard let d = data, let img = UIImage(data: d) else { return }
            DispatchQueue.main.async {
                if self.cover.accessibilityIdentifier == cur { self.cover.image = img }
            }
        }.resume()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = contentView.bounds.width
        let cw: CGFloat = 150, ch: CGFloat = 200
        cover.frame = CGRect(x: (w - cw)/2, y: 12, width: cw, height: ch)
        titleLabel.frame = CGRect(x: 20, y: ch + 22, width: w - 40, height: 24)
        titleLabel.textAlignment = .center
        subLabel.frame = CGRect(x: 20, y: ch + 48, width: w - 40, height: 20)
        subLabel.textAlignment = .center
        linkLabel.frame = CGRect(x: 20, y: ch + 72, width: w - 40, height: 20)
        linkLabel.textAlignment = .center
    }
}

class TextbookView: UITableViewController {

    private var items: [TextbookItem] = [
        TextbookItem(title: "Hand of Chinese",
                     sub: "Kindle 电子书 · 亚马逊",
                     image: "https://aka.doubaocdn.com/s/Dj0ID6ax12",
                     url: "https://www.amazon.com/dp/B0HKFP5Q9M",
                     tag: "电子书")
    ]

    private let remoteURL = "http://www.xvqchinese.com/dsv2/textbook.json"

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = Lang("教材")
        self.view.backgroundColor = UIColor.white
        tableView.rowHeight = 306
        tableView.separatorStyle = .none
        tableView.register(TextbookCell.self, forCellReuseIdentifier: "tb")
        loadRemote()
    }

    private func loadRemote() {
        guard let u = URL(string: remoteURL) else { return }
        URLSession.shared.dataTask(with: u) { [weak self] data, _, _ in
            guard let self = self, let d = data,
                  let arr = try? JSONSerialization.jsonObject(with: d) as? [[String: Any]],
                  !arr.isEmpty else { return }
            let list = arr.map { o in
                TextbookItem(title: o["title"] as? String ?? "",
                             sub: o["sub"] as? String ?? "",
                             image: o["image"] as? String ?? "",
                             url: o["url"] as? String ?? "",
                             tag: o["tag"] as? String ?? "")
            }.filter { !$0.title.isEmpty }
            if list.isEmpty { return }
            DispatchQueue.main.async {
                self.items = list
                self.tableView.reloadData()
            }
        }.resume()
    }

    override func numberOfSections(in tableView: UITableView) -> Int { 1 }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "tb", for: indexPath) as! TextbookCell
        cell.setItem(items[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let it = items[indexPath.row]
        guard !it.url.isEmpty else { return }
        self.hidesBottomBarWhenPushed = true
        let web = CommonWebView(url: it.url, title: it.title, scalesPage: true)
        self.navigationController?.pushViewController(web, animated: true)
    }
}

// MARK: - 个人中心（账号与付费）

class PersonalCenterView: UIViewController {

    static let prices: [Int: Int] = [2: 6, 3: 12, 4: 18, 5: 25, 6: 30, 7: 38, 8: 45, 9: 58]

    let scroll = UIScrollView()
    var tipLabel: UILabel!
    var regNav: UINavigationController?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.95, alpha: 1)
        self.title = PC("个人中心", "Account")
        scroll.frame = view.bounds
        scroll.alwaysBounceVertical = true
        scroll.backgroundColor = UIColor(white: 0.95, alpha: 1)
        view.addSubview(scroll)
        rebuild()
    }

    func card(_ y: CGFloat, height: CGFloat) -> UIView {
        let c = UIView(frame: CGRect(x: 12, y: y, width: view.bounds.width - 24, height: height))
        c.backgroundColor = UIColor.white
        c.layer.cornerRadius = 10
        scroll.addSubview(c)
        return c
    }

    func label(_ text: String, _ frame: CGRect, _ size: CGFloat, _ bold: Bool, _ color: UIColor) -> UILabel {
        let l = UILabel(frame: frame)
        l.text = text
        l.font = UIFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular)
        l.textColor = color
        l.numberOfLines = 0
        return l
    }

    func rebuild() {
        for v in scroll.subviews { v.removeFromSuperview() }
        let w = view.bounds.width - 24
        var y: CGFloat = 12

        // 账号卡
        let acc = card(y, height: 132)
        let name = KeychainLogin.name()
        let logged = KeychainLogin.isDone() && !name.isEmpty
        let shown = logged ? name : (KeychainLogin.isDone() ? PC("游客（未登录）", "Guest") : PC("未登录", "Not signed in"))
        acc.addSubview(label(shown, CGRect(x: 16, y: 14, width: w - 32, height: 26), 19, true, UIColor(white: 0.1, alpha: 1)))
        var sub = PC("未登录 · 学习记录仅存本机", "Not signed in · records stay on this device")
        if logged {
            let k = KeychainLogin.kind()
            let kk = k == "apple" ? PC("Apple 账号", "Apple account") : (k.isEmpty ? PC("已登录", "Signed in") : k)
            sub = kk + PC(" · 学习记录随账号同步", " · records sync with account")
        }
        acc.addSubview(label(sub, CGRect(x: 16, y: 42, width: w - 32, height: 20), 13, false, UIColor(white: 0.45, alpha: 1)))

        let btnLogin = UIButton(type: .system)
        btnLogin.frame = CGRect(x: 16, y: 76, width: (w - 44) / 2, height: 40)
        btnLogin.setTitle(logged ? PC("切换账号", "Switch account") : PC("登录 / 注册", "Sign in"), for: .normal)
        btnLogin.setTitleColor(UIColor.white, for: .normal)
        btnLogin.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btnLogin.backgroundColor = UIColor(red: 0.10, green: 0.45, blue: 0.90, alpha: 1)
        btnLogin.layer.cornerRadius = 8
        btnLogin.addTarget(self, action: #selector(onLogin), for: .touchUpInside)
        acc.addSubview(btnLogin)

        let btnOut = UIButton(type: .system)
        btnOut.frame = CGRect(x: 28 + (w - 44) / 2, y: 76, width: (w - 44) / 2, height: 40)
        btnOut.setTitle(PC("退出登录", "Sign out"), for: .normal)
        btnOut.setTitleColor(UIColor(white: 0.3, alpha: 1), for: .normal)
        btnOut.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        btnOut.layer.cornerRadius = 8
        btnOut.layer.borderWidth = 1
        btnOut.layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
        btnOut.addTarget(self, action: #selector(onLogout), for: .touchUpInside)
        btnOut.isEnabled = KeychainLogin.isDone()
        btnOut.alpha = btnOut.isEnabled ? 1 : 0.4
        acc.addSubview(btnOut)

        y += 144

        // 付费卡
        let lv = L1Store.unlockedLevels()
        let chars = L1Store.unlockedChars()
        let paid = lv.filter { $0 > 1 }
        let payH: CGFloat = 96 + CGFloat(L1Levels.all.count) * 30
        let pay = card(y, height: payH)
        pay.addSubview(label(PC("付费情况", "Purchases"), CGRect(x: 16, y: 12, width: w - 32, height: 22), 16, true, UIColor(white: 0.1, alpha: 1)))
        let head = paid.isEmpty ? PC("尚未解锁付费课程，当前可用 300 字（A 级免费体验）", "No paid level yet · 300 characters free (Level A)")
            : PC("已解锁 \(paid.count) 个级别，累计可用 \(chars) 字", "\(paid.count) level(s) unlocked · \(chars) characters")
        pay.addSubview(label(head, CGRect(x: 16, y: 38, width: w - 32, height: 40), 13, false, UIColor(white: 0.35, alpha: 1)))

        var ry: CGFloat = 84
        let gap = PC("　", "  ")
        for l in L1Levels.all {
            let locked = !L1Store.isUnlocked(l.level)
            let price: String = l.level == 1 ? PC("免费体验", "Free") : ("¥" + String(PersonalCenterView.prices[l.level] ?? 0))
            let mark = locked ? PC("未解锁", "Locked") : PC("已解锁", "Unlocked")
            let color = locked ? UIColor(white: 0.6, alpha: 1) : UIColor(red: 0.10, green: 0.50, blue: 0.25, alpha: 1)
            pay.addSubview(label(l.name + gap + "\(l.charsTotal)" + PC(" 字　", " chars · ") + price,
                                CGRect(x: 16, y: ry, width: w - 120, height: 22), 14, false, UIColor(white: 0.2, alpha: 1)))
            let m = label(mark, CGRect(x: w - 92, y: ry, width: 76, height: 22), 13, false, color)
            m.textAlignment = .right
            pay.addSubview(m)
            ry += 30
        }

        y += payH + 12

        // 恢复购买
        let box = card(y, height: 96)
        let r = UIButton(type: .system)
        r.frame = CGRect(x: 16, y: 12, width: w - 32, height: 42)
        r.setTitle(PC("恢复购买", "Restore purchases"), for: .normal)
        r.setTitleColor(UIColor(white: 0.15, alpha: 1), for: .normal)
        r.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        r.layer.cornerRadius = 8
        r.layer.borderWidth = 1
        r.layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
        r.addTarget(self, action: #selector(onRestore), for: .touchUpInside)
        box.addSubview(r)
        let t = label(PC("换手机或重装后，点此把 Apple ID 已购买的级别恢复回来。", "New device or reinstall? Tap to restore levels bought with your Apple ID."),
                      CGRect(x: 16, y: 60, width: w - 32, height: 32), 12, false, UIColor(white: 0.5, alpha: 1))
        box.addSubview(t)
        self.tipLabel = t

        y += 96 + 12

        // 键盘学到的词组（可用于查看与删除）
        let words = PersonalCenterView.learnedWords()
        let showN = min(words.count, 40)
        let wordH = 74 + CGFloat(showN) * 40 + (words.count > showN ? 44 : 4)
        let wc = card(y, height: wordH)
        wc.addSubview(label(PC("⌨️ 键盘学到的词组（", "⌨️ Words learned from keyboard (") + String(words.count) + ")",
                            CGRect(x: 16, y: 12, width: w - 32, height: 22), 16, true, UIColor(white: 0.1, alpha: 1)))
        let wsub = words.isEmpty
            ? PC("还没有学到新词组。用拼音连续打同一个词几次，键盘会自动记住。", "Nothing learned yet. Type the same word a few times in Pinyin and the keyboard remembers it.")
            : PC("点右侧「删除」可去掉单条；需要批量管理点最下面一行。", "Tap Delete to remove one item, or use the manage page below.")
        wc.addSubview(label(wsub, CGRect(x: 16, y: 38, width: w - 32, height: 30), 12, false, UIColor(white: 0.5, alpha: 1)))

        var wy: CGFloat = 74
        for i in 0..<showN {
            let word = words[i]
            wc.addSubview(label(word, CGRect(x: 16, y: wy, width: w - 100, height: 34), 15, false, UIColor(white: 0.2, alpha: 1)))
            let del = UIButton(type: .system)
            del.frame = CGRect(x: w - 88, y: wy + 2, width: 76, height: 30)
            del.setTitle(PC("删除", "Delete"), for: .normal)
            del.setTitleColor(UIColor(red: 0.80, green: 0.20, blue: 0.15, alpha: 1), for: .normal)
            del.titleLabel?.font = UIFont.systemFont(ofSize: 14)
            del.tag = 1000 + i
            del.addTarget(self, action: #selector(onDeleteWord(_:)), for: .touchUpInside)
            wc.addSubview(del)
            wy += 40
        }
        if words.count > showN {
            let more = UIButton(type: .system)
            more.frame = CGRect(x: 16, y: wy, width: w - 32, height: 40)
            more.setTitle(PC("还有 " + String(words.count - showN) + " 个，去管理页处理", String(words.count - showN) + " more · open manage page"), for: .normal)
            more.setTitleColor(UIColor(red: 0.10, green: 0.45, blue: 0.90, alpha: 1), for: .normal)
            more.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
            more.addTarget(self, action: #selector(onManageWords), for: .touchUpInside)
            wc.addSubview(more)
        }

        y += wordH + 12
        scroll.contentSize = CGSize(width: view.bounds.width, height: y + 40)
    }

    // MARK: - 键盘学到的词组（读写 App Group 的 learned_words.json）

    static func learnedWords() -> [String]
    {
        guard let u = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.DWIME_DS")?.appendingPathComponent("learned_words.json"),
              let d = try? Data(contentsOf: u),
              let j = try? JSONSerialization.jsonObject(with: d) as? [String: String]
        else { return [] }
        // 拼音模式：key 不含大写字母；笔画模式的 key 含大写
        var list = j.filter { !$0.key.contains(where: { $0.isUppercase }) }.map { $0.value }
        var seen = Set<String>()
        var out: [String] = []
        for v in list.sorted() {
            var x = v
            let n = x.count
            if n % 2 == 0, n >= 4 { let h = String(x.prefix(n / 2)); if h + h == x { x = h } }
            if seen.contains(x) { continue }
            seen.insert(x)
            out.append(x)
        }
        let all = Set(out)
        out = out.filter { it in !all.contains { o in o.count > it.count && o.hasPrefix(it) } }
        return out
    }

    static func removeWord(_ word: String)
    {
        let g = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.DWIME_DS")
        for name in ["learned_words.json", "user_word_ini.json"]
        {
            if let u = g?.appendingPathComponent(name),
               let d = try? Data(contentsOf: u),
               let obj = try? JSONSerialization.jsonObject(with: d) as? [String: String]
            {
                var j = obj
                for k in j.filter({ $0.value == word }).map({ $0.key }) { j.removeValue(forKey: k) }
                if let nd = try? JSONSerialization.data(withJSONObject: j, options: []) { try? nd.write(to: u) }
            }
        }
    }

    @objc func onDeleteWord(_ sender: UIButton)
    {
        let words = PersonalCenterView.learnedWords()
        let idx = sender.tag - 1000
        guard idx >= 0, idx < words.count else { return }
        PersonalCenterView.removeWord(words[idx])
        rebuild()
    }

    @objc func onManageWords()
    {
        self.navigationController?.pushViewController(UserViewController(), animated: true)
    }

    @objc func onLogin() {
        let vc = RegisterView()
        vc.onDone = { [weak self] in
            self?.regNav?.dismiss(animated: true, completion: { self?.rebuild() })
        }
        vc.navigationItem.leftBarButtonItem = UIBarButtonItem(title: PC("返回", "Back"), style: .plain, target: self, action: #selector(closeReg))
        let nav = UINavigationController(rootViewController: vc)
        nav.navigationBar.barTintColor = UIColor.white
        nav.navigationBar.tintColor = UIColor.black
        nav.modalPresentationStyle = .fullScreen
        self.regNav = nav
        present(nav, animated: true, completion: nil)
    }

    @objc func closeReg() {
        self.regNav?.dismiss(animated: true, completion: { self.rebuild() })
    }

    @objc func onLogout() {
        if !KeychainLogin.isDone() {
            return
        }
        let a = UIAlertController(title: PC("退出登录", "Sign out"), message: PC("确定退出当前账号？本机学习记录不受影响。", "Sign out? Records on this device are kept."), preferredStyle: .alert)
        a.addAction(UIAlertAction(title: PC("取消", "Cancel"), style: .cancel, handler: nil))
        a.addAction(UIAlertAction(title: PC("退出", "Sign out"), style: .destructive, handler: { _ in
            KeychainLogin.clear()
            DispatchQueue.main.async { self.rebuild() }
        }))
        present(a, animated: true, completion: nil)
    }

    @objc func onRestore() {
        if #available(iOS 15.0, *) {
            tipLabel.text = PC("正在与 App Store 同步…", "Syncing with the App Store…")
            Task { @MainActor in
                try? await AppStore.sync()
                var ids = Set<String>()
                for await r in Transaction.currentEntitlements {
                    if case .verified(let t) = r { ids.insert(t.productID) }
                }
                for l in L1Levels.all where ids.contains(L1Store.productID(l.level)) {
                    L1Store.unlock(l.level)
                }
                self.rebuild()
                self.tipLabel.text = PC("同步完成：当前已解锁 \(L1Store.unlockedChars()) 字。", "Done · \(L1Store.unlockedChars()) characters unlocked.")
            }
        } else {
            tipLabel.text = PC("当前系统版本不支持恢复购买，请升级 iOS。", "Restore requires a newer iOS version.")
        }
    }
}
