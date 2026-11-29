// English strings. Same keys and order as vi.ts. The artboards are drawn in Vietnamese only
// (docs/canvas/src/Landing*.dc.html); each string here says what its vi.ts string says.

import type { Messages } from "#i18n/vi";

export const en = {
  head: {
    title: "Dấu – Vietnamese input method for macOS",
    description:
      "Dấu changes letters right where you type: no underline, no fake Delete keys. Telex or VNI, as you’re used to. Free and open source.",
    ogLocale: "en_US",
    ogImage: "/og-image-en.png",
    ogImageAlt: "Dấu – Vietnamese input method for macOS",
    ogImageHeadline: "Vietnamese input method for macOS",
    ogImageTagline: "Open source · Free · In-app updates",
  },
  nav: {
    label: "Main",
    features: "Features",
    typingTable: "Key Chart",
    faq: "FAQ",
    github: "GitHub",
    otherLanguage: "Tiếng Việt",
    download: "Download",
  },
  copyLink: {
    label: "Copy Link",
    copied: "Link copied",
    macOnly: "Dấu runs only on Mac. Open this page on your Mac to download it.",
  },
  hero: {
    eyebrow: "Vietnamese input method for macOS",
    eyebrowSuffix: " · Open source",
    title: "Vietnamese typing that feels native to your Mac.",
    subtitle:
      "Dấu changes letters right where you type: no underline, no fake Delete keys. Telex or VNI, as you’re used to.",
    download: "Download",
    source: "View Source Code",
    requirements:
      "Free · macOS 14 or later, tested on macOS 27 (Apple silicon) and macOS 15 (Intel)",
    windowTitle: "Notes",
    lastKey: "Last key",
    illustration:
      "Illustration: typing {keys1} gives {text1} (I love Vietnamese), then typing {keys2} gives {text2} (peace)",
  },
  why: {
    eyebrow: "Why Dấu",
    title: "Three ways to type Vietnamese.",
    lead: "Given the same four keys, h, o, a, f, three kinds of input methods put text into an app in three ways. The pictures only show how each works. Dấu measures only itself, so only its column has a busy-Mac number.",
    builtInTitle: "Built-in macOS input: underline",
    builtInCaption:
      "The input method underlines the word you’re typing until you press Space, then commits it to the app.",
    simulatedTitle: "Simulated keys: delete and retype",
    simulatedFakeDelete: "fake ⌫",
    simulatedRetype: "retype",
    simulatedCaption:
      "The input method blocks f, sends fake ⌫ keys to erase the old letters, then fake-types the new ones. The app receives both the deletes and the retyped keys.",
    dauTitle: "Dấu: replaces in place",
    dauCaption:
      "Dấu replaces just the letters that change, in one step. No fake keys, and no underline by default.",
    busyEyebrow: "Dấu on a busy Mac",
    busyValue: "under {ms} ms",
    busyPlaceholder: "[Heavy-load test result]",
    busyText:
      "is how long Dấu takes to handle 99% of the keys that change text while the Mac is under heavy load. A 60 Hz screen redraws every 16.7 ms. Text came out right in every run in {apps}.",
    busyConditions:
      "Measured {date} on an {machine}, using the build made for measuring ({build}). A build slower than {limit} ms is not released.",
    verifiedTitle: "Tested and typing correctly in {count} apps (macOS {macOS})",
  },
  features: {
    eyebrow: "Features",
    title: "Smart where it matters. Quiet everywhere else.",
    foreignTitle: "Keeps foreign words",
    foreignText:
      "Type “windows” or “Sunrise”, press Space, and it stays as typed. A word that’s also Vietnamese stays Vietnamese; press the mark key twice to keep your letters.",
    addMarksContext: "Hẹn gặp ở ",
    addMarksTitle: "Add marks to typed words",
    addMarksText:
      "Forgot a mark? Put the cursor right after the word and type a mark key, no retyping. Doesn’t work in apps with underline turned on.",
    perAppInPlace: "In place",
    perAppUnderline: "Underline",
    perAppSuggested: "Suggested",
    perAppSwitch: "Underline while typing in {app}",
    perAppTitle: "Underline when needed",
    perAppText:
      "By default, Dấu replaces letters in place, without underline. If an app garbles text when you type fast, turn on underline just for that app.",
    menuClock: "Thu 9:41",
    menuDau: "Dấu – Vietnamese",
    menuUS: "U.S.",
    menuSettings: "Dấu Settings…",
    macOSTitle: "Feels like part of macOS",
    macOSText:
      "You switch between Vietnamese and English with the system shortcut. The input source indicator appears right under the cursor. The settings window looks like System Settings. The menu bar shows only the macOS input source icon.",
  },
  typingTable: {
    eyebrow: "Key Chart",
    title: "Telex and VNI at a glance.",
    lead: "Type a mark key anywhere in the word. Press a mark key twice to remove the mark and keep the letter you typed.",
    caption: "Telex and VNI keys",
    result: "Result",
    name: "Name",
    telex: "Telex",
    vni: "VNI",
    rows: {
      sac: "Acute (sắc)",
      huyen: "Grave (huyền)",
      hoi: "Hook (hỏi)",
      nga: "Tilde (ngã)",
      nang: "Dot below (nặng)",
      circumflex: "Circumflex",
      breve: "Breve",
      horn: "Horn",
      wAlone: "Letter ư (Telex only)",
      dStroke: "Letter đ",
      removeMark: "Remove tone mark",
    },
    vniTitle: "VNI: digits are marks",
    vniCaption: "6 adds the circumflex, 5 the dot below.",
    doubleTitle: "Type twice to keep the digit",
    doubleCaption: "Type a digit twice to remove the mark and keep the digit.",
    standaloneTitle: "Standalone numbers",
    standaloneCaption: "Digits typed before any letter stay as they are.",
  },
  privacy: {
    eyebrow: "Privacy",
    title: "What you type stays on your Mac",
    lead: "Dấu never sends what you type anywhere. macOS fully blocks internet access for the Dấu input method.",
    inputMethodTitle: "The Dấu input method",
    inputMethodSubtitle: "runs whenever you type",
    inputMethodNetwork:
      "macOS blocks the input method from the internet, so it cannot send what you type anywhere.",
    inputMethodSandbox: "The input method runs in a macOS sandbox.",
    inputMethodLog:
      "The downloadable build keeps no record of what you type, in which app, or when.",
    link: "The two parts share only settings, such as Telex or VNI, never what you type",
    appTitle: "The Dấu app",
    appSubtitle: "the settings window",
    appNetwork:
      "Goes online only to check for and download updates. The list of compatible apps comes with the install and is never downloaded separately.",
    appReports:
      "Report a Problem opens a prefilled GitHub page. You review it and send it yourself.",
    appTelemetry: "Dấu collects no usage data.",
    sourceLead: "Open source.",
    sourceText:
      " Anyone can read all of the code on GitHub (GPLv3 license) and build it themselves.",
    countsLead: "This site only counts page views.",
    countsText:
      " No cookies, nothing that identifies you. The counts are kept at Vercel, which hosts the site.",
  },
  measured: {
    eyebrow: "Measured",
    title: "Numbers, not promises.",
    lead: "Engine tests run on every commit. Before each release, Dấu also runs a typing test under heavy load in Safari, Chrome, and VS Code. Every number below lists how it was measured.",
    appCountText: "apps tested, including where Dấu still types wrong.",
    appCountLink: "See the compatibility list",
    otherLabel: "Other measurements",
    casesPlaceholder: "[case count]",
    casesText: "engine test cases, rerun on every commit.",
    casesNote: "Telex, VNI, and Simple Telex.",
    p99Text:
      "is the p99 time to handle a key that replaces text, under heavy load. Limit: {limit} ms.",
    p99Note: "{build} build, 20 keys/s, {machine}, {date}.",
    gate: "A build over the limit here or for memory isn’t released.",
    rssText: "is input method memory under heavy load. Limit: {limit} MB.",
    rssNote: "Heavy-load test, {build} build, {machine}, {date}.",
    machine: "{chip} Mac, macOS {macOS}",
  },
  faq: {
    eyebrow: "FAQ",
    title: "Common questions",
    free: {
      q: "Is Dấu free?",
      a: "Yes. It’s completely free and open source under the GPLv3 license. There’s no paid version and no ads.",
    },
    data: {
      q: "Does Dấu collect what I type?",
      a: "No. The input method can’t access the network, so it can’t send anything out. Dấu sends no usage data; you send problem reports yourself.",
    },
    permissions: {
      q: "Does it need permissions?",
      a: "No Accessibility access needed. The first time you turn Dấu on, macOS may ask “Allow “Dấu” to enable “Dấu”?”, since an input method receives every key you type. Click Allow.",
    },
    builtIn: {
      q: "How does it differ from the built-in Vietnamese input?",
      aBefore:
        "The built-in one underlines the word you’re typing; Dấu changes letters in place, as shown in ",
      aLink: "Three ways to type Vietnamese",
      aAfter: ".",
      verified: "Tested and typing correctly in {count} apps (macOS {macOS}): {apps}.",
    },
    switching: {
      q: "I use another input method. How do I switch?",
      a: "When you first open Dấu, if another input method is running and intercepting your keys, Dấu detects it and shows how to turn it off, because that input method handles keys before Dấu and the text comes out wrong. One that is installed but not running is fine.",
    },
    skipped: {
      q: "Why no macros, auto-capitalization, or encoding conversion?",
      intro:
        "Dấu deliberately skips what macOS already does and what makes an input method more complex. If you used these elsewhere:",
      items: [
        { term: "Macros:", text: "use Text Replacements… in System Settings › Keyboard." },
        {
          term: "Auto-capitalization:",
          text: "turn on Capitalize words automatically in macOS.",
        },
        {
          term: "Switching Vietnamese/English per app:",
          text: "turn on Automatically switch to a document’s input source, and each window remembers its own input source.",
        },
        { term: "Legacy encodings, converters:", text: "Dấu outputs standard Unicode only." },
        {
          term: "Custom switch key, custom icon, switch sounds:",
          text: "Dấu uses the macOS input source shortcut and icon.",
        },
        { term: "Typing statistics:", text: "Dấu doesn’t record what you type." },
      ],
    },
    vni: {
      q: "In VNI, why do digits turn into marks?",
      a: "In VNI, a digit typed right after a Vietnamese syllable is a mark key: {markKeys} gives {mark}. To keep the digit, type it twice: {digitKeys} gives {digit}. Standalone numbers, like {standalone}, stay as they are.",
    },
    cannotChoose: {
      q: "An app won’t let you choose Dấu?",
      a: "That app may still have an old list of input sources from before Dấu was installed. Choose Apple menu › Log Out, then log back in once. When apps open again, each one reads the list again. Just quitting and reopening the app isn’t enough.",
    },
    uninstall: {
      q: "How do I uninstall Dấu?",
      a: "Open Dấu, go to Updates & Support, then click Uninstall… Dấu opens the Input Sources list in System Settings for you: select “Dấu – Vietnamese” and click “–”. Once Dấu is off the list, Dấu moves the input method to the Trash, then moves the app itself to the Trash and quits. If you don’t click “–”, nothing is removed.",
    },
  },
  download: {
    name: "Dấu {version}",
    versionPlaceholder: "[version]",
    datePlaceholder: "[release date]",
    sizePlaceholder: "[size]",
    sizeValue: "{size} MB",
    requirements: "macOS 14 or later, tested on macOS 27 (Apple silicon) and macOS 15 (Intel)",
    betaFirst:
      "First beta ({version} beta {beta}). When you open Dấu and a new build is out, Dấu tells you and asks before installing it. The Stable channel comes later.",
    beta: "Beta ({version} beta {beta}). When you open Dấu and a new build is out, Dấu tells you and asks before installing it. The Stable channel comes later.",
    dmg: "Download (.dmg)",
    history: "Version History",
    homebrewTitle: "Or install with Homebrew",
    homebrewCopy: "Copy",
    homebrewCopyLabel: "Copy Homebrew command",
    homebrewCopied: "Homebrew command copied",
    checksumLabel: "SHA-256",
    checksumPlaceholder: "[checksum]",
    verifiableTitle: "A download you can verify",
    verifiableText:
      "GitHub Actions builds this automatically from the public source. This build is signed with a free Apple Developer account and is not notarized by Apple. Sparkle in Dấu verifies the EdDSA signature of every update. Compare the SHA-256 above with the file you downloaded.",
    firstOpenTitle: "Opening Dấu the first time",
    firstOpenIntro:
      "This build is signed with a free Apple Developer account and is not notarized by Apple, so macOS Gatekeeper blocks it the first time you open it. To allow it once:",
    firstOpenSteps: [
      "Open Dấu from Applications. macOS shows “Dấu” Not Opened: click **Done**.",
      "Open **System Settings › Privacy & Security**. Under **Security**, next to the line “Dấu” was blocked to protect your Mac, click **Open Anyway**.",
      "In **Open “Dấu”?**, click **Open Anyway**, then confirm with Touch ID or an administrator’s name and password.",
    ],
    firstOpenHomebrew:
      "Installing with Homebrew gives you this same build, so the same three steps apply the first time you open it.",
    otherDeviceBefore: "On an iPhone or a Windows PC? Dấu runs only on Mac. ",
    otherDeviceLink: "Copy the link",
    otherDeviceAfter: " to open it on your Mac.",
  },
  contribute: {
    eyebrow: "Contribute",
    title: "Help make Dấu better.",
    lead: "Dấu is open source, made by one person, and completely free. If Dấu helps you, you can pitch in however suits you. None of it is required.",
    handTitle: "Lend a hand",
    reportTitle: "Report a problem",
    reportText:
      "Wrong letters in an app, or a word Dấu got wrong? Open Dấu › Updates & Support › Report a Problem… Each report makes Dấu more accurate for everyone.",
    betaTitle: "Try the beta",
    betaText:
      "Choose the Beta channel in Updates & Support to get new builds sooner and report what you find.",
    codeTitle: "Contribute code",
    codeText:
      "Dấu’s source code is on GitHub under the GPLv3 license. You can read it, give feedback, and send changes.",
    shareTitle: "Tell people you know",
    shareText: "Share this page with friends and colleagues, or star Dấu on GitHub.",
    donateEyebrow: "Donate",
    donateTitle: "Say thanks to the person who makes Dấu",
    donateText:
      "Dấu is completely free whether you donate or not: no paid version, no locked features, no ads. If Dấu makes typing Vietnamese easier for you, you can send a thank-you. The money goes straight to the person who makes Dấu, as thanks for the work; part of it pays Dấu’s costs.",
    donateFree: "Send as much as you like, or nothing at all.",
    goalLabel: "First goal",
    goalRaising: "Raising funds",
    goalFunded: "Fully funded, registered on ",
    goalTitle: "Apple Developer account (99 USD a year)",
    goalText:
      "With this account, Dấu is signed with a Developer ID and notarized by Apple. Everyone who downloads it can open it right away, without the Gatekeeper steps in the Download section.",
    goalNote:
      "This page shows only the status, never amounts. Money already spent is listed at the end of this section.",
    abroadLabel: "From outside Vietnam",
    sponsorsButton: "Support the maker of Dấu on GitHub Sponsors",
    sponsorsNote:
      "GitHub Sponsors accepts international cards or PayPal. The money also goes to the person who makes Dấu.",
    vietQRTitle: "Bank transfer in Vietnam with VietQR",
    vietQRIntro:
      "Pick the amount you’d like to send and the QR code will already hold it. Scan it with a Vietnamese banking app and you’re done.",
    amountLegend: "Amount",
    amountLabel: "Or type another amount (₫)",
    amountPlaceholder: "e.g. 75,000",
    amountHint:
      "Send as much as you like. If you pick nothing, type the amount in your banking app.",
    nameLabel: "Name to show in the thank-you (optional)",
    namePlaceholder: "e.g. Nguyễn An",
    nameHint:
      "This site writes the name into the transfer message without accents, because banks accept only plain letters. Leave it empty and Dấu won’t name you.",
    vietQRAlt: "VietQR code for the bank transfer",
    vietQRDownload: "Download QR code",
    vietQRSave: "Save QR as image",
    vietQRSaveHint:
      "After saving: open your banking app, choose to scan a QR code, then pick the image you just saved.",
    seasonChristmas:
      "Wishing you a peaceful Christmas. Here’s to typing Vietnamese with every mark in place.",
    seasonNewYear: "Happy New Year! A new year of typing Vietnamese with every mark in place.",
    seasonTet: "Happy Tết! May your Vietnamese this spring come with every mark in place.",
    vietQRRecipient: "Recipient",
    vietQRBank: "Bank",
    vietQRAmount: "Amount",
    vietQRAmountNone: "Type it in your banking app",
    vietQRMemo: "Transfer message",
    vietQRMemoNone: "Empty",
    vietQRFoot:
      "Your browser makes the code on your device. The amount and name you type are sent nowhere.",
    thanksTitle: "Thank you",
    thanksText: "Thank you to everyone who has supported and helped make Dấu.",
    supportersLabel: "Supporters",
    invite:
      "Want to see your name here? Put it in the transfer message, or sponsor publicly on GitHub Sponsors.",
    consent:
      "Dấu lists your name only if you agree. Sponsoring publicly on GitHub Sponsors counts as agreeing. For a VietQR transfer, put the name you want shown in the transfer message; Dấu never shows the name on the account that sent the money. Dấu shows no amounts and no rankings.",
    expensesTitle: "What donations have paid for",
    expensesText: "This lists only money actually spent.",
    expensesDate: "Date",
    expensesItem: "Expense",
    expensesAmount: "Amount",
    expensesEmpty: "No expenses yet.",
  },
  footer: {
    tagline: "Vietnamese input method for macOS. Open source, GPLv3.",
    label: "Footer links",
    source: "Source Code",
    issues: "Report a Problem",
    history: "Version History",
    uninstall: "Uninstall Guide",
    donate: "Donate",
  },
  notFound: {
    title: "Page not found",
    text: "There’s no page at this address.",
    home: "Go to the Dấu home page",
  },
} satisfies Messages;
