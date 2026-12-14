//
//  L1LearnView.swift
//  汉字先生 · 学院模块（商业版）
//  首页按《国际中文教育中文水平等级标准》(GF 0025—2021) 三等九级做等级导航：
//  顶部下拉选级，一级 300 字已入库可学，二至九级显示标准字数、待入库。
//  页面链：L1HomeController（等级首页）→ L1GroupController（分组字表）→ L1CardController（字卡）
//  数据源：L1Data.swift（由一字一码 v38 定稿派生）
//

import UIKit
import StoreKit

private let kSongti = "Songti SC"

func l1Font(_ size: CGFloat, bold: Bool = false) -> UIFont {
    let name = bold ? "Songti SC Bold" : kSongti
    return UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
}

// MARK: - 等级标准（GF 0025—2021 语言量化指标总表）

struct L1Level {
    let level: Int          // 1...9
    let charsTotal: Int     // 累计汉字
    let charsNew: Int       // 本级新增汉字
    let vocabTotal: Int     // 累计词汇；0 = 高等不按级细分
    let band: String        // 初等 / 中等 / 高等

    static let letters = ["A","B","C","D","E","F","G","H","I"]
    static let zhDigits = ["一","二","三","四","五","六","七","八","九"]
    /// 中文系统用汉字数字「一」～「九」级；非中文系统用 Level A～Level I
    static var isChinese: Bool { (Locale.preferredLanguages.first ?? "").hasPrefix("zh") }
    var letter: String { L1Level.letters[min(max(level-1,0),8)] }
    var name: String {
        if L1Level.isChinese {
            return "\(L1Level.zhDigits[min(max(level-1,0),8)]) 级"
        }
        return "Level \(letter)"
    }
    var bandName: String {
        switch band {
        case "初等": return "初等 / Elementary"
        case "中等": return "中等 / Intermediate"
        default:    return "高等 / Advanced"
        }
    }
    var menuTitle: String {
        if level <= 6 {
            return "\(name) · \(charsTotal) 字（+\(charsNew)）· 词 \(vocabTotal)"
        }
        let v = vocabTotal > 0 ? "词 \(vocabTotal)" : "词不细分"
        return "\(name) · \(charsTotal) 字（+\(charsNew)）· \(v)"
    }
}

// 九级拆分：一级至六级按标准 300 递增（累计 300…1800）；
// 高等七—九级标准只给合计 1200 字（累计 3000），本产品自行拆为三级：
// 七级 +600（累计 2400）、八级 +300（2700）、九级 +300（3000）。
enum L1Levels {
    static let all: [L1Level] = [
        L1Level(level: 1, charsTotal: 300,  charsNew: 300, vocabTotal: 500,   band: "初等"),
        L1Level(level: 2, charsTotal: 600,  charsNew: 300, vocabTotal: 1272,  band: "初等"),
        L1Level(level: 3, charsTotal: 900,  charsNew: 300, vocabTotal: 2245,  band: "初等"),
        L1Level(level: 4, charsTotal: 1200, charsNew: 300, vocabTotal: 3245,  band: "中等"),
        L1Level(level: 5, charsTotal: 1500, charsNew: 300, vocabTotal: 4316,  band: "中等"),
        L1Level(level: 6, charsTotal: 1800, charsNew: 300, vocabTotal: 5456,  band: "中等"),
        L1Level(level: 7, charsTotal: 2400, charsNew: 600, vocabTotal: 0,     band: "高等"),
        L1Level(level: 8, charsTotal: 2700, charsNew: 300, vocabTotal: 0,     band: "高等"),
        L1Level(level: 9, charsTotal: 3000, charsNew: 300, vocabTotal: 11092, band: "高等"),
    ]
}

// MARK: - 等级首页

class L1HomeController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    var table: UITableView!
    var levelBtn: UIButton!
    var levelIndex: Int = 0     // 0 = A 级（已入库）；levelIndex+1 即级序号
    var hasData: Bool { LevelData.hasData(levelIndex + 1) && (L1Store.isUnlocked(levelIndex + 1) || L1Store.devMode) }
    var devMode: Bool { L1Store.devMode }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = Lang("拆一拆")
        self.view.backgroundColor = UIColor.white

        table = UITableView(frame: view.bounds, style: .plain)
        table.delegate = self
        table.dataSource = self
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.tableHeaderView = makeHeader()
        table.register(UITableViewCell.self, forCellReuseIdentifier: "g")
        view.addSubview(table)
    }

    func makeHeader() -> UIView {
        let w = view.bounds.width
        let box = UIView(frame: CGRect(x: 0, y: 0, width: w, height: 208))
        box.backgroundColor = UIColor.white

        let line1 = UILabel(frame: CGRect(x: 20, y: 18, width: w - 40, height: 28))
        line1.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(onTitleTap))
        line1.addGestureRecognizer(tap)
        line1.text = "用声调打字，用笔画写字"
        line1.font = l1Font(19, bold: true)
        line1.textColor = UIColor(white: 0.1, alpha: 1)
        box.addSubview(line1)

        let line2 = UILabel(frame: CGRect(x: 20, y: 48, width: w - 40, height: 20))
        line2.text = L1Level.isChinese
            ? "汉字先生 · 识字专家"
            : "Hand of Chinese, Chinese character literacy specialist"
        line2.font = l1Font(12)
        line2.adjustsFontSizeToFitWidth = true
        line2.minimumScaleFactor = 0.62
        line2.textColor = UIColor(white: 0.45, alpha: 1)
        box.addSubview(line2)

        // 等级下拉
        levelBtn = UIButton(type: .system)
        levelBtn.frame = CGRect(x: 20, y: 78, width: w - 40, height: 48)
        levelBtn.contentHorizontalAlignment = .left
        levelBtn.titleEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 0)
        levelBtn.titleLabel?.font = l1Font(16, bold: true)
        levelBtn.setTitleColor(UIColor(white: 0.12, alpha: 1), for: .normal)
        levelBtn.layer.borderWidth = 1
        levelBtn.layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
        levelBtn.layer.cornerRadius = 8
        levelBtn.addTarget(self, action: #selector(showLevelMenu), for: .touchUpInside)
        box.addSubview(levelBtn)

        let arrow = UILabel(frame: CGRect(x: w - 56, y: 78, width: 32, height: 48))
        arrow.text = "▾"
        arrow.textAlignment = .center
        arrow.font = UIFont.systemFont(ofSize: 18)
        arrow.textColor = UIColor(white: 0.45, alpha: 1)
        arrow.isUserInteractionEnabled = false
        box.addSubview(arrow)

        let tip = UILabel(frame: CGRect(x: 20, y: 134, width: w - 40, height: 56))
        tip.numberOfLines = 0
        tip.font = l1Font(12)
        tip.textColor = UIColor(white: 0.5, alpha: 1)
        tip.text = "A—I 九级的字数与词汇量，对齐《国际中文教育中文水平等级标准》总表；\n高等三级（G/H/I）按 2400 / 2700 / 3000 递进。"
        box.addSubview(tip)

        refreshLevelTitle()
        return box
    }

    private var tapCount = 0
    private var lastTap: TimeInterval = 0

    @objc func onTitleTap() {
        let now = Date().timeIntervalSince1970
        tapCount = (now - lastTap < 2.0) ? tapCount + 1 : 1
        lastTap = now
        if tapCount >= 7 {
            tapCount = 0
            L1Store.devMode = !L1Store.devMode
            let msg = L1Store.devMode ? "开发者模式已开启" : "开发者模式已关闭"
            let a = UIAlertController(title: msg, message: L1Store.devMode ? "所有等级数据可直接进入查看，不需要购买。" : nil, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "好", style: .default, handler: nil))
            present(a, animated: true, completion: nil)
            table.reloadData()
        }
    }

    func refreshLevelTitle() {
        let l = L1Levels.all[levelIndex]
        let mark = hasData ? "" : "（未解锁）"
        levelBtn.setTitle(l.name + "　" + "\(l.charsTotal)" + " 字" + mark + "　" + l.bandName, for: .normal)
    }

    @objc func showLevelMenu() {
        let sheet = UIAlertController(title: "选择等级 / Level", message: nil, preferredStyle: .actionSheet)
        for (i, l) in L1Levels.all.enumerated() {
            let mark = (i == 0) ? " ✓" : ""
            sheet.addAction(UIAlertAction(title: l.menuTitle + mark, style: .default) { [weak self] _ in
                guard let self = self else { return }
                self.levelIndex = i
                self.refreshLevelTitle()
                self.table.reloadData()
            })
        }
        sheet.addAction(UIAlertAction(title: "取消 / Cancel", style: .cancel, handler: nil))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = levelBtn
            pop.sourceRect = levelBtn.bounds
        }
        present(sheet, animated: true, completion: nil)
    }

    func numberOfSections(in tableView: UITableView) -> Int { 1 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return hasData ? LevelData.groupCount(levelIndex + 1) : 2
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return hasData ? 68 : (indexPath.row == 0 ? 76 : 56)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: "g")
        cell.accessoryType = .none
        cell.accessoryView = nil
        if !hasData {
            let l = L1Levels.all[levelIndex]
            if indexPath.row == 0 {
                cell.textLabel?.text = "\(l.name) 共 \(l.charsTotal) 字，本级新增 \(l.charsNew) 字" + (l.vocabTotal > 0 ? "，词 \(l.vocabTotal)" : "")
                cell.textLabel?.font = l1Font(14)
                cell.textLabel?.numberOfLines = 2
                cell.textLabel?.textColor = UIColor(white: 0.45, alpha: 1)
            } else if L1Store.devMode {
                cell.textLabel?.text = "\(l.name) 数据待入库（开发者模式，无需购买）"
                cell.textLabel?.font = l1Font(14)
                cell.textLabel?.textColor = UIColor(white: 0.45, alpha: 1)
                cell.accessoryType = .none
            } else {
                cell.textLabel?.text = "解锁 \(l.name) · \(l.charsNew) 字"
                cell.textLabel?.font = l1Font(15, bold: true)
                cell.textLabel?.textColor = UIColor(red: 0.85, green: 0.33, blue: 0.18, alpha: 1)
                cell.accessoryType = .disclosureIndicator
            }
            return cell
        }
        let g = LevelData.group(levelIndex + 1, indexPath.row)
        cell.textLabel?.text = "第 \(indexPath.row + 1) 组　\(g.first?.ch ?? "") … \(g.last?.ch ?? "")　（\(g.count) 字）"
        cell.textLabel?.font = l1Font(16)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if !hasData {
            if indexPath.row == 1 && !L1Store.devMode {
                let l = L1Levels.all[levelIndex]
                let vc = L1PayController()
                vc.level = l
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return
        }
        let vc = L1GroupController()
        vc.levelIndex = levelIndex + 1
        vc.groupIndex = indexPath.row
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - 分组字表

class L1GroupController: UITableViewController {

    var groupIndex: Int = 0
    var levelIndex: Int = 1

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "第 \(groupIndex + 1) 组"
        tableView.rowHeight = 76
        tableView.register(L1Cell.self, forCellReuseIdentifier: "c")
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return LevelData.group(levelIndex, groupIndex).count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath) as! L1Cell
        cell.setChar(LevelData.group(levelIndex, groupIndex)[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let vc = L1CardController()
        vc.item = LevelData.group(levelIndex, groupIndex)[indexPath.row]
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

class L1Cell: UITableViewCell {
    let big = UILabel()
    let mid = UILabel()
    let small = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        big.font = l1Font(30); big.textColor = UIColor(white: 0.1, alpha: 1)
        mid.font = l1Font(14); mid.textColor = UIColor(white: 0.35, alpha: 1)
        small.font = l1Font(13); small.textColor = UIColor(white: 0.55, alpha: 1)
        small.numberOfLines = 1
        contentView.addSubview(big); contentView.addSubview(mid); contentView.addSubview(small)
    }
    required init?(coder: NSCoder) { fatalError() }

    func setChar(_ c: L1Char) {
        big.text = c.ch
        mid.text = c.pinyin + "　" + c.main + "　" + c.bimu
        small.text = c.cn
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let h = contentView.bounds.height
        big.frame = CGRect(x: 16, y: h/2 - 22, width: 44, height: 44)
        let x: CGFloat = 72
        mid.frame = CGRect(x: x, y: h/2 - 22, width: contentView.bounds.width - x - 16, height: 22)
        small.frame = CGRect(x: x, y: h/2 + 4, width: contentView.bounds.width - x - 16, height: 20)
    }
}

// MARK: - 字卡

class L1CardController: UIViewController {

    var item: L1Char!
    var big: UILabel!
    var detail: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.white
        self.title = item.ch

        let w = view.bounds.width
        big = UILabel(frame: CGRect(x: 0, y: 90, width: w, height: 120))
        big.textAlignment = .center
        big.text = item.ch
        big.font = UIFont(name: "楷体_GB2312_v2", size: 88) ?? l1Font(88)
        big.textColor = UIColor(white: 0.1, alpha: 1)
        view.addSubview(big)

        let code = UILabel(frame: CGRect(x: 20, y: 208, width: w - 40, height: 22))
        code.textAlignment = .center
        code.text = item.bimu + "　" + item.all
        code.font = l1Font(15)
        code.textColor = UIColor(white: 0.4, alpha: 1)
        view.addSubview(code)

        let btn = UIButton(type: .system)
        btn.frame = CGRect(x: (w - 160)/2, y: 244, width: 160, height: 40)
        btn.setTitle("看笔顺 / Strokes", for: .normal)
        btn.titleLabel?.font = l1Font(15)
        btn.addTarget(self, action: #selector(playStroke), for: .touchUpInside)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor(white: 0.8, alpha: 1).cgColor
        btn.layer.cornerRadius = 8
        view.addSubview(btn)

        detail = UILabel(frame: CGRect(x: 20, y: 306, width: w - 40, height: 240))
        detail.numberOfLines = 0
        let para = NSMutableParagraphStyle()
        para.lineSpacing = 8
        detail.attributedText = NSAttributedString(string:
            "笔画：\(item.strokes) 笔\n释义：\(item.cn)\n常用词：\(item.words)\nEnglish：\(item.en)",
            attributes: [.font: l1Font(15), .foregroundColor: UIColor(white: 0.25, alpha: 1),
                         .paragraphStyle: para])
        view.addSubview(detail)
    }

    @objc func playStroke() {
        let flash = HZFlashView()
        flash.setWord(word: item.ch as NSString)
        flash.show()
    }
}

// MARK: - 按级付费（StoreKit）

// 商品 ID 约定：主包 Bundle ID（DWIMECN.DingShi.App）+ .hsk{N}，即
// DWIMECN.DingShi.App.levelB … levelI，对应 B—I 级各一张按级卡。
// A 级（300 字）为免费体验，不含付费商品。
enum L1Store {

    static func productID(_ level: Int) -> String { "DWIMECN.DingShi.App.level\(L1Level.letters[min(max(level-1,0),8)])" }

    private static let kUnlocked = "L1UnlockedLevels"

    static func isUnlocked(_ level: Int) -> Bool {
        if level == 1 { return true }
        let set = UserDefaults.standard.array(forKey: kUnlocked) as? [Int] ?? []
        return set.contains(level)
    }

    // 开发者模式：连点学院页标题 7 次开启/关闭，开启后不受付费墙限制
    private static let kDev = "L1DevMode"
    static var devMode: Bool {
        get { UserDefaults.standard.bool(forKey: kDev) }
        set { UserDefaults.standard.set(newValue, forKey: kDev) }
    }

    static func unlock(_ level: Int) {
        var set = UserDefaults.standard.array(forKey: kUnlocked) as? [Int] ?? []
        if !set.contains(level) {
            set.append(level)
            UserDefaults.standard.set(set, forKey: kUnlocked)
        }
    }

    /// 个人中心用：已解锁的全部等级（含 A 级免费）
    static func unlockedLevels() -> [Int] {
        var s: [Int] = [1]
        let arr = UserDefaults.standard.array(forKey: kUnlocked) as? [Int] ?? []
        s += arr.filter { $0 > 1 }
        return Array(Set(s)).sorted()
    }

    /// 个人中心用：已解锁的最高累计字数
    static func unlockedChars() -> Int {
        let lv = unlockedLevels()
        return L1Levels.all.filter { lv.contains($0.level) }.map { $0.charsTotal }.max() ?? 300
    }
}

class L1PayController: UIViewController {

    var level: L1Level!
    private let priceLabel = UILabel()
    private let buyBtn = UIButton(type: .system)
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.white
        self.title = ""

        let w = view.bounds.width
        let head = UILabel(frame: CGRect(x: 20, y: 24, width: w - 40, height: 44))
        head.text = level.name
        head.font = l1Font(30, bold: true)
        head.textColor = UIColor(white: 0.1, alpha: 1)
        view.addSubview(head)

        let sub = UILabel(frame: CGRect(x: 20, y: 70, width: w - 40, height: 22))
        sub.text = level.bandName + "　累计 \(level.charsTotal) 字"
        sub.font = l1Font(14)
        sub.textColor = UIColor(white: 0.45, alpha: 1)
        view.addSubview(sub)

        let body = UILabel(frame: CGRect(x: 20, y: 108, width: w - 40, height: 130))
        body.numberOfLines = 0
        let para = NSMutableParagraphStyle(); para.lineSpacing = 7
        var txt = "本级新增 \(level.charsNew) 字\n"
        txt += "每字含：一字一码 · 笔母串 · 笔顺演示 · 中文释义 · 英文释义 · 常用词\n"
        txt += "解锁后本级全部汉字永久可学，一级 300 字继续免费。"
        body.attributedText = NSAttributedString(string: txt, attributes: [
            .font: l1Font(14), .foregroundColor: UIColor(white: 0.25, alpha: 1), .paragraphStyle: para])
        view.addSubview(body)

        priceLabel.frame = CGRect(x: 20, y: 250, width: w - 40, height: 40)
        priceLabel.textAlignment = .center
        priceLabel.font = l1Font(20, bold: true)
        priceLabel.textColor = UIColor(red: 0.85, green: 0.33, blue: 0.18, alpha: 1)
        priceLabel.text = "读取价格中…"
        view.addSubview(priceLabel)

        buyBtn.frame = CGRect(x: 20, y: 300, width: w - 40, height: 50)
        buyBtn.setTitle("购买并解锁本级", for: .normal)
        buyBtn.titleLabel?.font = l1Font(17, bold: true)
        buyBtn.setTitleColor(.white, for: .normal)
        buyBtn.backgroundColor = UIColor(red: 0.85, green: 0.33, blue: 0.18, alpha: 1)
        buyBtn.layer.cornerRadius = 10
        buyBtn.addTarget(self, action: #selector(tapBuy), for: .touchUpInside)
        view.addSubview(buyBtn)

        statusLabel.frame = CGRect(x: 20, y: 362, width: w - 40, height: 60)
        statusLabel.numberOfLines = 0
        statusLabel.font = l1Font(12)
        statusLabel.textColor = UIColor(white: 0.5, alpha: 1)
        statusLabel.text = ""
        view.addSubview(statusLabel)

        loadPrice()
    }

    private func loadPrice() {
        if #available(iOS 15.0, *) {
            Task { @MainActor in
                await fetchPrice(retry: 2)
            }
        } else {
            priceLabel.text = "需要 iOS 15 以上"
            buyBtn.isEnabled = false
        }
    }

    @available(iOS 15.0, *)
    @MainActor
    private func fetchPrice(retry: Int) async {
        var lastError: Error? = nil
        var attempts = retry + 1
        while attempts > 0 {
            do {
                let products = try await Product.products(for: [L1Store.productID(level.level)])
                if let p = products.first {
                    priceLabel.text = p.displayPrice
                    buyBtn.isEnabled = true
                    statusLabel.text = ""
                    return
                }
                lastError = nil
            } catch {
                lastError = error
            }
            attempts -= 1
            if attempts > 0 {
                try? await Task.sleep(nanoseconds: 800_000_000)
            }
        }
        priceLabel.text = "点此重试"
        buyBtn.isEnabled = true
        statusLabel.text = (lastError == nil) ? "价格暂未加载，点此重试。" : "网络连接失败，点此重试。"
    }

    @objc func tapBuy() {
        if #available(iOS 15.0, *) {
        } else { return }
        buyBtn.isEnabled = false
        statusLabel.text = "正在发起购买…"
        Task { @MainActor in
            do {
                let products = try await Product.products(for: [L1Store.productID(level.level)])
                guard let product = products.first else {
                    statusLabel.text = "价格暂未加载，正在重试…"
                    buyBtn.isEnabled = true
                    await fetchPrice(retry: 1)
                    return
                }
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    if case .verified(let tx) = verification {
                        L1Store.unlock(level.level)
                        await tx.finish()
                        statusLabel.text = "已解锁 \(level.name)，返回学院即可学习。"
                        priceLabel.text = "已解锁"
                    } else {
                        statusLabel.text = "交易校验未通过。"
                        buyBtn.isEnabled = true
                    }
                case .userCancelled:
                    statusLabel.text = "已取消。"
                    buyBtn.isEnabled = true
                case .pending:
                    statusLabel.text = "交易待批准（如家长控制），批准后自动解锁。"
                @unknown default:
                    statusLabel.text = "未知结果。"
                    buyBtn.isEnabled = true
                }
            } catch {
                statusLabel.text = "购买失败：\(error.localizedDescription)"
                buyBtn.isEnabled = true
            }
        }
    }
}
