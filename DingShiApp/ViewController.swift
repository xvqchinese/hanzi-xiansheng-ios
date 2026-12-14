//
//  RootView.swift
//  RefreshExample
//
//  Created by SunSet on 14-6-24.
//  Copyright (c) 2014年 zhaokaiyuan. All rights reserved.
//

import UIKit

// 三分法：查一查 | 拆一拆 | 打一打，中间默认进拆一拆；设置做成左上角按钮
class XFMAppViewController: UITabBarController {
    
    var navDict: UINavigationController?
    var navKejian: UINavigationController?
    var navTran: UINavigationController?
    
    var settingRoot : SettingRootController?
    var settingNav: UINavigationController?
    var tranRoot: TranRootController?
    var dictRoot: DictRootController?
    var keJianRoot: L1HomeController?
    
    var showDictPhtTimer: Timer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = UIColor.white
        self.tabBar.backgroundColor = UIColor(red: 239.0/255.0, green: 239.0/255.0, blue: 244.0/255.0, alpha: 1.0)
        self.tabBar.tintColor = UIColor(red: 2.0/255.0, green: 187.0/255.0, blue: 0.0/255.0, alpha: 1.0)

        // 左：查一查
        self.dictRoot = DictRootController()
        self.dictRoot?.tabBarItem.title = Lang("查一查")
        self.dictRoot?.tabBarItem.image = UIImage(named: "tabbar_mainframe")
        self.dictRoot?.tabBarItem.selectedImage = UIImage(named: "tabbar_mainframeHL")
        self.navDict = TLNavigationController(rootViewController: self.dictRoot!)

        // 中：拆一拆
        self.keJianRoot = L1HomeController()
        self.keJianRoot?.tabBarItem.title = Lang("拆一拆")
        self.keJianRoot?.tabBarItem.image = UIImage(named: "tabbar_discover")
        self.keJianRoot?.tabBarItem.selectedImage = UIImage(named: "tabbar_discoverHL")
        self.navKejian = TLNavigationController(rootViewController: self.keJianRoot!)

        // 右：打一打
        self.tranRoot = TranRootController()
        self.tranRoot?.tabBarItem.title = Lang("打一打")
        self.tranRoot?.tabBarItem.image = UIImage(named: "tabbar_contacts")
        self.tranRoot?.tabBarItem.selectedImage = UIImage(named: "tabbar_contactsHL")
        self.navTran = TLNavigationController(rootViewController: self.tranRoot!)

        self.setViewControllers([self.navDict!, self.navKejian!, self.navTran!], animated: false)
        self.selectedIndex = 1

        installSettingButton()
        startKbRequestPolling()
    }

    // 设置按钮：放在拆一拆页左上角
    func installSettingButton()
    {
        let btn = UIButton(type: .system)
        btn.setTitle(Lang("设置"), for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        btn.setTitleColor(UIColor(white: 0.2, alpha: 1.0), for: .normal)
        btn.addTarget(self, action: #selector(openSettings), for: .touchUpInside)
        btn.sizeToFit()
        let item = UIBarButtonItem(customView: btn)
        self.keJianRoot?.navigationItem.leftBarButtonItem = item
    }

    @objc func openSettings()
    {
        if self.settingRoot == nil {
            self.settingRoot = SettingRootController()
        }
        if self.settingNav == nil {
            self.settingNav = TLNavigationController(rootViewController: self.settingRoot!)
            self.settingNav?.modalPresentationStyle = .fullScreen
        }
        present(self.settingNav!, animated: true, completion: nil)
    }

    @objc func closeSettings()
    {
        self.settingNav?.dismiss(animated: true, completion: nil)
    }

    // 键盘扩展打不开自定义 URL，改由 App Group 传请求：键盘写、App 轮询
    var kbLastReq: String = ""
    var kbTimer: Timer?

    func startKbRequestPolling()
    {
        kbTimer?.invalidate()
        kbTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            guard let d = UserDefaults(suiteName: "group.DWIME_DS"),
                  let req = d.string(forKey: "kbRequest"), !req.isEmpty else { return }
            if req == self.kbLastReq { return }
            self.kbLastReq = req
            let parts = req.components(separatedBy: ":")
            if parts.count >= 2 && parts[0] == "setting" {
                self.openSettings()
            } else if parts.count >= 3 && parts[0] == "dict" {
                self.selectedIndex = 0
                let word = parts[1]
                if let dr = self.dictRoot {
                    dr.searchBar.text = word
                    dr.searchBarSearchButtonClicked(dr.searchBar)
                    dr.startWorking()
                    dr.doSearch()
                }
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle
    {
        return UIStatusBarStyle.lightContent
    }
    
    func gotoSetting()
    {
        openSettings()
    }
    
    func gotoDict(_ word:String)
    {
        self.selectedIndex = 0
        // 定时显示，不然在app事先没有启动的情况下会死机
        self.showDictPhtTimer?.invalidate()
        self.showDictPhtTimer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: Selector("showDictPhr"), userInfo: word, repeats: false)
    }
    
    @objc func showDictPhr()
    {
        if let word = self.showDictPhtTimer?.userInfo as? String
        {
            if self.dictRoot != nil
            {
                self.dictRoot?.searchBar.text = word;
                self.dictRoot?.doShowPhrItem()
            }
        }
    }
    
}
