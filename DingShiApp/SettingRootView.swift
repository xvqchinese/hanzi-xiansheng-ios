//
//  RootView.swift
//  RefreshExample
//
//  Created by SunSet on 14-6-24.
//  Copyright (c) 2014年 zhaokaiyuan. All rights reserved.
//

import UIKit

class SettingRootController: UITableViewController, UMSocialUIDelegate {
    
    let titles = [
        ["100", "👤 账号"],
        ["101", "🚪 退出登录"],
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
    
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        if loadStringFileFromGroup("eLog.txt") != nil
        {
            return self.titles.count
        }
        return self.titles.count - 1
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        let cell = tableView.cellForRow(at: indexPath)
        cell?.isSelected = false
        
        switch(cell!.tag)
        {
        case 100: // 账号：登录 / 切换
            let vc = RegisterView()
            vc.onDone = { [weak self] in
                self?.registerNav?.dismiss(animated: true, completion: nil)
                self?.tableView.reloadData()
            }
            vc.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "返回", style: .plain, target: self, action: #selector(closeRegister))
            let nav = TLNavigationController(rootViewController: vc)
            nav.navigationBar.barTintColor = UIColor.white
            nav.navigationBar.tintColor = UIColor.black
            nav.modalPresentationStyle = .fullScreen
            self.registerNav = nav
            self.present(nav, animated: true, completion: nil)
            break

        case 101: // 退出登录
            if !KeychainLogin.isDone()
            {
                self.alertMsg("当前未登录，无需退出")
                break
            }
            let a = UIAlertController(title: "退出登录", message: "确定退出当前账号？本机统计与皮肤不受影响。", preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
            a.addAction(UIAlertAction(title: "退出", style: .destructive, handler: { _ in
                KeychainLogin.clear()
                self.tableView.reloadData()
            }))
            self.present(a, animated: true, completion: nil)
            break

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
            self.navigationController?.pushViewController(web, animated: true)
            break
            
        case 82: // 学院
            self.hidesBottomBarWhenPushed = true
            let web = CommonWebView(url: "http://www.xvqchinese.com/", title: Lang("学校"), scalesPage: false)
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
    
    
    func rowText(_ t: [String]) -> String
    {
        switch Int(t[0]) ?? -1
        {
        case 100:
            if KeychainLogin.isDone()
            {
                let n = KeychainLogin.name()
                return "👤 账号：" + (n.isEmpty ? "游客（未登录）" : n) + "（点此登录/切换）"
            }
            return "👤 账号：未登录（点此登录）"
        case 101:
            return KeychainLogin.isDone() ? "🚪 退出登录" : "🚪 退出登录（当前未登录）"
        default:
            return t[1]
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let t = self.titles[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell") ?? UITableViewCell(style: UITableViewCell.CellStyle.default, reuseIdentifier: "Cell")
        cell.selectionStyle = UITableViewCell.SelectionStyle.default
        var lbl: UILabel? = cell.contentView.subviews.first(where: { $0 is UILabel }) as? UILabel
        if lbl == nil
        {
            let l = UILabel()
            l.font = UIFont.boldSystemFont(ofSize: 16)
            l.textColor = UIColor.black
            l.backgroundColor = UIColor.clear
            l.textAlignment = .left
            l.isUserInteractionEnabled = false
            cell.contentView.addSubview(l)
            lbl = l
        }
        lbl!.text = self.rowText(t)
        lbl!.frame = CGRect(x: 20, y: 0, width: 340, height: 44)
        cell.tag = Int(t[0]) ?? 0
        return cell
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
