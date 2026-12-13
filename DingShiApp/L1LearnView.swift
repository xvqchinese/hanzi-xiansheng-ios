//
//  L1LearnView.swift
//  汉字先生 · 学院模块（商业版）
//  首页按《国际中文教育中文水平等级标准》(GF 0025—2021) 三等九级做等级导航：
//  顶部下拉选级，一级 300 字已入库可学，二至九级显示标准字数、待入库。
//  页面链：L1HomeController（等级首页）→ L1GroupController（分组字表）→ L1CardController（字卡）
//  数据源：L1Data.swift（由一字一码 v38 定稿派生）
//

import UIKit

private let kSongti = "Songti SC"

func l1Font(_ size: CGFloat, bold: Bool = false) -> UIFont {
    let name = bold ? "Songti SC Bold" : kSongti
    return UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
}

// MARK: - 等级标准（GF 0025—2021 语言量化指标总表）

struct L1Level {
    let level: Int          // 1...6；7 表示「七—九级」
    let charsTotal: Int     // 累计汉字
    let charsNew: Int       // 本级新增汉字
    let vocabTotal: Int     // 累计词汇
    let band: String        // 初等 / 中等 / 高等

    var name: String { level <= 6 ? "HSK \(level)" : "HSK 7–9" }
    var bandName: String {
        switch band {
        case "初等": return "初等 / Elementary"
        case "中等": return "中等 / Intermediate"
        default:    return "高等 / Advanced"
        }
    }
    var menuTitle: String {
        level <= 6
            ? "HSK \(level) · \(charsTotal) 字（+\(charsNew)）· 词 \(vocabTotal)"
            : "HSK 7–9 · 3000 字（+1200）· 词 11092"
    }
}

enum L1Levels {
    static let all: [L1Level] = [
        L1Level(level: 1, charsTotal: 300,  charsNew: 300,  vocabTotal: 500,   band: "初等"),
        L1Level(level: 2, charsTotal: 600,  charsNew: 300,  vocabTotal: 1272,  band: "初等"),
        L1Level(level: 3, charsTotal: 900,  charsNew: 300,  vocabTotal: 2245,  band: "初等"),
        L1Level(level: 4, charsTotal: 1200, charsNew: 300,  vocabTotal: 3245,  band: "中等"),
        L1Level(level: 5, charsTotal: 1500, charsNew: 300,  vocabTotal: 4316,  band: "中等"),
        L1Level(level: 6, charsTotal: 1800, charsNew: 300,  vocabTotal: 5456,  band: "中等"),
        L1Level(level: 7, charsTotal: 3000, charsNew: 1200, vocabTotal: 11092, band: "高等"),
    ]
}

// MARK: - 等级首页

class L1HomeController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    var table: UITableView!
    var levelBtn: UIButton!
    var levelIndex: Int = 0     // 0 = HSK 1（已入库）
    var hasData: Bool { levelIndex == 0 }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = Lang("学院")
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
        line1.text = "用声调打字，用笔画写字"
        line1.font = l1Font(19, bold: true)
        line1.textColor = UIColor(white: 0.1, alpha: 1)
        box.addSubview(line1)

        let line2 = UILabel(frame: CGRect(x: 20, y: 48, width: w - 40, height: 20))
        line2.text = "输入即是识字 · 对标 GF 0025—2021 三等九级"
        line2.font = l1Font(12)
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
        tip.text = "字数与词汇量取自《国际中文教育中文水平等级标准》总表；\n七—九级为高等，标准不按级细分。"
        box.addSubview(tip)

        refreshLevelTitle()
        return box
    }

    func refreshLevelTitle() {
        let l = L1Levels.all[levelIndex]
        let mark = hasData ? "" : "（未入库）"
        levelBtn.setTitle(l.name + "　" + "\(l.charsTotal)" + " 字" + mark + "　" + l.bandName, for: .normal)
    }

    @objc func showLevelMenu() {
        let sheet = UIAlertController(title: "选择等级 / Level", message: nil, preferredStyle: .actionSheet)
        for (i, l) in L1Levels.all.enumerated() {
            let mark = (i == 0) ? " ✓" : "（未入库）"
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
        return hasData ? L1Data.groupCount : 1
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 68 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "g", for: indexPath)
        cell.accessoryType = .none
        if !hasData {
            let l = L1Levels.all[levelIndex]
            cell.textLabel?.text = "\(l.name) 共 \(l.charsTotal) 字，本级新增 \(l.charsNew) 字，词 \(l.vocabTotal)"
            cell.textLabel?.font = l1Font(14)
            cell.textLabel?.numberOfLines = 2
            cell.textLabel?.textColor = UIColor(white: 0.45, alpha: 1)
            return cell
        }
        let g = L1Data.group(indexPath.row)
        cell.textLabel?.text = "第 \(indexPath.row + 1) 组　\(g.first?.ch ?? "") … \(g.last?.ch ?? "")　（\(g.count) 字）"
        cell.textLabel?.font = l1Font(16)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard hasData else { return }
        let vc = L1GroupController()
        vc.groupIndex = indexPath.row
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - 分组字表

class L1GroupController: UITableViewController {

    var groupIndex: Int = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "第 \(groupIndex + 1) 组"
        tableView.rowHeight = 76
        tableView.register(L1Cell.self, forCellReuseIdentifier: "c")
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return L1Data.group(groupIndex).count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath) as! L1Cell
        cell.setChar(L1Data.group(groupIndex)[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let vc = L1CardController()
        vc.item = L1Data.group(groupIndex)[indexPath.row]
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
