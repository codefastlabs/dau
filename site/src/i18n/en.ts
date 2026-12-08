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
    typingTable: "Key Chart",
    privacy: "Privacy",
    faq: "FAQ",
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
    title: "Type, and every mark falls into place",
    subtitle:
      "Dấu places each mark right in the word you just typed, with no underline and no deleting and retyping. Type fast or on a busy Mac, and the text still comes out correct in Safari, Chrome and VS Code. Telex or VNI, type the way your hands already know.",
    download: "Download",
    source: "View Source Code",
    requirements: "Free · Dấu {version} · {size}",
    windowTitle: "Notes",
    lastKey: "Last key",
    illustration: "Illustration: typing {keys1} gives {text1}, then typing {keys2} gives {text2}",
  },
  why: {
    eyebrow: "Why Dấu",
    title: "One word, “Việt”,",
    titleTail: " three ways in",
    lead: "You type the same six keys: V, i, e, e, t, j. Each kind of input method puts “Việt” into the app its own way.",
    builtInTitle: "Built-in macOS input: underline",
    builtInCaption:
      "Text goes into the app as you type, but underlined because it isn’t final yet. When you press Space, the word becomes final and the underline goes away.",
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
      "What the app receives from the built-in macOS input method: the word “Việt” is underlined from the V key to the j key, then becomes final when you press Space.",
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
      documents: "Notes and documents",
      messaging: "Mail and messaging",
    },
  },
  features: {
    eyebrow: "Features",
    title: "The small stuff, handled.",
    titleTail: " You\u00a0just\u00a0write.",
    foreignTitle: "Foreign words keep their shape",
    foreignText:
      "Type “windows” or “Sunrise”, then a space or punctuation, and it stays exactly as typed. A word that reads as Vietnamese comes out as Vietnamese, so “car” becomes “cả”. To keep “car”, press the mark key twice: “carr”.",
    addMarksContext: "Hẹn gặp ở ",
    addMarksTitle: "Forgot a mark? It’s not too late",
    addMarksText:
      "Put the cursor right after the word and type a mark key, no deleting and retyping: “viet” plus “ej” becomes “việt”. In apps with underline turned on, Dấu can’t add marks to a word you’ve already typed.",
    perAppInPlace: "In place",
    perAppUnderline: "Underline",
    perAppSuggested: "Suggested",
    perAppSwitch: "Underline while typing in {app}",
    perAppTitle: "Underline, only when it’s needed",
    perAppText:
      "Dấu replaces letters in place in every app. In a few apps, such as Terminal and Ghostty, that doesn’t type correctly yet, so you can turn on underline just for that app. Apps where test typing showed it’s worth turning on carry a “Suggested” label. With underline on, the typing rules stay the same; Dấu just can’t add marks to a word you’ve already finished.",
    menuClock: "Thu 9:41",
    menuDau: "Dấu – Vietnamese",
    menuUS: "U.S.",
    menuSettings: "Dấu Settings…",
    macOSTitle: "As if born with macOS",
    macOSText:
      "You switch between Vietnamese and English with the shortcut macOS already has, and macOS shows its indicator right by the cursor, as with any input source. Dấu adds no icon of its own to the menu bar; it lives in the macOS input menu. Dấu’s settings window also follows the look of System Settings.",
  },
  typingTable: {
    eyebrow: "Key Chart",
    title: "Telex and VNI,",
    titleTail: " all in one table",
    lead: "Type a tone key right after the vowel or at the end of the word; Dấu puts the mark in the right place. Press a mark key twice and the mark goes away, leaving the plain letter: “carr” gives “car”.",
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
    title: "Your words",
    titleTail: " stay with you",
    lead: "Dấu never sends what you type anywhere. The part of Dấu that reads your keys can’t reach the internet. The part that goes online never sees what you type.",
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
      "Report a Problem opens a prefilled GitHub page. Dấu sends nothing on its own: you read it over and send it yourself.",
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
    title: "Every claim",
    titleTail: " comes with a measurement",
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
      a: "No. The Dấu input method has no permission to go online: macOS blocks every connection it tries, so what you type can’t leave your Mac. The Dấu app goes online only to check for and download updates. Dấu sends no usage data. A problem report leaves your Mac only when you open and send it yourself.",
    },
    permissions: {
      q: "Does it need permissions?",
      a: "No, Dấu doesn’t need Accessibility access. The first time you turn Dấu on, macOS may ask “Allow “Dấu” to enable “Dấu”?”, since every input method receives every key you type. When it does, click **Allow**.",
      dialogLabel:
        "Illustration: the Allow “Dấu” to enable “Dấu”? dialog with the Allow button highlighted",
      dialogTitle: "Allow “Dấu” to enable “Dấu”?",
      dialogAllow: "Allow",
    },
    builtIn: {
      q: "How does it differ from the built-in Vietnamese input?",
      aBefore:
        "The built-in one puts the word you’re typing into the app underlined, and makes it final only when you press Space. Dấu changes letters in place, so the text is final as you type, with no underline. The section ",
      aLink: "One word, “Việt”, three ways in",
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
        "Some of these already come with macOS and the rest would weigh the input method down, so Dấu leaves them out. If you’re used to them elsewhere, here’s what to use instead:",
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
      a: "Open Dấu, then click Uninstall… in Updates & Support. Dấu opens the Input Sources list in System Settings for you. Select “Dấu – Vietnamese” and click “–”. Once Dấu is off the list, Dấu moves the input method and the app itself to the Trash, then quits. If you don’t click “–”, nothing is removed. This is also how to uninstall after a Homebrew install, since brew uninstall removes only Dau.app.",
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
    firstOpenTitle: "Opening Dấu the first time",
    firstOpenIntro:
      "Dấu uses a free Apple Developer account, so it isn’t notarized by Apple yet. That’s why macOS blocks Dấu the first time you open it after dragging it into the Applications folder. You only need to allow it once, in three steps:",
    firstOpenPrepareLabel: "Get ready",
    firstOpenPrepare: "Open the disk image, then drag **Dấu** into the Applications folder.",
    firstOpenSteps: [
      "Open Dấu from Applications. macOS shows “Dấu” Not Opened: click **Done**.",
      "Open **System Settings › Privacy & Security**. Under **Security**, next to the line “Dấu” was blocked to protect your Mac, click **Open Anyway**.",
      "In **Open “Dấu”?**, click **Open Anyway**, then confirm with Touch ID or an administrator’s name and password.",
    ],
    firstOpenArt: {
      trash: "Move to Trash",
      done: "Done",
      openAnyway: "Open Anyway",
      prepare: {
        label:
          "Illustration: the Dấu disk image window with the Dấu icon, an arrow and the Applications folder",
        folder: "Applications",
      },
      notOpened: {
        label: "Illustration: the “Dấu” Not Opened dialog with the Done button highlighted",
        title: "“Dấu” Not Opened",
      },
      settings: {
        label:
          "Illustration: the Privacy & Security pane of System Settings, Security section, the “Dấu” was blocked line with the Open Anyway button highlighted",
        windowTitle: "Privacy & Security",
        security: "Security",
        blocked: "“Dấu” was blocked to protect your Mac.",
        allowFrom: "Allow applications from",
      },
      confirm: {
        label:
          "Illustration: the Open “Dấu”? dialog with the Open Anyway button highlighted, and the prompt to confirm with Touch ID or a password",
        title: "Open “Dấu”?",
        touchId: "Touch ID",
        or: "or",
      },
    },
    firstOpenHomebrew:
      "A Homebrew install is this same build, so the first open needs the same three steps too.",
    otherDeviceBefore: "On a phone or a Windows PC? Dấu runs only on Mac. ",
    otherDeviceLink: "Copy the link",
    otherDeviceAfter: " to open it on your Mac.",
  },
  contribute: {
    eyebrow: "Contribute",
    title: "Help Dấu",
    titleTail: " get every word just right",
    lead: "Dấu is an open-source project made by one person. If Dấu is useful to you, please pitch in however suits you.",
    handTitle: "Lend a hand",
    reportTitle: "Report a problem",
    reportText:
      "Wrong letters in an app, or a word Dấu got wrong? Open Dấu › Updates & Support › Report a Problem… Every report adds one more correct word for everyone.",
    betaTitle: "Try the beta",
    betaText:
      "On the Beta channel, you get new builds first. If something isn’t right, report it so the stable release gets better.",
    codeTitle: "Contribute code",
    codeText:
      "Dấu’s source code lives on GitHub, under the GPLv3 license. You can read it, give feedback, and send changes.",
    shareTitle: "Tell people you know",
    shareText: "Share this page with friends and colleagues, or give Dấu a star on GitHub.",
    donateEyebrow: "Donate",
    donateTitle: "It’s the thought that counts",
    donateText:
      "Dấu is completely free: no paid version, no locked features, no ads. If Dấu has made typing Vietnamese easier for you, you can say thanks with a donation. It goes straight to the person who makes Dấu, and part of it covers the project’s costs.",
    goalLabel: "First goal",
    goalRaising: "Raising funds",
    goalFunded: "Fully funded, registered on ",
    goalTitle: "Apple Developer account (99 USD a year)",
    goalText:
      "With this account, Dấu will be notarized by Apple. Anyone who downloads Dấu can open it right away, without the three steps under Download.",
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
    thanksTitle: "Remembering those who planted the tree",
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
