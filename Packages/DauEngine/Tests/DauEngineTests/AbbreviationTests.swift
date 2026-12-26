import DauEngine
import Foundation
import Testing

/// D31 "Chữ viết tắt và giá tiền có đ": a word without a vowel, or one all in capitals and without
/// a tone, keeps its đ; there the đ key works on any d that is not after a vowel, and more of it
/// goes through the pairs of d and đ (D26).
@Suite("Abbreviations and prices keep their đ (D31)")
struct AbbreviationTests {
    @Test(
        "without a vowel, in capitals or not",
        arguments: [
            Case("SDDT ", "SĐT "), Case("HDD ", "HĐ "), Case("GDD ", "GĐ "), Case("CDDS ", "CĐS "),
            Case("DDH ", "ĐH "), Case("DDHQG ", "ĐHQG "), Case("HDDQT ", "HĐQT "),
            Case("DDKXDD ", "ĐKXĐ "), Case("HDDLDD ", "HĐLĐ "), Case("HDDTW ", "HĐTW "),
            Case("QDD-UBND ", "QĐ-UBND "), Case("NDD-CP ", "NĐ-CP "), Case("QDD.", "QĐ."),
            Case("LDDTBXH ", "LĐTBXH "), Case("QyDD ", "QyĐ "),
            Case("sddt ", "sđt "), Case("ddc ", "đc "), Case("ddk ", "đk "), Case("hdd ", "hđ "),
            Case("Sddt ", "Sđt "), Case("Dds ", "Đs "), Case("hDd ", "hĐ "),  // D34
            Case("SDDT", "SĐT"), Case("SDDT⏎", "SĐT\n"), Case("SDDT←", "SĐT"),
        ])
    func withoutVowel(_ c: Case) { expectWithEveryOption(c) }

    @Test(
        "with a vowel, all in capitals and without a tone",
        arguments: [
            Case("ATLDD ", "ATLĐ "), Case("ATVSLDD ", "ATVSLĐ "), Case("ATNDD ", "ATNĐ "),
            Case("AHLDD ", "AHLĐ "), Case("ANTDD ", "ANTĐ "), Case("HDDBA ", "HĐBA "),
            Case("NLDDO ", "NLĐO "), Case("BTVDDU ", "BTVĐU "), Case("DDUCA ", "ĐUCA "),
            Case("DDAMH ", "ĐAMH "), Case("DDA1 ", "ĐA1 "), Case("QDD15A ", "QĐ15A "),
            Case("OOTDD ", "ÔTĐ "), Case("DDHYD ", "ĐHYD "), Case("DDUBQP.", "ĐUBQP."),
        ])
    func inCapitals(_ c: Case) { expectWithEveryOption(c) }

    private func expectWithEveryOption(_ c: Case) {
        expectTyped(c.keys, c.expected)
        expectTyped(c.keys, c.expected, EngineOptions(inputMethod: .simpleTelex))
        expectTyped(c.keys, c.expected, EngineOptions(freeMarking: false))
        expectTyped(c.keys, c.expected, EngineOptions(autoRestore: false))
    }

    @Test(
        "other words with a vowel go back to their keys (D4)",
        arguments: [
            Case("atldd ", "atldd "), Case("Hddba ", "Hddba "), Case("sddta ", "sddta "),
            Case("hddtemp ", "hddtemp "), Case("nddi ", "nddi "), Case("ddeq ", "ddeq "),
            Case("ddhyd ", "ddhyd "), Case("ddyss ", "ddyss "),
            Case("Granddad ", "Granddad "), Case("granddaughter ", "granddaughter "),
            Case("DDASQ ", "DDASQ "),  // "ĐÁQ": an abbreviation has no tone
            Case("DDoS ", "Đó "), Case("DDOS ", "ĐÓ "),
        ])
    func otherWords(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "\"dd\" after a vowel is English",
        arguments: [
            Case("ADD ", "ADD "), Case("ADDD ", "ADDD "), Case("ADDRESS ", "ADDRESS "),
            Case("ODD ", "ODD "), Case("HIDDEN ", "HIDDEN "), Case("MIDDLE ", "MIDDLE "),
            Case("BUDDY ", "BUDDY "), Case("LYDDA ", "LYDDA "), Case("CHEDDAR ", "CHEDDAR "),
            Case("middle ", "middle "),
            Case("add ", "add "), Case("ddxad ", "ddxad "),
        ])
    func afterVowel(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "in capitals too, a đ made by a d after a vowel (D28) is no abbreviation's",
        arguments: [
            Case("DIED ", "DIED "), Case("DODGE,", "DODGE,"), Case("DEDUCT ", "DEDUCT "),
            Case("DEDICATED ", "DEDICATED "), Case("DUDE ", "DUDE "), Case("DADA ", "DADA "),
            Case("DEAD ", "DEAD "), Case("DIEDLDD ", "DIEDLDD "),
            Case("DID ", "ĐI "), Case("DINHD ", "ĐINH "), Case("DDIE ", "ĐIE "),
        ])
    func distantD(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "prices, and digits in an abbreviation",
        arguments: [
            Case("50.000dd ", "50.000đ "), Case("5000dd,", "5000đ,"), Case("10dd/kg ", "10đ/kg "),
            Case("100.000VNDD ", "100.000VNĐ "), Case("3dd⏎", "3đ\n"),
            Case("NDD100 ", "NĐ100 "), Case("SDDT1 ", "SĐT1 "), Case("HDD1:", "HĐ1:"),
            Case("K66DDT ", "K66ĐT "), Case("19DDH ", "19ĐH "), Case("DDDR4 ", "DDR4 "),
            Case("DD1 ", "DD1 "), Case("DD5.1 ", "DD5.1 "), Case("3DD5 ", "3DD5 "),
            Case("12 ", "12 "), Case("20dda ", "20dda "),
        ])
    func digits(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "D26: a third d gives the letters back, for the English names",
        arguments: [
            Case("HDDD ", "HDD "), Case("DDDR ", "DDR "), Case("DDDT ", "DDT "),
            Case("TDDD ", "TDD "), Case("hddd ", "hdd "), Case("HDDDT ", "HDDT "),
            Case("HDDLDDD ", "HĐLDD "), Case("hdddtemp ", "hddtemp "), Case("CDDDA ", "CDDA "),
        ])
    func doubled(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "D26: more d's go through dđ, đđ, đd and ddd",
        arguments: [
            Case("GDDDDT ", "GDĐT "), Case("TGDDDD ", "TGDĐ "), Case("qsdddd ", "qsdđ "),
            Case("DDTDDDD ", "ĐTDĐ "), Case("DDDD: ", "DĐ: "),
            Case("LDDDDD ", "LĐĐ "), Case("DDKDDDDD ", "ĐKĐĐ "), Case("GDDDDDH ", "GĐĐH "),
            Case("VPDDDDDD ", "VPĐD "), Case("LDDDDDDD ", "LDDD "), Case("LDDDDDDDD ", "LDDĐ "),
            Case("DDDDDDD ", "DDD "),
            Case("dddd ", "ddd "), Case("ddddd ", "dddd "),  // a day in Excel: a lone d locks
        ])
    func moreStrokes(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "a d not right after a d is a letter",
        arguments: [
            Case("DHD ", "DHD "), Case("HDTD ", "HDTD "), Case("DDHD ", "ĐHD "),
            Case("HD1D ", "HD1D "),
        ])
    func apart(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "⌫ drops the last letter with its keys (D32)",
        arguments: [
            Case("SDDT⌫", "SĐ"), Case("SDDT⌫ ", "SĐ "), Case("SDDT⌫⌫ ", "S "),
            Case("SDDT⌫⌫T ", "ST "), Case("SDT⌫DT ", "SĐT "), Case("SDDT⌫⌫DDT ", "SĐT "),
            Case("DDHq⌫ ", "ĐH "), Case("HDDq⌫ ", "HĐ "), Case("HDDa⌫ ", "HĐ "),
            Case("HDDD⌫ ", "HD "), Case("HDDD⌫D ", "HĐ "), Case("HDDLDD⌫ ", "HĐL "),
            Case("TGDDDD⌫ ", "TGD "), Case("LDDDDD⌫ ", "LĐ "), Case("VPDDDDDD⌫ ", "VPĐ "),
            Case("ATLDD⌫ ", "ATL "), Case("ATLDDq⌫ ", "ATLĐ "), Case("HDDBA⌫ ", "HĐB "),
            Case("NDD10⌫ ", "NĐ1 "), Case("DDH⌫ ", "Đ "), Case("DDH⌫1 ", "DD1 "),
            Case("dedr⌫k ", "đk "), Case("deeds⌫s ", "đs "), Case("500dd⌫0dd ", "5000đ "),
        ])
    func backspace(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test(
        "VNI: 9 right after a d",
        arguments: [
            Case("SD9T ", "SĐT "), Case("HD9 ", "HĐ "), Case("D9H ", "ĐH "),
            Case("HD9LD9 ", "HĐLĐ "), Case("GDD9T ", "GDĐT "), Case("LD9D9 ", "LĐĐ "),
            Case("VPD9D ", "VPĐD "), Case("ATLD9 ", "ATLĐ "), Case("HD9BA ", "HĐBA "),
            Case("ND9100 ", "NĐ100 "), Case("50.000d9 ", "50.000đ "), Case("HD99 ", "HD9 "),
            Case("HD998 ", "HD98 "), Case("HD9T⌫ ", "HĐ "), Case("SDDT ", "SDDT "),
            Case("DH9 ", "DH9 "), Case("LED9 ", "LED9 "),
            Case("D90 ", "D90 "), Case("D96,", "D96,"),  // subjects of the entrance exam
        ])
    func vni(_ c: Case) { expectTyped(c.keys, c.expected, EngineOptions(inputMethod: .vni)) }

    @Test(
        "D21: a consonant shortcut only where it gives a syllable",
        arguments: [
            Case("SDDT ", "SĐT "), Case("DDH ", "ĐH "), Case("DDK ", "ĐK "), Case("FDD ", "FĐ "),
            Case("FDDD ", "FDD "), Case("JDD ", "JĐ "), Case("fan ", "phan "),
            Case("DDAG ", "ĐANG "), Case("DDAK ", "ĐAK "),
        ])
    func withConsonantShortcuts(_ c: Case) {
        expectTyped(c.keys, c.expected, EngineOptions(advanced: .consonantShortcuts))
    }

    @Test("D22: with z f w j allowed as initials")
    func withInitialsAllowed() {
        expectTyped("DDZ ", "ĐZ ", EngineOptions(advanced: .allowZFWJ))
        expectTyped("FDD ", "FĐ ", EngineOptions(advanced: .allowZFWJ))
    }

    @Test(
        "D33: longer than a syllable, it keeps the đ it has",
        arguments: [
            Case("DDHBKTPHCM ", "ĐHBKTPHCM "), Case("CSDDTTPMT ", "CSĐTTPMT "),
            Case("UBDDKCGVN ", "UBĐKCGVN "), Case("TDDDDKXDDDDSVH ", "TDĐKXDĐSVH "),
            Case("SDDT0903123456 ", "SĐT0903123456 "), Case("STRENGTHS ", "STRENGTHS "),
        ])
    func long(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test("D20: goes on from a word the app shows")
    func fromAppText() {
        let cases = [
            ("SĐ", "T", "SĐT"), ("HD", "D", "HĐ"), ("HĐ", "D", "HDD"), ("000d", "d", "000đ"),
            ("ATLD", "D", "ATLĐ"),
        ]
        for (shown, key, expected) in cases {
            var engine = VietEngine()
            let seeded = engine.seed(displayed: shown.unicodeScalars)
            #expect(seeded)
            _ = engine.handle(Unicode.Scalar(key)!)
            #expect(String(String.UnicodeScalarView(engine.shown)) == expected)
            let end = engine.endWord()
            #expect(end == .passThrough)
        }
    }

    /// Of official documents: the kinds of document, ministries, land, labour, the Party and unions.
    static let officialAbbreviations =
        ("QĐ NĐ-CP QĐ-TTg QĐ-UBND NQ-HĐND TT-BGDĐT TT-BLĐTBXH TT-BKHĐT NĐ-HĐBT QyĐ ĐA HĐ "
        + "CĐ HĐND ĐBQH ĐBHĐND LĐTBXH BLĐTBXH SLĐTBXH GDĐT SGDĐT KHĐT SKHĐT BCĐ BCĐTW "
        + "BCĐQG BĐBP CSĐT CTTĐT TTĐT ĐKKD GCNĐKKD GPLĐ HĐLĐ LĐLĐVN TLĐLĐVN HĐXX HĐTĐKT "
        + "TĐKT CSTĐ LĐTT HCLĐ KTTĐ ĐBSCL ĐBSH ĐVHC ĐTM ĐCSVN ĐCS ĐTNCSHCM ĐVTN QSDĐ "
        + "GCNQSDĐ SDĐ LĐĐ QLĐĐ TCQLĐĐ ĐKĐĐ VPĐKĐĐ TTPTQĐ VPĐD ATLĐ ATVSLĐ ĐU BTVĐU BCHĐU "
        + "ĐUCA ĐUQSTW UBĐKCGVN ANĐT ANTĐ ATNĐ AHLĐ NLĐO HĐBA TDĐKXDĐSVH CĐCS TĐC ĐTXD "
        + "ĐTPT NSĐP CQĐP ĐHQGHN ĐHQG-HCM BHTNLĐ TNLĐ TNLĐ-BNN BVĐK NLĐ NSDLĐ")
        .split(separator: " ").map(String.init)

    @Test(
        "the abbreviations of official documents, each đ typed as dd and a d or đ next to it as D26 says"
    )
    func official() {
        for text in Self.officialAbbreviations {
            var keys = ""
            var run = ""
            for letter in text + "." {
                if letter == "D" || letter == "Đ" {
                    run.append(letter == "D" ? "d" : "đ")
                    continue
                }
                if !run.isEmpty {
                    let presses = (1...6).first { Self.strokes($0) == run }
                    #expect(presses != nil, "\(text)")
                    keys += String(repeating: "D", count: presses ?? 0)
                }
                run = ""
                if letter != "." { keys.append(letter) }
            }
            expectTyped(keys + " ", text + " ")
            expectTyped(keys + "/", text + "/")
        }
        #expect(Self.officialAbbreviations.count == 90)
    }

    // MARK: - Every short sequence

    /// What a run of n d's gives (D26), by its length.
    static func strokes(_ n: Int) -> String {
        let pairs = ["d", "đ", "dd", "dđ", "đđ", "đd"]
        if n <= pairs.count { return pairs[n - 1] }
        let letters = (n - 1) / 2
        return String(repeating: "d", count: letters - 1) + (n.isMultiple(of: 2) ? "đ" : "d")
    }

    /// Against the rule said another way: each run of d's by its length alone, but for a word that
    /// starts with three small d's, which gives one back and takes the rest as typed.
    @Test("Telex: every sequence of d, l and 1, and with ⌫ after it", arguments: [false, true])
    func everyTelexSequence(inCapitals: Bool) {
        let checked = checkSequences(
            of: ["d", "l", "1"], upTo: 8, strokeKeys: "dd", inCapitals: inCapitals
        ) { keys in
            if !inCapitals, keys.hasPrefix("ddd") { return String(keys.dropFirst()) }
            var text = ""
            var run = 0
            for key in keys + "." {
                if key == "d" {
                    run += 1
                    continue
                }
                if run > 0 { text += Self.strokes(run) }
                run = 0
                if key != "." { text.append(key) }
            }
            return text
        }
        #expect(checked == 19_680)
    }

    @Test("VNI: every sequence of d, l, 1 and 9, and with ⌫ after it", arguments: [false, true])
    func everyVNISequence(inCapitals: Bool) {
        let checked = checkSequences(
            of: ["d", "l", "1", "9"], upTo: 6, strokeKeys: "d9", inCapitals: inCapitals,
            EngineOptions(inputMethod: .vni)
        ) { keys in
            if !inCapitals, keys.hasPrefix("d99") { return "d9" + keys.dropFirst(3) }
            var text = ""
            for key in keys {
                switch (key, text.last) {
                case ("9", "d"): text = text.dropLast() + "đ"
                case ("9", "đ"): text = text.dropLast() + "d9"
                default: text.append(key)
                }
            }
            return text
        }
        #expect(checked == 10_920)
    }

    /// Types every sequence of `letters`, with a space or ⌫ and a space after it, and expects the
    /// text `shown` gives, or its keys when it is a lone đ with digits after it. The number typed.
    private func checkSequences(
        of letters: [String], upTo length: Int, strokeKeys: String, inCapitals: Bool,
        _ options: EngineOptions = EngineOptions(), shown: (String) -> String
    ) -> Int {
        func kept(_ text: String) -> String {
            let letters = text.filter { !$0.isNumber }
            return letters == "đ" && text.last != "đ"
                ? text.replacingOccurrences(of: "đ", with: strokeKeys) : text
        }
        func cased(_ text: String) -> String { inCapitals ? text.uppercased() : text }
        var typed = 0
        var sequences = [""]
        for _ in 1...length {
            sequences = sequences.flatMap { start in letters.map { start + $0 } }
            for keys in sequences {
                let text = shown(keys)
                expectTyped(cased(keys) + " ", cased(kept(text)) + " ", options)
                expectTyped(
                    cased(keys) + "⌫ ", cased(kept(String(text.dropLast()))) + " ", options)
                typed += 2
            }
        }
        return typed
    }
}
