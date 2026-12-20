// Tells whether the text an app holds differs from the expected text only where macOS itself
// changed words after the input method typed them: the system's automatic spelling correction
// and capitalization at a sentence start (Compatibility.md 6.1). Called by typing/run.sh when a
// cell's text is not the expected one, and checked by scripts/tests/system-correction-tests.sh.
//
// Usage: system-correction EXPECT GOT
//        system-correction --languages     prints the spelling languages it checks, one a line
//        system-correction --misspelled TEXT
//                                          prints each word macOS marks in TEXT and its first
//                                          guess in each language, one word a line
//
// Both texts are cut into words at white space; the white space between them must be the same.
// A word that differs is a system change when, in EXPECT:
//   - it starts a sentence (first word, after . ! ? or a line break) and GOT is the same word
//     with its first letter in upper case;
//   - NSSpellChecker's correction for it, in the text's dominant orthography, one of the user's
//     spelling languages, Vietnamese or English, is GOT's word;
//   - NSSpellChecker marks it misspelled and the first guess in one of those languages is GOT's
//     word ("coffee" in a Vietnamese sentence, first English guess "Coffee").
// A correct word that macOS would leave alone has no correction and is not marked, so its guesses
// (other real words) never count: a word the input method got wrong stays wrong.
//
// Output: one line per changed word, `EXPECTED → GOT: <why>` in Vietnamese; for a word that is
// not a system change, `EXPECTED → GOT: không phải macOS sửa`.
// Exit status: 0 every difference is a system change (at least one); 1 some difference is not,
// or the texts are equal; 2 wrong arguments.
import AppKit

struct Word {
    let text: String
    let range: NSRange
    let spaceBefore: String
}

func words(_ text: String) -> [Word] {
    let ns = text as NSString
    var result: [Word] = []
    var space = ""
    var start: Int?
    for i in 0...ns.length {
        let isSpace =
            i == ns.length
            || CharacterSet.whitespacesAndNewlines.contains(
                UnicodeScalar(ns.character(at: i)) ?? " ")
        if isSpace {
            if let s = start {
                let range = NSRange(location: s, length: i - s)
                result.append(
                    Word(text: ns.substring(with: range), range: range, spaceBefore: space))
                space = ""
                start = nil
            }
            if i < ns.length { space += ns.substring(with: NSRange(location: i, length: 1)) }
        } else if start == nil {
            start = i
        }
    }
    return result
}

/// The letters of a word without the punctuation around it, and where they sit in the text.
func core(_ word: Word, in text: String) -> (String, NSRange) {
    let ns = text as NSString
    var lo = word.range.location
    var hi = word.range.location + word.range.length
    let punctuation = CharacterSet.punctuationCharacters.union(.symbols)
    while lo < hi, let u = UnicodeScalar(ns.character(at: lo)), punctuation.contains(u) { lo += 1 }
    while hi > lo, let u = UnicodeScalar(ns.character(at: hi - 1)), punctuation.contains(u) {
        hi -= 1
    }
    let range = NSRange(location: lo, length: hi - lo)
    return (ns.substring(with: range), range)
}

func startsSentence(_ index: Int, _ all: [Word]) -> Bool {
    if index == 0 || all[index].spaceBefore.contains(where: \.isNewline) { return true }
    guard let last = all[index - 1].text.last else { return false }
    return ".!?".contains(last)
}

func capitalizedFirst(_ s: String) -> String {
    guard let first = s.first else { return s }
    return first.uppercased() + s.dropFirst()
}

let checker = NSSpellChecker.shared
var languages: [String] = []

func addLanguages(_ candidates: [String]) {
    for language in candidates
    where !languages.contains(language)
        && checker.availableLanguages.contains(language)
    {
        languages.append(language)
    }
}

let args = CommandLine.arguments
if args.count == 2, args[1] == "--languages" {
    addLanguages(checker.userPreferredLanguages + ["vi", "en"])
    for language in languages { print(language) }
    exit(0)
}
if args.count == 3, args[1] == "--misspelled" {
    let text = args[2]
    let tag = NSSpellChecker.uniqueSpellDocumentTag()
    var orthography: NSOrthography?
    var count = 0
    let marked = checker.check(
        text, range: NSRange(location: 0, length: (text as NSString).length),
        types: NSTextCheckingResult.CheckingType.spelling.rawValue, options: nil,
        inSpellDocumentWithTag: tag, orthography: &orthography, wordCount: &count)
    addLanguages(
        [orthography?.dominantLanguage].compactMap { $0 } + checker.userPreferredLanguages + [
            "vi", "en",
        ])
    for result in marked {
        let guesses = languages.compactMap { language in
            checker.guesses(
                forWordRange: result.range, in: text, language: language,
                inSpellDocumentWithTag: tag)?.first.map { "\(language):\($0)" }
        }
        print(
            "\((text as NSString).substring(with: result.range))\t\(guesses.joined(separator: " "))"
        )
    }
    exit(0)
}
guard args.count == 3 else {
    FileHandle.standardError.write("Cách gọi: system-correction EXPECT GOT\n".data(using: .utf8)!)
    exit(2)
}
let expect = args[1]
let got = args[2]
let expectWords = words(expect)
let gotWords = words(got)
guard expect != got, expectWords.count == gotWords.count,
    zip(expectWords, gotWords).allSatisfy({ $0.spaceBefore == $1.spaceBefore })
else { exit(1) }

let tag = NSSpellChecker.uniqueSpellDocumentTag()
var orthography: NSOrthography?
var wordCount = 0
let misspelled = checker.check(
    expect, range: NSRange(location: 0, length: (expect as NSString).length),
    types: NSTextCheckingResult.CheckingType.spelling.rawValue, options: nil,
    inSpellDocumentWithTag: tag, orthography: &orthography, wordCount: &wordCount
).map(\.range)
addLanguages(
    [orthography?.dominantLanguage].compactMap { $0 } + checker.userPreferredLanguages + [
        "vi", "en",
    ])

func systemChange(_ index: Int) -> String? {
    let (expected, range) = core(expectWords[index], in: expect)
    let (changed, _) = core(gotWords[index], in: got)
    guard
        expectWords[index].text.replacingOccurrences(of: expected, with: changed)
            == gotWords[index].text
    else { return nil }
    if startsSentence(index, expectWords), changed == capitalizedFirst(expected) {
        return "viết hoa đầu câu"
    }
    let marked = misspelled.contains { NSIntersectionRange($0, range).length > 0 }
    for language in languages {
        if checker.correction(
            forWordRange: range, in: expect, language: language,
            inSpellDocumentWithTag: tag) == changed
        {
            return "sửa chính tả tự động (\(language))"
        }
        if marked,
            checker.guesses(
                forWordRange: range, in: expect, language: language,
                inSpellDocumentWithTag: tag)?.first == changed
        {
            return "từ bị đánh dấu sai chính tả, gợi ý đầu (\(language))"
        }
    }
    return nil
}

var allSystem = true
for i in expectWords.indices where expectWords[i].text != gotWords[i].text {
    let why = systemChange(i)
    if why == nil { allSystem = false }
    print("\(expectWords[i].text) → \(gotWords[i].text): \(why ?? "không phải macOS sửa")")
}
checker.closeSpellDocument(withTag: tag)
exit(allSystem ? 0 : 1)
