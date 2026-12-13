//
//  L1LearnView.swift
//  汉字先生 · 一级 300 字学习模块（商业版第一版）
//  三个页面：L1HomeController（等级首页）→ L1GroupController（分组字表）→ L1CardController（字卡）
//  数据源：L1Data.swift（由一字一码 v38 定稿派生）
//

import UIKit

private let kSongti = "Songti SC"

func l1Font(_ size: CGFloat, bold: Bool = false) -> UIFont {
    let name = bold ? "Songti SC Bold" : kSongti
    return UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
}

// MARK: - 等级首页

class L1HomeController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    var table: UITableView!
    var header: UIView!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "一级 300 字"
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
        let box = UIView(frame: CGRect(x: 0, y: 0, width: w, height: 190))
        box.backgroundColor = UIColor.white

        let line1 = UILabel(frame: CGRect(x: 20, y: 22, width: w - 40, height: 30))
        line1.text = "用声调打字，用笔画写字"
        line1.font = l1Font(20, bold: true)
        line1.textColor = UIColor(white: 0.1, alpha: 1)
        box.addSubview(line1)

        let line2 = UILabel(frame: CGRect(x: 20, y: 56, width: w - 40, height: 22))
        line2.text = "输入即是识字 · 一级 " + "\(L1Data.all.count)" + " 字"
        line2.font = l1Font(14)
        line2.textColor = UIColor(white: 0.45, alpha: 1)
        box.addSubview(line2)

        let note = UILabel(frame: CGRect(x: 20, y: 92, width: w - 40, height: 60))
        note.numberOfLines = 0
        note.text = "每字一笔一码：笔母串按书写顺序逐笔取母，鼎氏拼音记调。\n共 \(L1Data.groupCount) 组，每组 \(L1Data.groupSize) 字。"
        note.font = l1Font(13)
        note.textColor = UIColor(white: 0.35, alpha: 1)
        box.addSubview(note)
        return box
    }

    func numberOfSections(in tableView: UITableView) -> Int { 1 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return L1Data.groupCount
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 68 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "g", for: indexPath)
        let g = L1Data.group(indexPath.row)
        cell.textLabel?.text = "第 \(indexPath.row + 1) 组　\(g.first?.ch ?? "") … \(g.last?.ch ?? "")　（\(g.count) 字）"
        cell.textLabel?.font = l1Font(16)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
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
        btn.setTitle("看笔顺", for: .normal)
        btn.titleLabel?.font = l1Font(16)
        btn.addTarget(self, action: #selector(playStroke), for: .touchUpInside)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor(white: 0.8, alpha: 1).cgColor
        btn.layer.cornerRadius = 8
        view.addSubview(btn)

        detail = UILabel(frame: CGRect(x: 20, y: 306, width: w - 40, height: 200))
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
