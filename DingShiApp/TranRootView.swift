//
//  TranRootView.swift
//  DWKeyboard
//
//  Created by Aliang on 16/6/23.
//  Copyright © 2016年 Apple. All rights reserved.
//

import Foundation
import UIKit
import Speech
import AVFoundation


class TranRootController: UIViewController, SINavigationMenuDelegate, UITextViewDelegate, BDRecognizerViewDelegate, BDRecognizerOutDelegate {
    
    let menuNames = [Lang("中文 » 英语"),
        Lang("英语 » 中文"),
        Lang("中文 » 日语"),
        Lang("日语 » 中文"),
        Lang("中文 » 韩语"),
        Lang("韩语 » 中文"),
        Lang("中文 » 法语"),
        Lang("法语 » 中文")]
    let froms = ["zh", "en", "zh", "jp", "zh", "kor", "zh", "fra"]
    let tos   = ["en", "zh", "jp", "zh", "kor", "zh", "fra", "zh"]
    
    var prefs = UserDefaults.standard
    var menuView: SINavigationMenuView!
    var inputTxt: PlaceholderTextView!
    var inputAre: UIView!
    var toolBar: UIToolbar!
    var outView: UITextView!
    var clearBtn: UIButton!
    var copyBtn: UIButton!
    var playSoundBtn: UIButton!
    var voiceBtn: UIButton!
    
    var bdParam: BDRecognizerViewParamsObject? = nil
    var recognizerViewController: BDRecognizerViewController? = nil
    var customVoiceView: BDVRCustomRecognitonViewController? = nil

    override func viewDidLoad() {
        super.viewDidLoad()
        
        prefs.register(defaults: [
            "tranLang" : 0,
            ])
        
        //self.hidesBottomBarWhenPushed = false
        self.navigationItem.title = Lang("打一打")
        // 顶栏统一白底黑字（否则按钮为白色，看不见）
        if #available(iOS 13.0, *) {
            let ap = UINavigationBarAppearance()
            ap.configureWithOpaqueBackground()
            ap.backgroundColor = UIColor.white
            ap.titleTextAttributes = [.foregroundColor: UIColor.black]
            ap.largeTitleTextAttributes = [.foregroundColor: UIColor.black]
            self.navigationController?.navigationBar.standardAppearance = ap
            self.navigationController?.navigationBar.scrollEdgeAppearance = ap
            self.navigationController?.navigationBar.compactAppearance = ap
            self.navigationController?.navigationBar.tintColor = UIColor.black
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.white
            self.navigationController?.navigationBar.barStyle = .default
            self.navigationController?.navigationBar.tintColor = UIColor.black
        }

        // 下拉菜单
        if (true)
        {
            let frame = CGRect(x: 0.0, y: 0.0, width: self.navigationController!.navigationBar.bounds.size.width, height: self.navigationController!.navigationBar.bounds.size.height)
            self.menuView = SINavigationMenuView(frame: frame, title: menuNames[prefs.integer(forKey: "tranLang")])
            self.menuView.displayMenu(in: self.navigationController!.view)
            self.menuView.items = menuNames
            self.menuView.delegate = self
            self.navigationItem.titleView = self.menuView
        }
        
        // 键盘上方工具条
        if (true)
        {
            let frameT = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 45)
            self.toolBar = UIToolbar(frame: frameT)
            self.toolBar.barStyle = UIBarStyle.default;
            self.toolBar.tintColor = UIColor(red: 0.1, green: 0.45, blue: 0.85, alpha: 1.0)
            self.toolBar.backgroundColor = UIColor.white
            let btn1 = UIBarButtonItem(title: Lang("清空"), style: UIBarButtonItem.Style.plain, target: self, action: Selector("doClear"))
            let btn2 = UIBarButtonItem(title: Lang("取消"), style: UIBarButtonItem.Style.plain, target: self, action: Selector("doCancel"))
            let btn3 = UIBarButtonItem(title: Lang("翻译"), style: UIBarButtonItem.Style.plain, target: self, action: Selector("doTran"))
            
            let paddingBtn1 = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: self, action: nil)
            self.toolBar.items = [btn1, paddingBtn1, btn2, paddingBtn1, btn3]
        }
        
        // 输入框
        if (true)
        {
            let frame1 = CGRect(x: self.view.bounds.origin.x, y: self.view.bounds.origin.y, width: self.view.bounds.size.width, height: self.view.bounds.size.height/7*3)
            self.inputAre = UIView(frame: frame1)
            self.inputAre.backgroundColor = UIColor.white
            self.inputAre.isUserInteractionEnabled = true
            self.view.addSubview(self.inputAre)
            
            let frame2 = CGRect(x: 10, y: 10, width: self.inputAre.bounds.size.width-20, height: frame1.size.height - 20)
            self.inputTxt = PlaceholderTextView(frame: frame2)
            self.inputTxt.backgroundColor = UIColor.clear
            self.inputTxt.delegate = self
            self.inputTxt.placeholder = Lang("请输入需要翻译的内容...")
            self.inputTxt.font = UIFont.systemFont(ofSize: 16)
            self.inputTxt.textColor = UIColor.black
            self.inputTxt.textAlignment = .left
            self.inputTxt.isEditable = true
            self.inputTxt.layer.cornerRadius = 4
            self.inputTxt.layer.borderColor = UIColor.clear.cgColor
            self.inputTxt.layer.borderWidth = 0
            self.inputTxt.inputAccessoryView = self.toolBar
            self.inputAre.addSubview(self.inputTxt)
        }
        
        // 结果显示区
        if (true)
        {
            let y = self.inputAre.bounds.origin.y + self.inputAre.bounds.height + 10
            let h = self.view.bounds.size.height - self.inputAre.bounds.height - 10 - 49/*tabbar高度*/
            
            let frame1 = CGRect(x: self.view.bounds.origin.x, y: y, width: self.view.bounds.size.width, height: h)
            self.outView = UITextView(frame: frame1)
            self.outView.backgroundColor = UIColor.clear
            self.outView.font = UIFont.systemFont(ofSize: 16)
            self.outView.isEditable = false
            self.view.addSubview(self.outView)
        }
        
        // 结果工具：复制
        if (true)
        {
            self.clearBtn = UIButton(frame: CGRect(x: self.inputAre.bounds.width - 40, y: self.inputAre.bounds.height - 40, width: 40, height: 40))
            self.clearBtn.setImage(UIImage(named: "tabbar_clear"), for: .normal)
            self.clearBtn.setImage(loadColorIcon("tabbar_clear", color: UIColor.blue), for: .highlighted)
            self.clearBtn.backgroundColor = UIColor.clear
            self.clearBtn.addTarget(self, action: Selector("doClear"), for: UIControl.Event.touchUpInside)
            self.clearBtn.layer.zPosition = 100;
            //self.clearBtn.sizeToFit()
            self.voiceBtn = UIButton(frame: CGRect(x: self.inputAre.bounds.width - 90, y: self.inputAre.bounds.height - 40, width: 40, height: 40))
            self.voiceBtn.setImage(UIImage(named: "tabbar_microphone"), for: .normal)
            self.voiceBtn.setImage(loadColorIcon("tabbar_microphone", color: UIColor.blue), for: .highlighted)
            self.voiceBtn.backgroundColor = UIColor.clear
            self.voiceBtn.addTarget(self, action: Selector("onMicrophone"), for: UIControl.Event.touchUpInside)
            self.voiceBtn.layer.zPosition = 100;

            self.copyBtn = UIButton(frame: CGRect(x: self.outView.bounds.width - 50, y: self.outView.bounds.height - 50, width: 50, height: 50))
            self.copyBtn.setImage(UIImage(named: "tabbar_copy"), for: .normal)
            self.copyBtn.setImage(loadColorIcon("tabbar_copy", color: UIColor.blue), for: .highlighted)
            self.copyBtn.backgroundColor = UIColor.clear
            self.copyBtn.addTarget(self, action: Selector("doCopy"), for: UIControl.Event.touchUpInside)
            self.copyBtn.layer.zPosition = 100;
            //self.copyBtn.sizeToFit()

            self.playSoundBtn = UIButton(frame: CGRect(x: self.outView.bounds.width - 50, y: self.outView.bounds.height - 50, width: 50, height: 50))
            self.playSoundBtn.setImage(UIImage(named: "tabbar_playVoice"), for: .normal)
            self.playSoundBtn.setImage(loadColorIcon("tabbar_playVoice", color: UIColor.blue), for: .highlighted)
            self.playSoundBtn.backgroundColor = UIColor.clear
            self.playSoundBtn.addTarget(self, action: Selector("playVoice"), for: UIControl.Event.touchUpInside)
            self.playSoundBtn.layer.zPosition = 100;
            //self.soundBtn.sizeToFit()
            
            self.inputAre.addSubview(self.clearBtn)
            self.inputAre.addSubview(self.voiceBtn)
            self.outView.addSubview(self.copyBtn)
            //self.outView.addSubview(self.soundBtn)
        }
        
        // 语音按钮始终显示（英文界面也要能语音输入）
        self.voiceBtn.isHidden = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let w = self.inputAre?.bounds.width, w > 100 {
            self.clearBtn?.frame = CGRect(x: w - 44, y: self.inputAre.bounds.height - 44, width: 40, height: 40)
            self.voiceBtn?.frame = CGRect(x: w - 92, y: self.inputAre.bounds.height - 44, width: 40, height: 40)
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        //self.hidesBottomBarWhenPushed = false
    }

    override var preferredStatusBarStyle: UIStatusBarStyle
    {
        return UIStatusBarStyle.lightContent
    }
    
    func didSelectItem(at index: UInt) {
        
        prefs.set(Int(index), forKey: "tranLang")
        self.voiceBtn.isHidden = false
    }
    
    func textViewDidChange(textView: UITextView)
    {
    }
    
    // 翻译页语音：改 iOS 原生识别（与词典页一致，去百度 SDK 依赖）
    var trRec: SFSpeechRecognizer?
    var trReq: SFSpeechAudioBufferRecognitionRequest?
    var trTask: SFSpeechRecognitionTask?
    var trEngine: AVAudioEngine?
    var trListening: Bool = false
    var trTip: UILabel?

    // 录音浮层：麦克风 + 剩余秒数 + 「说完了」按钮
    var trPanel: UIView?
    var trPanelState: UILabel?
    var trPanelEcho: UILabel?
    var trCountdown: Timer?
    var trRemain: Int = 0
    let trMaxSeconds: Int = 10

    @objc func onMicrophone()
    {
        let idx = prefs.integer(forKey: "tranLang")
        if idx < self.froms.count && self.froms[idx] != "zh" {
            if let zh = self.froms.firstIndex(of: "zh") {
                prefs.set(zh, forKey: "tranLang")
                self.trTipShow("已切到中文翻译方向")
            }
        }
        if trListening { stopTrVoice(); return }
        // 先要「语音识别」权限，再要麦克风权限；两关都过了才起识别。
        // 原来缺这一步：权限还没授予时 recognitionTask 会直接报错，界面只显示「没听清」，看着就是语音失灵。
        SFSpeechRecognizer.requestAuthorization { st in
            DispatchQueue.main.async {
                switch st {
                case .authorized:
                    break
                case .notDetermined:
                    self.trTipShow("语音识别权限未决定，请重试并允许")
                    return
                case .denied, .restricted:
                    self.trTipShow("未授权语音识别，请到 设置→汉字先生 打开")
                    return
                @unknown default:
                    self.trTipShow("语音识别暂不可用")
                    return
                }
                AVAudioSession.sharedInstance().requestRecordPermission { ok in
                    DispatchQueue.main.async {
                        if !ok { self.trTipShow("未授权麦克风，请到 设置→汉字先生 打开"); return }
                        self.startTrVoice()
                    }
                }
            }
        }
    }

    func trTipShow(_ t: String)
    {
        trTip?.removeFromSuperview()
        let lab = UILabel()
        lab.text = t
        lab.font = UIFont.systemFont(ofSize: 14)
        lab.textColor = .white
        lab.backgroundColor = UIColor(white: 0.15, alpha: 0.92)
        lab.textAlignment = .center
        lab.numberOfLines = 0
        lab.frame = CGRect(x: 12, y: 90, width: self.view.bounds.width - 24, height: 40)
        lab.layer.cornerRadius = 8
        lab.clipsToBounds = true
        self.view.addSubview(lab)
        self.trTip = lab
    }

    // MARK: - 录音浮层（替回原来百度面板那套「还剩多久 / 说完了」）

    func trPanelShow()
    {
        trPanelHide()
        let w: CGFloat = 230
        let h: CGFloat = 132
        let box = UIView(frame: CGRect(x: (self.view.bounds.width - w) / 2,
                                       y: self.view.bounds.height - h - 150,
                                       width: w, height: h))
        box.backgroundColor = UIColor(white: 0.12, alpha: 0.94)
        box.layer.cornerRadius = 14
        box.clipsToBounds = true

        let mic = UILabel(frame: CGRect(x: 0, y: 8, width: w, height: 34))
        mic.text = "🎤"
        mic.font = UIFont.systemFont(ofSize: 26)
        mic.textAlignment = .center
        box.addSubview(mic)

        let state = UILabel(frame: CGRect(x: 0, y: 42, width: w, height: 22))
        state.text = "正在听… 剩 \(trMaxSeconds) 秒"
        state.font = UIFont.systemFont(ofSize: 14)
        state.textColor = .white
        state.textAlignment = .center
        box.addSubview(state)
        trPanelState = state

        let echo = UILabel(frame: CGRect(x: 8, y: 64, width: w - 16, height: 22))
        echo.text = ""
        echo.font = UIFont.systemFont(ofSize: 13)
        echo.textColor = UIColor(white: 0.85, alpha: 1)
        echo.textAlignment = .center
        echo.lineBreakMode = .byTruncatingTail
        box.addSubview(echo)
        trPanelEcho = echo

        let done = UIButton(type: .system)
        done.frame = CGRect(x: (w - 96) / 2, y: 92, width: 96, height: 30)
        done.setTitle("说完了", for: .normal)
        done.setTitleColor(.white, for: .normal)
        done.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        done.backgroundColor = UIColor(red: 0.12, green: 0.42, blue: 0.27, alpha: 1)
        done.layer.cornerRadius = 15
        done.addTarget(self, action: Selector("trFinishTap"), for: .touchUpInside)
        box.addSubview(done)

        self.view.addSubview(box)
        self.trPanel = box
    }

    func trPanelHide()
    {
        trCountdown?.invalidate()
        trCountdown = nil
        trPanel?.removeFromSuperview()
        trPanel = nil
        trPanelState = nil
        trPanelEcho = nil
    }

    func trStartCountdown()
    {
        trRemain = trMaxSeconds
        trCountdown?.invalidate()
        trCountdown = Timer.scheduledTimer(timeInterval: 1.0, target: self,
                                           selector: Selector("trTick"), userInfo: nil, repeats: true)
    }

    @objc func trTick()
    {
        trRemain -= 1
        if trRemain <= 0 {
            trPanelState?.text = "时间到"
            trFinishTap()
            return
        }
        trPanelState?.text = "正在听… 剩 \(trRemain) 秒"
    }

    // 手动「说完了」：立即收尾并翻译
    @objc func trFinishTap()
    {
        if !trListening {
            trPanelHide()
            return
        }
        stopTrVoice()
        if (self.inputTxt.text ?? "").isEmpty == false {
            self.doTran()
        }
    }

    func startTrVoice()
    {
        stopTrVoice()
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: [])
            try session.setActive(true, options: [])
        } catch {
            trTipShow("音频会话启动失败")
            return
        }
        trRec = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
        guard let rec = trRec, rec.isAvailable else {
            trTipShow("语音识别暂不可用，请稍后再试")
            return
        }
        trReq = SFSpeechAudioBufferRecognitionRequest()
        trReq?.shouldReportPartialResults = true
        let engine = AVAudioEngine()
        trEngine = engine
        let input = engine.inputNode
        let fmt = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: fmt) { buf, _ in
            self.trReq?.append(buf)
        }
        do {
            engine.prepare()
            try engine.start()
        } catch {
            trTipShow("麦克风启动失败")
            stopTrVoice()
            return
        }
        trListening = true
        trPanelShow()
        trStartCountdown()
        trTask = rec.recognitionTask(with: trReq!) { result, err in
            if let r = result {
                let t = r.bestTranscription.formattedString
                if !t.isEmpty {
                    DispatchQueue.main.async {
                        self.trPanelEcho?.text = t
                        self.inputTxt.text = t
                    }
                }
                if r.isFinal {
                    DispatchQueue.main.async {
                        self.stopTrVoice()
                        if (self.inputTxt.text ?? "").isEmpty == false { self.doTran() }
                    }
                }
            }
            if err != nil {
                DispatchQueue.main.async {
                    self.stopTrVoice()
                    if (self.inputTxt.text ?? "").isEmpty == false {
                        self.doTran()
                    } else {
                        self.trTipShow("没听清，请再说一次")
                    }
                }
            }
        }
    }

    func stopTrVoice()
    {
        trListening = false
        trPanelHide()
        trTask?.cancel(); trTask = nil
        trReq?.endAudio(); trReq = nil
        if let e = trEngine {
            e.stop()
            e.inputNode.removeTap(onBus: 0)
        }
        trEngine = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        if let v = trTip {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { v.removeFromSuperview() }
        }
    }

    // 百度自带 ui
    private func voice_ui()
    {
        self.inputTxt.endEditing(true)
        
        /**
        self.searchBar.isHidden = true
        self.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(VoiceInputViewController(), animated: true)
        **/
        if self.recognizerViewController == nil
        {
            self.recognizerViewController = BDRecognizerViewController(origin: CGPoint(x: 9, y: 128), with: BDTheme.lightBlue())
            self.bdParam = BDRecognizerViewParamsObject()
        }
        
        // 开发者信息，必须修改API_KEY和SECRET_KEY为在百度开发者平台申请得到的值，否则示例不能工作
        self.bdParam!.apiKey = "LAdtPcao8U8T6Vn7eKwwnjtL"
        self.bdParam!.secretKey = "a529e2f82826adb4b054e14f7f0f6e4f"
        // 设置是否需要语义理解，只在搜索模式有效
        self.bdParam!.isNeedNLU = false
        // 设置识别语言
        self.bdParam!.language = BDVoiceRecognitionLanguageChinese
        // 设置识别模式，分为搜索和输入
        self.bdParam!.recogPropList = [20000] // EVoiceRecognitionPropertyInput
        // 设置城市ID，当识别属性包含EVoiceRecognitionPropertyMap时有效
        self.bdParam!.cityID = 1
        // 设置显示效果，是否开启连续上屏
        self.bdParam!.resultShowMode = BDRecognizerResultShowModeContinuousShow
        // 设置提示音开关，是否打开，默认打开
        self.bdParam!.recordPlayTones = EBDRecognizerPlayTonesRecordPlay;
        
        self.bdParam!.isShowTipAfter3sSilence = false
        self.bdParam!.isShowHelpButtonWhenSilence = false
        self.bdParam!.tipsTitle = Lang("请说出你要查找的词组");
        self.bdParam!.tipsList = ["中国", "孔子"];
        
        self.bdParam!.appCode = "8310051"
        self.bdParam!.licenseFilePath = Bundle.main.path(forResource: "bdasr_temp_license", ofType: "dat")
        self.bdParam!.datFilePath = Bundle.main.path(forResource: "s_1", ofType: "")
        self.bdParam!.lmDatFilePath = Bundle.main.path(forResource: "s_2_InputMethod", ofType: "")
        self.bdParam!.recogGrammSlot = ["$name_CORE":"张三\n李四\n", "$song_CORE":"小苹果\n朋友\n"]
        
        self.recognizerViewController!.delegate = self
        self.recognizerViewController!.start(withParams: self.bdParam!)
    }
    
    // 不带百度 UI 的方法
    func voiceRecognitionResultOut(_ results: String!)
    {
        self.doClear()
        self.inputTxt.insertText(results)
        self.doTran()
    }
    
    // 语音识别结果
    func onEnd(withViews aBDRecognizerViewController: BDRecognizerViewController!, withResults aResults: [Any]!)
    {
        let rets = NSMutableString()
        for item in aResults
        {
            let result: NSArray = item as! NSArray
            let dict : NSDictionary = result.object(at: 0) as! NSDictionary
            rets.append(dict.allKeys[0] as! String)
        }
        let txt = rets as String
        self.doClear()
        self.inputTxt.insertText(txt)
        self.doTran()
    }
    
    @objc func playVoice()
    {
        
    }
    
    @objc func doCopy()
    {
        if self.outView.text.count > 0
        {
            let pasteBoard = UIPasteboard.general
            pasteBoard.string = self.outView.text
            
            ocUtils.showMessage(Lang("翻译结果已复制成功！"))
        }
    }
    
    @objc func doClear()
    {
        self.inputTxt.selectAll(nil)
        self.inputTxt.deleteBackward()
    }
    
    @objc func doCancel()
    {
        self.inputTxt.endEditing(true)
    }
    
    @objc func doTran()
    {
        self.inputTxt.endEditing(true)
        
        DispatchQueue.global().async {
            
            //这里写需要大量时间的代码
            //println("这里写需要大量时间的代码")
            let ret = self.baiduTran()
            
            DispatchQueue.main.async {
                
                //这里返回主线程，写需要主线程执行的代码
                //println("这里返回主线程，写需要主线程执行的代码")
                self.outView.text = ret
            }
        }
    }
    
    func baiduTran() -> String
    {
        if let str = self.inputTxt.text
        {
            if str.count > 0
            {
                let from = self.froms[prefs.integer(forKey: "tranLang")]
                let to = self.tos[prefs.integer(forKey: "tranLang")]
                let q = str
                let appid = "20160624000023932"
                let pw = "IyhbkLomuFDSU6izeVmd"
                let salt = 100000 + (arc4random() % 100000)
                let sign = md5String(appid + q + "\(salt)" + pw)
                
                let qq = escape(q)
                // 百度直连延续原样（2026-10-29 实测 key 仍有效），端点升级为 https
                let u = "https://api.fanyi.baidu.com/api/trans/vip/translate?q=\(qq)&from=\(from)&to=\(to)&appid=\(appid)&salt=\(salt)&sign=\(sign)"
                
                let url: URL? = URL(string: u)
                let tranRet: Data! = try? Data(contentsOf: url!)
                if tranRet != nil
                {
                    if let json = try? JSONSerialization.jsonObject(with: tranRet, options: .allowFragments)
                    {
                        // 兼容格式: {"from":"en","to":"zh","trans_result":[{"src":"apple","dst":"\u82f9\u679c"}]}
                        if let dict = json as? NSDictionary
                        {
                            if let trans_result = dict.object(forKey: "trans_result") as? NSArray
                            {
                                if trans_result.count > 0
                                {
                                    if let dd: NSDictionary = trans_result[0] as? NSDictionary
                                    {
                                        if let dst = dd["dst"] as? String
                                        {
                                            MyLog(dst)
                                            return dst
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        return ""
    }
    
}
