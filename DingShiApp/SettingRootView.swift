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
    
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        var cell: UITableViewCell? = tableView.dequeueReusableCell(withIdentifier: "Cell")
        if cell == nil
        {
            // no value
            cell = UITableViewCell(style: UITableViewCell.CellStyle.default, reuseIdentifier: "Cell") as UITableViewCell
            cell!.selectionStyle = UITableViewCell.SelectionStyle.default
            let label = UILabel()
            label.frame = CGRect(x: cell!.frame.height / 2, y: 0, width: 320, height: cell!.frame.height)
            label.font = UIFont.boldSystemFont(ofSize: 16)
            label.textColor = UIColor.black
            label.backgroundColor = UIColor.clear
            label.textAlignment = .left
            label.isUserInteractionEnabled = false
            label.text = self.titles[indexPath.row][1]
            
            cell!.tag = Int(self.titles[indexPath.row][0])!
            cell!.contentView.addSubview(label)
        }
        
        return cell!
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

class TextbookView: UITableViewController {

    private var items: [TextbookItem] = [
        TextbookItem(title: "Hand of Chinese",
                     sub: "汉字先生 · 电子书（Kindle 版）",
                     image: "",
                     url: "https://www.amazon.com/s?k=Hand+of+Chinese",
                     tag: "Kindle")
    ]

    private let remoteURL = "http://www.xvqchinese.com/dsv2/textbook.json"

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = Lang("教材")
        self.view.backgroundColor = UIColor.white
        tableView.rowHeight = 108
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "tb")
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
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "tb")
        let it = items[indexPath.row]
        cell.textLabel?.text = it.title
        cell.textLabel?.font = UIFont(name: "Songti SC Bold", size: 17) ?? UIFont.boldSystemFont(ofSize: 17)
        cell.detailTextLabel?.text = it.sub
        cell.detailTextLabel?.font = UIFont(name: "Songti SC", size: 13)
        cell.detailTextLabel?.textColor = UIColor(white: 0.5, alpha: 1)
        cell.accessoryType = .disclosureIndicator
        cell.imageView?.image = nil
        if let u = URL(string: it.image), !it.image.isEmpty {
            URLSession.shared.dataTask(with: u) { data, _, _ in
                guard let d = data, let img = UIImage(data: d) else { return }
                DispatchQueue.main.async { cell.imageView?.image = img; cell.setNeedsLayout() }
            }.resume()
        }
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let it = items[indexPath.row]
        guard !it.url.isEmpty, let _ = URL(string: it.url) else { return }
        self.hidesBottomBarWhenPushed = true
        let web = CommonWebView(url: it.url, title: it.title, scalesPage: true)
        self.navigationController?.pushViewController(web, animated: true)
    }
}
