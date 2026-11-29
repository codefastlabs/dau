// English strings. Same keys and order as vi.ts. The artboards are drawn in Vietnamese only
// (docs/canvas/src/Landing*.dc.html); each string here says what its vi.ts string says.

import type { Messages } from "#i18n/vi";

export const en = {
  head: {
    title: "Dấu – Vietnamese input method for macOS",
    description:
      "Type, and every mark falls into place. Dấu places each mark right in the word you just typed: no underline waiting to commit, no deleting and retyping. Free and open source.",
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
    title: "Type, and every mark falls into place",
    subtitle:
      "No underline waiting to commit, no deleting and retyping. Dấu places each mark right in the word you just typed, as quietly as your Mac’s own keyboard. Telex or VNI, type the way your hands already know.",
    download: "Download",
    source: "View Source Code",
    requirements:
      "Free · For For macOS 14 or later. Tested on macOS 27 (Apple silicon) and macOS 15 (Intel).",
    windowTitle: "Notes",
    lastKey: "Last key",
    illustration:
      "Illustration: typing {keys1} gives {text1} (I love Vietnamese), then typing {keys2} gives {text2} (peace)",
  },
  why: {
    eyebrow: "Why Dấu",
    title: "One word, “hoà”, three ways to type it",
    lead: "Given the same four keys, h, o, a, f, each kind of input method puts text into an app its own way. The pictures only show how each works. Only Dấu’s column has a busy-Mac number, because Dấu measures only itself.",
    builtInTitle: "Built-in macOS input: underline",
    builtInCaption:
      "The word you’re typing sits under an underline until you press Space, and only then goes into the app.",
    simulatedTitle: "Simulated keys: delete and retype",
    simulatedFakeDelete: "fake ⌫",
    simulatedRetype: "retype",
    simulatedCaption:
      "The input method blocks f, sends fake ⌫ keys to erase the old letters, then retypes the new ones. The app has to receive both the deletes and the retyped keys.",
    dauTitle: "Dấu: replaces in place",
    dauCaption:
      "Dấu replaces just the letters that change, in one clean step. No fake keys, no underline by default.",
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
    title: "Attentive when needed, silent when not",
    foreignTitle: "Foreign words keep their shape",
    foreignText:
      "Type “windows” or “Sunrise”, press Space, and it stays exactly as typed. When a word is also Vietnamese, Vietnamese comes first. To keep your letters, press the mark key twice.",
    addMarksContext: "Hẹn gặp ở ",
    addMarksTitle: "Forgot a mark? It’s not too late",
    addMarksText:
      "Put the cursor right after the word and type a mark key, no deleting and retyping. This feature pauses in apps with underline turned on.",
    perAppInPlace: "In place",
    perAppUnderline: "Underline",
    perAppSuggested: "Suggested",
    perAppSwitch: "Underline while typing in {app}",
    perAppTitle: "Underline, only when it’s needed",
    perAppText:
      "By default, Dấu replaces letters in place. If an app garbles text when you type fast, turn on underline just for that app.",
    menuClock: "Thu 9:41",
    menuDau: "Dấu – Vietnamese",
    menuUS: "U.S.",
    menuSettings: "Dấu Settings…",
    macOSTitle: "As if born with macOS",
    macOSText:
      "You switch between Vietnamese and English with the system’s own shortcut. The input source indicator appears right under the cursor. The settings window takes the shape of System Settings. The menu bar adds no icon beyond the macOS input source icon.",
  },
  typingTable: {
    eyebrow: "Key Chart",
    title: "Telex and VNI, all in one table",
    lead: "Type a mark key anywhere in the word. Press it twice and the mark leaves, while your letter stays.",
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
    title: "Your words stay with you",
    lead: "Dấu never sends what you type anywhere. From the start, macOS closes off the input method’s way out to the internet.",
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
    title: "Every claim comes with a measurement",
    lead: "The engine test suite runs again after every commit. Before each release, Dấu also types under heavy load in Safari, Chrome, and VS Code. Every number comes with how it was measured.",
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
      aLink: "One word, “hoà”, three ways to type it",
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
    requirements: "For macOS 14 or later. Tested on macOS 27 (Apple silicon) and macOS 15 (Intel).",
    betaFirst:
      "First beta ({version} beta {beta}). Each time you open Dấu, if a new build is out, Dấu asks you before installing it. The stable release comes later.",
    beta: "Beta ({version} beta {beta}). Each time you open Dấu, if a new build is out, Dấu asks you before installing it. The stable release comes later.",
    dmg: "Download (.dmg)",
    history: "Version History",
    homebrewTitle: "Or install with Homebrew",
    homebrewCopy: "Copy",
    homebrewCopyLabel: "Copy Homebrew command",
    homebrewCopied: "Homebrew command copied",
    checksumLabel: "SHA-256",
    checksumPlaceholder: "[checksum]",
    verifiableTitle: "Transparent from source to installer",
    verifiableText:
      "GitHub Actions builds the installer automatically from the public source code. Every update carries a digital signature that Dấu checks before installing. To be sure your download is intact, compare it with the SHA-256 above.",
    firstOpenTitle: "Opening Dấu the first time",
    firstOpenIntro:
      "Dấu still uses a free Apple Developer account, so it isn’t notarized by Apple. That’s why macOS keeps Dấu at the door the first time you open it. You only need to let it in once, in three steps:",
    firstOpenSteps: [
      "Open Dấu from Applications. macOS shows “Dấu” Not Opened: click **Done**.",
      "Open **System Settings › Privacy & Security**. Under **Security**, next to the line “Dấu” was blocked to protect your Mac, click **Open Anyway**.",
      "In **Open “Dấu”?**, click **Open Anyway**, then confirm with Touch ID or an administrator’s name and password.",
    ],
    firstOpenHomebrew:
      "Installing with Homebrew gives you this same build, so the first open takes the same three steps.",
    otherDeviceBefore: "On a phone or a Windows PC? Dấu runs only on Mac. ",
    otherDeviceLink: "Copy the link",
    otherDeviceAfter: " to open it on your Mac.",
  },
  contribute: {
    eyebrow: "Contribute",
    title: "Help Dấu get every word just right",
    lead: "Dấu is open source, made by one person, and completely free. If Dấu is useful to you, please pitch in however suits you. None of it is required.",
    handTitle: "Lend a hand",
    reportTitle: "Report a problem",
    reportText:
      "Wrong letters in an app, or a word Dấu got wrong? Open Dấu › Updates & Support › Report a Problem… Every report adds one more correct word for everyone.",
    betaTitle: "Try the beta",
    betaText:
      "Choose the Beta channel in Updates & Support to get new builds sooner and report what you find.",
    codeTitle: "Contribute code",
    codeText:
      "Dấu’s source code is on GitHub under the GPLv3 license. You can read it, give feedback, and send changes.",
    shareTitle: "Tell people you know",
    shareText: "Share this page with friends and colleagues, or give Dấu a star on GitHub.",
    donateEyebrow: "Donate",
    donateTitle: "It’s the thought that counts",
    donateText:
      "Dấu is completely free, whether you donate or not: no paid version, no locked features, no ads. If Dấu makes typing Vietnamese easier for you, a thank-you is always appreciated. Donations go straight to the person who makes Dấu; part of them covers the project’s costs.",
    donateFree: "Give what you like, or nothing at all.",
    goalLabel: "First goal",
    goalRaising: "Raising funds",
    goalFunded: "Fully funded, registered on ",
    goalTitle: "Apple Developer account (99 USD a year)",
    goalText:
      "With this account, Dấu is signed with a Developer ID and notarized by Apple. Everyone who downloads it can open it right away, without the Gatekeeper steps in the Download section.",
    goalNote: "This page shows only the status, never amounts.",
    goalNoteExpenses: "Money already spent is listed at the end of this section.",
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
    thanksTitle: "Remembering those who planted the tree",
    thanksText: "Dấu is where it is today thanks to everyone who has supported it and lent a hand.",
    supportersLabel: "Supporters",
    invite:
      "Want to see your name here? Put it in the transfer message, or sponsor publicly on GitHub Sponsors.",
    consent:
      "Dấu lists your name only if you agree. Sponsoring publicly on GitHub Sponsors counts as agreeing. For a VietQR transfer, put the name you want shown in the transfer message; Dấu never shows the name on the account that sent the money. Dấu shows no amounts and no rankings.",
    expensesTitle: "Money spent",
    expensesDate: "Date",
    expensesItem: "Expense",
    expensesAmount: "Amount",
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
