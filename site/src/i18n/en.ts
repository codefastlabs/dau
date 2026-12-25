// English strings. Same keys and order as vi.ts. The artboards are drawn in Vietnamese only
// (docs/canvas/src/Website*.dc.html); each string here says what its vi.ts string says.

import type { Messages } from "#i18n/vi";

export const en = {
  head: {
    title: "Dấu – Vietnamese input method for macOS",
    description:
      "Type, and every mark falls into place. Dấu places each mark right in the word you just typed, with no underline and no deleting and retyping. Free and open source.",
    ogLocale: "en_US",
    ogImage: "/og-image-en.png",
    ogImageAlt: "Dấu – Vietnamese input method for macOS",
    ogImageHeadline: "Vietnamese input method for macOS",
    ogImageTagline: "Open source · Free · No Accessibility permission",
  },
  nav: {
    label: "Main",
    features: "Features",
    app: "App",
    privacy: "Privacy",
    start: "Get started",
    typingTable: "Key Chart",
    why: "How it works",
    measured: "Tests",
    faq: "FAQ",
    contribute: "Contribute",
    github: "GitHub",
    sections: "Menu",
    otherLanguage: "Tiếng Việt",
    download: "Download",
  },
  copyButton: {
    copied: "Copied",
    manual: "Press ⌘C",
    manualMessage: "The command is selected. Press ⌘C to copy it.",
  },
  copyLink: {
    label: "Copy Link",
    copied: "Link copied",
    macOnly: "Dấu runs only on Mac. Open this page on your Mac to download it.",
  },
  hero: {
    eyebrow: "Vietnamese input method for macOS",
    eyebrowSuffix: " · Open source",
    title: "Type Vietnamese on your Mac,",
    titleSecond: "and get it right as you type.",
    subtitle:
      "No underline, no deleting and retyping. Dấu has been test-typed and types correctly in {count} apps, from Chrome and Safari to VS Code and Notion. Telex or VNI, type the way you already know.",
    download: "Download",
    source: "View Source Code",
    requirements: "Free · Dấu {version} · {size}",
    windowTitle: "Notes",
    lastKey: "Last key",
    illustration: "Illustration: typing {keys} gives {text}",
  },
  why: {
    eyebrow: "Why Dấu",
    title: "How does Dấu get text",
    titleTail: " into apps?",
    lead: "You type the same six keys: V, i, e, e, t, j. Each kind of input method puts “Việt” into the app its own way.",
    builtInTitle: "Built-in input: underline in many apps",
    builtInCaption:
      "In Chrome, VS Code and many other apps, text goes in as you type, but underlined because it isn’t final yet. When you press Space, the word becomes final and the underline goes away.",
    simulatedTitle: "Simulated keys: delete and retype",
    simulatedFakeDelete: "fake ⌫",
    simulatedRetype: "retype",
    simulatedCaption:
      "At the second e and at j, the input method blocks the real key, sends a fake ⌫ to erase the old letter, then types the new one. The app has to receive both the deletes and the retyped keys, in the right order.",
    dauTitle: "Dấu: replaces in place",
    dauCaption:
      "At the second e and at j, Dấu replaces just the letters that change, one replacement per key. Dấu sends no fake keys and doesn’t underline by default.",
    receivesTitle: "What the app receives",
    receivesAxis: "time",
    builtInReceives:
      "What Chrome receives from the built-in macOS input method: the word “Việt” is underlined from the V key to the j key, then becomes final when you press Space.",
    builtInMarked: "the underlined word",
    builtInCommitted: "final",
    simulatedReceives:
      "What the app receives from an input method that simulates keys: the letters V, i, e, t, plus two moments, at the second e and at j, each time fake ⌫ input followed by the retyped text.",
    dauReceives:
      "What the app receives from Dấu: the letters V, i, e, t, plus two in-place replacements: at the second e, e becomes ê, and at j, êt becomes ệt.",
    dauInPlace: "in place",
    busyEyebrow: "Dấu on a busy Mac",
    busyValue: "under {ms} ms",
    busyPlaceholder: "[Busy-Mac measurement]",
    busyText:
      "is how long Dấu takes to handle 99% of the keys that change text, measured while the Mac is busy. For comparison, a 60 Hz screen redraws once every {frame} ms. In every run in {apps}, the text came out correct.",
    busyConditions:
      "Measured {date} on an {machine}, {build} build. The measurement uses this build because the release build records nothing per key.",
    scaleDau: "Dấu handles 99% of the keys that change text",
    scaleFrame: "One redraw of a 60 Hz screen",
    scaleAxis: "same scale",
    scaleLabel:
      "Drawn to scale: Dấu handles 99% of the keys that change text in under {ms} milliseconds, and one redraw of a 60 Hz screen takes {frame} milliseconds.",
    verifiedTitle: "Test-typed and typing correctly in {count} apps on macOS {macOS}",
    categories: {
      browsers: "Browsers",
      codeEditors: "Code editors",
      aiAssistants: "AI assistants",
      documents: "Notes and documents",
      messaging: "Mail and messaging",
    },
  },
  day: {
    eyebrow: "A day with Dấu",
    title: "Type all day,",
    titleTail: " no\u00a0mark\u00a0fixing.",
    morning: "7:30 · Morning",
    addMarksKey: "Click after “ca”",
    addMarksContext: "Chào ",
    addMarksAfter: " nhà!",
    addMarksTitle: "Add the mark right where it’s missing",
    addMarksText:
      "Forgot a mark mid-sentence? Put the cursor right after the word and type the mark key. No need to delete the whole sentence and retype it. Apps with underline turned on can’t use this yet.",
    noon: "12:15 · Noon",
    noonContext: "Trưa nay ăn ",
    placementTitle: "Type marks the way you’re used to",
    placementText:
      "Type a mark right after the vowel or leave it to the end of the word, and Dấu still puts it in the right place. Type the way you always have; there’s nothing new to learn.",
    afternoon: "15:00 · Afternoon",
    afternoonContext: "# Sửa bug trong file ",
    foreignTitle: "English stays intact",
    foreignText:
      "Words like “bug”, “config” and “push” come out exactly as you type them. For a word that could pass for Vietnamese, like “car”, press “r” twice to keep the letters.",
    evening: "21:00 · Evening",
    easyPoints: [
      "No Accessibility permission needed",
      "What you type is handled right on your Mac",
      "Using another input method? Dấu shows you how to turn the old input method off.",
    ],
    easyTitle: "Easy to set up for your parents, too",
    easyText:
      "Dấu is an input source of macOS, like the built-in Vietnamese keyboard, so it never asks for permission to control your Mac. If an old input method is running, Dấu walks you through turning it off the first time you open it.",
  },
  app: {
    eyebrow: "The Dấu app",
    title: "Every setting,",
    titleTail: " in one\u00a0window.",
    previous: "Previous page",
    next: "Next page",
    pages: [
      {
        label: "Typing",
        title: "Pick a typing method and see the result",
        text: "Choose Telex or VNI and preview how marks are placed and how typing works as you change it.",
        alt: "The Dấu window, Typing pane: a preview box, the Telex, VNI and Simple Telex typing methods, tone mark placement and the input source shortcut.",
      },
      {
        label: "Smart",
        title: "Tune it the way you like",
        text: "Turn restoring non-Vietnamese words and adding marks to typed words on or off, with examples right below.",
        alt: "The Dấu window, Smart Typing pane: switches for restoring non-Vietnamese words and adding marks to typed words, with examples.",
      },
      {
        label: "Apps",
        title: "Settings for each app",
        text: "When an app needs a different way of typing, Dấu suggests it for you, including the apps that are better with underline on.",
        alt: "The Dấu window, Apps pane: rules for Slack and Microsoft Word, and Terminal in the suggested list for underline.",
      },
    ],
  },
  start: {
    eyebrow: "Get started",
    title: "Seven steps,",
    titleTail: " from download to\u00a0typing.",
    previous: "Previous step",
    next: "Next step",
    download: "Download Dấu",
    step: "Step {number}",
    steps: [
      {
        title: "Download and drag it to Applications",
        text: "Open the .dmg you just downloaded and drag Dấu into the Applications folder.",
        alt: "The Finder window of the Dấu disk image: the Dấu icon on the left, an arrow, the Applications folder on the right.",
      },
      {
        title: "Open Dấu and turn off the old input method",
        text: "If another Vietnamese input method is running, Dấu shows you how to turn it off so marks aren’t added twice. If there isn’t one, Dấu skips this step.",
        alt: "The Dấu welcome window, Check Other Input Methods step: it reports OpenKey is running and shows how to quit it.",
      },
      {
        title: "Click “Turn On Dấu”",
        text: "System Settings will close, reopen and ask you one question. Dấu tells you beforehand so it’s no surprise.",
        alt: "The Dấu welcome window, Turn On Dấu step: the Turn On Dấu button and a heads-up about the macOS dialog.",
      },
      {
        title: "Click Allow",
        text: "The warning is the same sentence macOS shows for every input method. Dấu’s input method has no permission to go online, so what you type never leaves your Mac.",
        alt: "The macOS dialog “Allow “Dấu” to enable “Dấu”?” with the buttons Don’t Allow and Allow.",
      },
      {
        title: "Dấu says it’s on",
        text: "Dấu confirms it’s enabled in the macOS input sources and shows the shortcut that switches between sources on your Mac.",
        alt: "The Dấu welcome window saying Dấu is now among the macOS input sources, with the shortcut to switch sources.",
      },
      {
        title: "Pick a typing method and try it",
        text: "Choose Telex, VNI or Simple Telex, then try typing right in the window.",
        alt: "The Dấu welcome window, Choose a Typing Method step: the three methods and a box to try typing in.",
      },
      {
        title: "Type anywhere",
        text: "Choose Dấu in the menu bar, or press the shortcut that switches input source to go back and forth between Vietnamese and English.",
        alt: "The input menu in the macOS menu bar with Dấu – Vietnamese checked, and the line “Tôi yêu tiếng Việt” just typed.",
      },
    ],
  },
  typingTable: {
    eyebrow: "Key Chart",
    title: "How to type marks",
    titleTail: " Telex and VNI",
    lead: "Type a mark key right after the vowel or at the end of the word. Press the mark key twice to remove the mark: “carr” becomes “car”.",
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
    vniTitle: "VNI: a digit after a syllable becomes a mark",
    vniCaption: "In “vie6t5”, 6 adds the circumflex to e and 5 adds the dot below, giving “việt”.",
    doubleTitle: "Type twice to keep the digit",
    doubleCaption:
      "Type a digit twice and Dấu removes the mark it just added and keeps one digit: “U223” gives “U23”.",
    standaloneTitle: "Standalone numbers",
    standaloneCaption:
      "A digit that doesn’t follow a syllable stays as it is, so “2024” stays “2024”.",
    keyboard: {
      layoutLabel: "Typing method",
      tonesLegend: "Tone marks",
      marksLegend: "Circumflex, breve, horn and the letter đ",
      tones: { sac: "acute", huyen: "grave", hoi: "hook", nga: "tilde", nang: "dot below" },
      marks: { circumflex: "circumflex", breve: "breve", horn: "horn" },
      removeKey: "remove",
      standalone: "on its own",
    },
  },
  privacy: {
    eyebrow: "Privacy",
    title: "What you type",
    titleTail: " never leaves your Mac",
    lead: "The part of Dấu that handles your keys can’t reach the internet. The part that goes online to download updates never sees what you type.",
    inputMethodTitle: "The Dấu input method",
    inputMethodSubtitle: "runs whenever you type",
    inputMethodNetwork:
      "The input method has no permission to go online. macOS blocks every connection it tries, so what you type never leaves your Mac.",
    inputMethodSandbox:
      "The input method runs in a macOS sandbox, so it can only do what macOS allows.",
    inputMethodLog: "Dấu keeps no record of what you type, in which app, or when.",
    appTitle: "The Dấu app",
    appSubtitle: "the settings window",
    appNetwork: "The app goes online only to check for and download updates.",
    appList:
      "The list of compatible apps comes with the install, so the app never has to download it.",
    appReports:
      "When you open GitHub to report a problem, the report is sent there. It becomes public only when you submit it.",
    appTelemetry: "Dấu doesn’t count which features you use or for how long.",
    settingsLead: "settings only",
    settingsText: "such as Telex or VNI. What you type never passes through here.",
    settingsForward: "From the Dấu input method to the Dấu app: settings only",
    settingsBack: "From the Dấu app to the Dấu input method: settings only",
    internet: "Internet",
    blockedLabel: "blocked by macOS",
    blockedAlt: "Blocked",
    updates: "Updates",
    updatesLabel: "only to check for and download updates",
    updatesArrow: "From the Dấu app to Updates: only to check for and download",
    sourceLead: "Open source.",
    sourceText:
      " Everything above can be checked: all of the code is on GitHub (GPLv3 license), for anyone to read and build.",
    countsLead: "This site only counts page views.",
    countsText:
      " The site uses no cookies and doesn’t identify you. The counts are kept at Vercel, which hosts the site.",
  },
  measured: {
    eyebrow: "Measured",
    title: "Test results",
    titleTail: " and how they were measured",
    lead: "Every change to the code has to pass the typing-rules test suite. Before each release, Dấu is also typed on in Safari, Chrome, and VS Code while the Mac is busy. Every number below comes with how it was measured.",
    appCountText:
      "apps test-typed: {verified} type correctly, {suggested} are better with underline, {unverified} not passing yet.",
    appCountLink: "See the compatibility list",
    barLabel:
      "{total} apps test-typed: {verified} typing correctly when replacing in place, {suggested} with underline suggested, {unverified} not passing yet.",
    verifiedLegendTitle: "Correct when replacing in place",
    verifiedLegendText:
      "Replacing in place types correctly, so no underline is needed. The app names are in the “Why Dấu” section.",
    suggestedLegendTitle: "Underline suggested",
    suggestedLegendText:
      "In {apps}, replacing in place still types wrong but underlining types correctly, so Dấu labels them “Suggested”.",
    unverifiedLegendTitle: "Not passing yet",
    unverifiedReasons: {
      "Google Docs": "replacing in place still types wrong.",
    },
    casesPlaceholder: "[case count]",
    casesText:
      "typing-rule test cases for Telex, VNI, and Simple Telex, rerun after every change to the code.",
    rssText:
      "is the memory the input method uses while the Mac is busy, measured in the pre-release typing run.",
    rssNote: "Measured {date} on an {machine}, {build} build.",
    machine: "{chip} Mac, macOS {macOS}",
  },
  faq: {
    eyebrow: "FAQ",
    title: "Common questions",
    free: {
      q: "Is Dấu free?",
      a: "Yes. Dấu is completely free and open source under the GPLv3 license. There’s no paid version and there are no ads.",
    },
    data: {
      q: "Does Dấu collect what I type?",
      a: "No. The Dấu input method has no permission to go online: macOS blocks every connection it tries, so what you type can’t leave your Mac. The Dấu app goes online only to check for and download updates. Dấu sends no usage data. When you open GitHub to report a problem, the report is sent there, but it becomes public only when you submit it.",
    },
    permissions: {
      q: "Does it need permissions?",
      a: "No, Dấu doesn’t need Accessibility access. The first time you turn Dấu on, macOS may ask “Allow “Dấu” to enable “Dấu”?”, since every input method receives every key you type. When it does, click **Allow**.",
      dialogLabel:
        "Illustration: the Allow “Dấu” to enable “Dấu”? dialog with the Allow button highlighted",
      dialogTitle: "Allow “Dấu” to enable “Dấu”?",
      dialogBody:
        "The developer of the input source will be able to access anything you type with this input source. This could include sensitive information such as your credit card number or home address.",
      dialogDeny: "Don’t Allow",
      dialogAllow: "Allow",
    },
    builtIn: {
      q: "How does it differ from the built-in Vietnamese input?",
      aBefore:
        "In Safari, Mail and Apple’s other apps, the built-in one also changes letters in place. In Chrome, VS Code and many other apps, it puts the word you’re typing into the app underlined, and makes it final only when you press Space. In Chrome and VS Code, Dấu still changes letters in place, so the text is final as you type, with no underline. Dấu can also add a tone mark to a word you’ve already typed, which the built-in one doesn’t do yet. The section ",
      aLink: "How does Dấu get text into apps?",
      aAfter: " compares all three on the same word.",
      verified: "Test-typed and typing correctly in {count} apps on macOS {macOS}: {apps}.",
    },
    switching: {
      q: "I use another input method. How do I switch?",
      a: "Install Dấu as usual. A key-simulating input method that is running can take your keys before Dấu does, and the text comes out wrong. When you first open Dấu, it detects such an input method and shows how to turn it off. One that is installed but not running, or the built-in macOS input method, has no effect.",
    },
    skipped: {
      q: "Why no macros, auto-capitalization, or encoding conversion?",
      intro:
        "Some of these already come with macOS and the rest fall outside typing, so Dấu leaves them out. If you’re used to them elsewhere, here’s what to use instead:",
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
      a: "In VNI, digits are mark keys. A digit typed right after a Vietnamese syllable becomes a mark: {markKeys} gives {mark}. To keep the digit, type it twice: {digitKeys} gives {digit}. Standalone numbers, like {standalone}, stay as they are.",
    },
    cannotChoose: {
      q: "Why can’t I choose Dấu in an app?",
      a: "That app may still have an old list of input sources from before Dấu was installed. Log out once with Apple menu › Log Out, then log back in. After you log in, apps read the list again. Just quitting and reopening the app isn’t enough.",
    },
    uninstall: {
      q: "How do I uninstall Dấu?",
      a: "Open Dấu, then click Uninstall… in Updates & Support. Dấu opens the Input Sources list in System Settings for you. Select “Dấu – Vietnamese” and click “–”. Once Dấu is off the list, Dấu moves the input method and the app itself to the Trash, then quits. If you don’t click “–”, nothing is removed. If Dấu isn’t on the list to begin with, it uninstalls as soon as you confirm. This is also how to uninstall after a Homebrew install, since brew uninstall removes only Dau.app.",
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
      "This is the first beta of Dấu {version}. Each time you open Dấu, it checks for updates, at most once a day, and asks you before installing it. The stable release comes later.",
    beta: "This is beta {beta} of Dấu {version}. Each time you open Dấu, it checks for updates, at most once a day, and asks you before installing it. The stable release comes later.",
    dmg: "Download (.dmg)",
    history: "Version History",
    homebrewTitle: "Or install with Homebrew",
    homebrewCopy: "Copy",
    homebrewCopyLabel: "Copy Homebrew command",
    homebrewCopied: "Homebrew command copied",
    checksumLabel: "SHA-256",
    checksumPlaceholder: "[checksum]",
    fileNamePlaceholder: "[file name]",
    checksumCopyLabel: "Copy SHA-256 check command",
    checksumCopied: "Copied SHA-256 check command",
    verifiableTitle: "Transparent from source to installer",
    verifiableText:
      "GitHub Actions builds the installer automatically from the public source code. Every update carries a digital signature that Dấu checks before installing. To be sure your download is intact, paste the command below into Terminal and compare what it prints with the SHA-256 above. The command looks for the file in your Downloads folder.",
    otherDeviceBefore: "On a phone or a Windows PC? Dấu runs only on Mac. ",
    otherDeviceLink: "Copy the link",
    otherDeviceAfter: " to open it on your Mac.",
  },
  contribute: {
    eyebrow: "Contribute",
    title: "Build Dấu",
    titleTail: " better, together",
    lead: "Dấu is an open-source project made by one person. If Dấu is useful to you, please pitch in however suits you.",
    handTitle: "Lend a hand",
    reportTitle: "Report a problem",
    reportText:
      "Wrong letters in an app, or a word Dấu got wrong? Open Dấu › Updates & Support › Report a Problem… Every problem you report helps everyone type more accurately.",
    betaTitle: "Try the beta",
    betaText:
      "On the Beta channel, you get new builds first. If something isn’t right, report it so the stable release gets better.",
    codeTitle: "Contribute code",
    codeText:
      "Dấu’s source code lives on GitHub, under the GPLv3 license. You can read it, give feedback, and send changes.",
    shareTitle: "Tell people you know",
    shareText: "Share this page with friends and colleagues, or give Dấu a star on GitHub.",
    donateEyebrow: "Donate",
    donateTitle: "Support the person behind Dấu",
    donateText:
      "Dấu is completely free: no paid version, no locked features, no ads. If Dấu has made typing Vietnamese easier for you, you can say thanks with a donation. It goes straight to the person who makes Dấu, and part of it covers the project’s costs.",
    goalLabel: "First goal",
    goalRaising: "Raising funds",
    goalFunded: "Registered on ",
    goalTitle: "Apple Developer account (99 USD a year)",
    goalText:
      "With this account, Apple notarizes Dấu, so anyone who downloads it can open it right away.",
    abroadLabel: "From outside Vietnam",
    sponsorsButton: "Support the maker of Dấu on GitHub Sponsors",
    sponsorsNote: "GitHub Sponsors accepts international cards and PayPal.",
    vietQRTitle: "Bank transfer in Vietnam with VietQR",
    vietQRIntro:
      "Pick an amount and the QR code will carry it. Then scan the code with your banking app.",
    amountLegend: "Amount",
    amountLabel: "Or type another amount (₫)",
    amountPlaceholder: "e.g. 75,000",
    amountHint: "If you don’t pick an amount, enter it in your banking app.",
    nameLabel: "Name to show in the thank-you (optional)",
    namePlaceholder: "e.g. Nguyễn An",
    nameHint:
      "Banks accept only plain letters, so the name goes into the transfer message without accents. Leave it empty and Dấu won’t name you, not even by the account holder’s name.",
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
    thanksTitle: "Thank you to everyone who supports Dấu",
    thanksText: "Thank you to everyone who has supported Dấu.",
    supportersLabel: "Supporters",
    consent: "Dấu records no amounts and ranks no supporters.",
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
  motion: {
    pause: "Pause animations",
    play: "Play animations",
  },
  notFound: {
    title: "Page not found",
    text: "There’s no page at this address.",
    home: "Go to the Dấu home page",
  },
} satisfies Messages;
