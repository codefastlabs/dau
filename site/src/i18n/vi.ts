// Vietnamese strings, the source dictionary. en.ts mirrors every key in the same order.
// Text comes from the approved artboards (docs/canvas/src/Website*.dc.html; head.ogImageHeadline
// and head.ogImageTagline from OgImage.dc.html, which tools/export-images.ts checks). Strings in
// square brackets are slots without verified data yet (N5).

export const vi = {
  head: {
    title: "Dấu – Bộ gõ tiếng Việt cho macOS",
    description:
      "Gõ đến đâu, dấu về đến đó. Dấu đặt dấu ngay vào chữ bạn vừa gõ, không gạch chân, không xoá đi gõ lại. Miễn phí, mã nguồn mở.",
    ogLocale: "vi_VN",
    ogImage: "/og-image.png",
    ogImageAlt: "Dấu – Bộ gõ tiếng Việt cho macOS",
    ogImageHeadline: "Bộ gõ tiếng Việt cho macOS",
    ogImageTagline: "Mã nguồn mở · Miễn phí · Không cần quyền Trợ năng",
  },
  nav: {
    label: "Chính",
    features: "Tính năng",
    typingTable: "Bảng gõ",
    privacy: "Quyền riêng tư",
    faq: "Hỏi đáp",
    github: "GitHub",
    sections: "Mục lục",
    otherLanguage: "English",
    download: "Tải về",
  },
  copyButton: {
    copied: "Đã sao chép",
    manual: "Bấm ⌘C",
    manualMessage: "Đã chọn sẵn lệnh. Bấm ⌘C để sao chép.",
  },
  copyLink: {
    label: "Sao chép liên kết",
    copied: "Đã sao chép liên kết",
    macOnly: "Dấu chỉ chạy trên máy Mac. Mở lại trang này trên máy Mac để tải về.",
  },
  hero: {
    eyebrow: "Bộ gõ tiếng Việt cho macOS",
    eyebrowSuffix: " · Mã nguồn mở",
    title: "Gõ đến đâu, dấu về đến đó",
    subtitle:
      "Dấu đặt dấu ngay vào chữ bạn vừa gõ, không gạch chân, không xoá đi gõ lại. Gõ nhanh hay máy đang bận, chữ vẫn đâu ra đấy trong Safari, Chrome và VS Code. Telex hay VNI, tay quen thế nào cứ gõ thế ấy.",
    download: "Tải về",
    source: "Xem mã nguồn",
    requirements: "Miễn phí · Dấu {version} · {size}",
    windowTitle: "Ghi chú",
    lastKey: "Phím vừa gõ",
    illustration: "Minh hoạ: gõ {keys1} ra {text1}, rồi gõ {keys2} ra {text2}",
  },
  why: {
    eyebrow: "Vì sao có Dấu",
    title: "Một chữ “Việt”,",
    titleTail: " ba lối vào",
    lead: "Bạn gõ cùng sáu phím V, i, e, e, t, j. Mỗi loại bộ gõ đưa chữ “Việt” vào ứng dụng theo một cách riêng.",
    builtInTitle: "Bộ gõ có sẵn của macOS: gạch chân",
    builtInCaption:
      "Chữ vào ứng dụng ngay khi bạn gõ, nhưng mang nét gạch chân vì chưa chốt. Bạn gõ dấu cách thì từ mới chốt và nét gạch chân mất đi.",
    simulatedTitle: "Bộ gõ giả lập phím: xoá rồi gõ lại",
    simulatedFakeDelete: "⌫ giả",
    simulatedRetype: "gõ lại",
    simulatedCaption:
      "Ở phím e thứ hai và phím j, bộ gõ chặn phím thật, gửi phím ⌫ giả để xoá chữ cũ rồi gõ lại chữ mới. Ứng dụng phải nhận đúng thứ tự cả phím xoá lẫn phím gõ lại.",
    dauTitle: "Dấu: thay chữ tại chỗ",
    dauCaption:
      "Ở phím e thứ hai và phím j, Dấu thay đúng phần chữ cần đổi, mỗi phím một lần thay. Dấu không gửi phím giả và mặc định không gạch chân.",
    receivesTitle: "Ứng dụng nhận được",
    receivesAxis: "thời gian",
    builtInReceives:
      "Ứng dụng nhận được ở bộ gõ có sẵn của macOS: một đoạn chữ “Việt” có nét gạch chân bên dưới từ phím V tới phím j, rồi chốt khi bạn gõ dấu cách.",
    builtInMarked: "đoạn chữ đang gạch chân",
    builtInCommitted: "chốt",
    simulatedReceives:
      "Ứng dụng nhận được ở bộ gõ giả lập phím: các chữ V, i, e, t, cùng hai lần ở phím e thứ hai và ở phím j, mỗi lần là phím ⌫ giả rồi chữ gõ lại.",
    dauReceives:
      "Ứng dụng nhận được ở Dấu: các chữ V, i, e, t, cùng hai lần thay chữ tại chỗ: ở phím e thứ hai e thành ê, ở phím j êt thành ệt.",
    dauInPlace: "tại chỗ",
    busyEyebrow: "Dấu khi máy đang bận",
    busyValue: "dưới {ms} ms",
    busyPlaceholder: "[Kết quả đo khi máy đang bận]",
    busyText:
      "là thời gian Dấu xử lý 99% số phím có đổi chữ, đo khi máy đang bận. Để so sánh, màn hình 60 Hz vẽ lại một lần mất {frame} ms. Ở mọi lần thử trong {apps}, chữ gõ ra đều đúng.",
    busyConditions:
      "Đo ngày {date} trên {machine}, bản {build}. Phép đo dùng bản này vì bản phát hành không ghi gì theo từng phím.",
    scaleDau: "Dấu xử lý 99% số phím có đổi chữ",
    scaleFrame: "Một lần màn hình 60 Hz vẽ lại",
    scaleAxis: "cùng một thang đo",
    scaleLabel:
      "So sánh theo tỉ lệ: Dấu xử lý 99% số phím có đổi chữ trong dưới {ms} mili giây, một lần màn hình 60 Hz vẽ lại mất {frame} mili giây.",
    verifiedTitle: "Đã gõ thử và gõ đúng trong {count} ứng dụng trên macOS {macOS}",
    categories: {
      browsers: "Trình duyệt",
      codeEditors: "Soạn thảo mã",
      documents: "Ghi chú và văn bản",
      messaging: "Thư và tin nhắn",
    },
  },
  features: {
    eyebrow: "Tính năng",
    title: "Việc nhỏ, Dấu lo.",
    titleTail: " Bạn\u00a0cứ\u00a0viết.",
    foreignTitle: "Từ ngoại, giữ nguyên dáng",
    foreignText:
      "Gõ “windows” hay “Sunrise” rồi gõ dấu cách hay dấu câu, chữ vẫn y nguyên. Từ nào đọc được thành tiếng Việt thì Dấu gõ ra tiếng Việt, nên “car” thành “cả”. Muốn giữ “car”, bạn gõ phím dấu hai lần: “carr”.",
    addMarksContext: "Hẹn gặp ở ",
    addMarksTitle: "Quên dấu, thêm sau cũng kịp",
    addMarksText:
      "Bạn đặt con trỏ ngay sau từ rồi gõ phím dấu, không cần xoá đi gõ lại: “viet” gõ thêm “ej” thành “việt”. Ở ứng dụng đang bật gạch chân, Dấu không thêm dấu được cho từ đã gõ.",
    perAppInPlace: "Thay tại chỗ",
    perAppUnderline: "Gạch chân",
    perAppSuggested: "Đề xuất",
    perAppSwitch: "Gạch chân khi gõ trong {app}",
    perAppTitle: "Gạch chân, chỉ khi cần đến",
    perAppText:
      "Dấu thay chữ ngay tại chỗ ở mọi ứng dụng. Ở vài ứng dụng như Terminal hay Ghostty, cách đó chưa gõ đúng, nên bạn có thể bật gạch chân riêng cho ứng dụng ấy. Ứng dụng nào đã gõ thử và thấy nên bật thì mang nhãn “Đề xuất”. Khi gạch chân, luật gõ vẫn như cũ, chỉ không thêm dấu được cho từ đã gõ xong.",
    menuClock: "Th 5 9:41",
    menuDau: "Dấu – Tiếng Việt",
    menuUS: "U.S.",
    menuSettings: "Cài đặt Dấu…",
    macOSTitle: "Như vốn sinh ra cùng macOS",
    macOSText:
      "Bạn chuyển Việt – Anh bằng phím tắt sẵn có của macOS, và macOS hiện chỉ báo ngay cạnh con trỏ như với mọi nguồn đầu vào. Dấu không thêm biểu tượng riêng lên thanh menu mà nằm trong menu nguồn đầu vào của macOS. Cửa sổ cài đặt của Dấu cũng theo dáng Cài đặt hệ thống (System Settings).",
  },
  typingTable: {
    eyebrow: "Bảng gõ",
    title: "Telex và VNI,",
    titleTail: " gói trọn một bảng",
    lead: "Phím dấu thanh gõ ngay sau nguyên âm hay ở cuối từ đều được, vì Dấu tự đặt dấu vào đúng chỗ. Gõ phím dấu hai lần thì dấu mất và phím đó thành chữ thường: “carr” ra “car”.",
    caption: "Bảng phím gõ Telex và VNI",
    result: "Kết quả",
    name: "Tên",
    telex: "Telex",
    vni: "VNI",
    rows: {
      sac: "Dấu sắc",
      huyen: "Dấu huyền",
      hoi: "Dấu hỏi",
      nga: "Dấu ngã",
      nang: "Dấu nặng",
      circumflex: "Dấu mũ",
      breve: "Dấu trăng",
      horn: "Dấu móc",
      wAlone: "Chữ ư (chỉ Telex)",
      dStroke: "Chữ đ",
      removeMark: "Xoá dấu thanh",
    },
    vniTitle: "VNI: chữ số sau âm tiết thành dấu",
    vniCaption: "Trong “vie6t5”, 6 thêm mũ cho chữ e, còn 5 thêm dấu nặng, nên ra “việt”.",
    doubleTitle: "Gõ hai lần để giữ chữ số",
    doubleCaption:
      "Gõ một chữ số hai lần thì Dấu bỏ dấu vừa thêm và giữ lại một chữ số: “U223” ra “U23”.",
    standaloneTitle: "Số đứng riêng",
    standaloneCaption:
      "Chữ số không đứng sau âm tiết nào thì giữ nguyên, nên “2024” vẫn là “2024”.",
    keyboard: {
      layoutLabel: "Kiểu gõ",
      tonesLegend: "Dấu thanh",
      marksLegend: "Mũ, trăng, móc và chữ đ",
      tones: { sac: "sắc", huyen: "huyền", hoi: "hỏi", nga: "ngã", nang: "nặng" },
      marks: { circumflex: "mũ", breve: "trăng", horn: "móc" },
      removeKey: "xoá",
      standalone: "đứng riêng",
    },
  },
  privacy: {
    eyebrow: "Quyền riêng tư",
    title: "Chữ của bạn",
    titleTail: " ở lại với bạn",
    lead: "Dấu không gửi chữ bạn gõ đi đâu cả. Phần nhận phím của Dấu không vào được Internet. Phần vào Internet thì không bao giờ thấy chữ bạn gõ.",
    inputMethodTitle: "Bộ gõ Dấu",
    inputMethodSubtitle: "chạy mỗi khi bạn gõ",
    inputMethodNetwork:
      "Bộ gõ không có quyền vào Internet. macOS chặn mọi kết nối của nó, nên chữ bạn gõ không ra khỏi máy.",
    inputMethodSandbox:
      "Bộ gõ chạy trong vùng cách ly (sandbox) của macOS, nên chỉ làm được những việc macOS cho phép.",
    inputMethodLog: "Dấu không ghi lại bạn gõ gì, gõ ở ứng dụng nào hay vào lúc nào.",
    appTitle: "Ứng dụng Dấu",
    appSubtitle: "cửa sổ cài đặt",
    appNetwork: "Ứng dụng chỉ vào Internet để kiểm tra và tải bản cập nhật.",
    appList:
      "Danh sách ứng dụng tương thích đi kèm bản cài, nên ứng dụng không phải tải nó qua mạng.",
    appReports:
      "Nút Báo lỗi mở một trang GitHub đã điền sẵn. Dấu không tự gửi gì: bạn đọc lại rồi tự bấm gửi.",
    appTelemetry: "Dấu không đếm bạn dùng tính năng nào hay dùng bao lâu.",
    settingsLead: "chỉ trao đổi cài đặt",
    settingsText: "như kiểu gõ Telex hay VNI. Chữ bạn gõ không đi qua đây.",
    settingsForward: "Từ Bộ gõ Dấu tới Ứng dụng Dấu: chỉ cài đặt",
    settingsBack: "Từ Ứng dụng Dấu về Bộ gõ Dấu: chỉ cài đặt",
    internet: "Internet",
    blockedLabel: "macOS chặn",
    blockedAlt: "Bị chặn",
    updates: "Bản cập nhật",
    updatesLabel: "chỉ để kiểm tra và tải bản cập nhật",
    updatesArrow: "Từ Ứng dụng Dấu tới Bản cập nhật: chỉ để kiểm tra và tải",
    sourceLead: "Mã nguồn công khai.",
    sourceText:
      " Mọi điều trên đều kiểm được: toàn bộ mã nằm trên GitHub (giấy phép GPLv3), ai cũng đọc và tự dựng được.",
    countsLead: "Trang web này chỉ đếm lượt xem.",
    countsText:
      " Trang không dùng cookie và không nhận diện bạn. Số đếm nằm ở Vercel, nơi đặt trang.",
  },
  measured: {
    eyebrow: "Đo được",
    title: "Nói có sách,",
    titleTail: " mách có chứng",
    lead: "Mỗi thay đổi trong mã phải qua bộ kiểm thử quy tắc gõ. Trước mỗi bản phát hành, Dấu còn gõ thử trong Safari, Chrome và VS Code lúc máy đang bận. Con số nào dưới đây cũng ghi kèm điều kiện đo.",
    appCountText:
      "ứng dụng đã gõ thử: {verified} gõ đúng, {suggested} nên bật gạch chân, {unverified} chưa đạt.",
    appCountLink: "Xem danh sách tương thích",
    barLabel:
      "{total} ứng dụng đã gõ thử: {verified} gõ đúng khi thay tại chỗ, {suggested} đề xuất gạch chân, {unverified} chưa đạt.",
    verifiedLegendTitle: "Gõ đúng khi thay tại chỗ",
    verifiedLegendText:
      "Thay tại chỗ gõ đúng nên không cần gạch chân. Tên các ứng dụng nằm ở mục “Vì sao có Dấu”.",
    suggestedLegendTitle: "Đề xuất gạch chân",
    suggestedLegendText:
      "Ở {apps}, thay tại chỗ còn gõ sai nhưng gạch chân gõ đúng, nên Dấu gắn nhãn “Đề xuất”.",
    unverifiedLegendTitle: "Chưa đạt",
    unverifiedReasons: {
      "Google Docs": "thay tại chỗ còn gõ sai.",
    },
    casesPlaceholder: "[số bài kiểm thử]",
    casesText:
      "bài kiểm thử quy tắc gõ Telex, VNI và Telex đơn giản, chạy lại sau mỗi thay đổi trong mã.",
    rssText: "là bộ nhớ bộ gõ dùng khi máy đang bận, đo trong lượt gõ thử trước bản phát hành.",
    rssNote: "Đo ngày {date} trên {machine}, bản {build}.",
    machine: "máy {chip}, macOS {macOS}",
  },
  faq: {
    eyebrow: "Hỏi đáp",
    title: "Câu hỏi thường gặp",
    free: {
      q: "Dấu có miễn phí không?",
      a: "Có. Dấu hoàn toàn miễn phí và là mã nguồn mở theo giấy phép GPLv3. Dấu không có bản trả phí, cũng không có quảng cáo.",
    },
    data: {
      q: "Dấu có thu thập những gì tôi gõ không?",
      a: "Không. Bộ gõ Dấu không có quyền vào Internet: macOS chặn mọi kết nối của nó, nên chữ bạn gõ không ra khỏi máy. Ứng dụng Dấu chỉ vào Internet để kiểm tra và tải bản cập nhật. Dấu không gửi số liệu sử dụng nào. Báo lỗi chỉ rời máy khi chính bạn mở và gửi nó.",
    },
    permissions: {
      q: "Có cần cấp quyền gì không?",
      a: "Không, Dấu không cần quyền Trợ năng (Accessibility). Lần đầu bật Dấu, macOS có thể hỏi “Cho phép “Dấu” bật “Dấu”?” (Allow “Dấu” to enable “Dấu”?), vì bộ gõ nào cũng nhận mọi phím bạn gõ. Khi đó bạn bấm **Cho phép** (Allow).",
      dialogLabel: "Minh hoạ: hộp thoại Cho phép “Dấu” bật “Dấu”? với nút Cho phép được tô sáng",
      dialogTitle: "Cho phép “Dấu” bật “Dấu”?",
      dialogAllow: "Cho phép",
    },
    builtIn: {
      q: "Khác gì bộ gõ tiếng Việt có sẵn của macOS?",
      aBefore:
        "Bộ gõ có sẵn đưa từ đang gõ vào ứng dụng kèm nét gạch chân, tới khi bạn gõ dấu cách mới chốt. Dấu thay chữ ngay tại chỗ, nên chữ chốt ngay khi bạn gõ, không có nét gạch chân. Mục ",
      aLink: "Một chữ “Việt”, ba lối vào",
      aAfter: " so ba cách này trên cùng một chữ.",
      verified: "Đã gõ thử và gõ đúng trong {count} ứng dụng trên macOS {macOS}: {apps}.",
    },
    switching: {
      q: "Tôi đang dùng bộ gõ khác, chuyển sang thế nào?",
      a: "Bạn cứ cài Dấu như bình thường. Một bộ gõ giả lập phím đang chạy có thể nhận phím trước Dấu, làm chữ ra sai. Lần đầu mở, Dấu phát hiện bộ gõ như vậy và hướng dẫn bạn tắt nó. Bộ gõ đã cài mà không chạy, hay bộ gõ có sẵn của macOS, thì không ảnh hưởng gì.",
    },
    skipped: {
      q: "Vì sao Dấu không có gõ tắt, viết hoa đầu câu hay chuyển mã?",
      intro:
        "Một số việc macOS đã làm sẵn, số khác sẽ làm bộ gõ nặng thêm, nên Dấu không làm. Nếu bạn đã quen dùng chúng ở bộ gõ khác, đây là cách thay:",
      items: [
        {
          term: "Gõ tắt (macro):",
          text: "dùng Thay thế văn bản… (Text Replacements…) trong Cài đặt hệ thống › Bàn phím (System Settings › Keyboard).",
        },
        {
          term: "Viết hoa đầu câu:",
          text: "bật Tự động viết hoa chữ cái đầu từ (Capitalize words automatically) của macOS.",
        },
        {
          term: "Tự đổi Việt/Anh theo ứng dụng:",
          text: "bật Tự động chuyển sang nguồn đầu vào của tài liệu (Automatically switch to a document’s input source), mỗi cửa sổ sẽ nhớ nguồn đầu vào riêng.",
        },
        {
          term: "Bảng mã cũ, công cụ chuyển mã:",
          text: "Dấu chỉ gõ ra Unicode chuẩn, không chuyển mã.",
        },
        {
          term: "Phím chuyển riêng, biểu tượng riêng, âm thanh khi chuyển:",
          text: "Dấu dùng phím tắt và biểu tượng nguồn đầu vào của macOS.",
        },
        { term: "Thống kê gõ phím:", text: "Dấu không ghi lại những gì bạn gõ." },
      ],
    },
    vni: {
      q: "Gõ VNI, sao chữ số lại thành dấu?",
      a: "Ở kiểu gõ VNI, các chữ số là phím dấu. Chữ số gõ ngay sau một âm tiết tiếng Việt sẽ thành dấu: {markKeys} ra {mark}. Muốn giữ chữ số, bạn gõ nó hai lần: {digitKeys} ra {digit}. Chữ số đứng riêng, như {standalone}, giữ nguyên.",
    },
    cannotChoose: {
      q: "Vì sao một ứng dụng không chọn được Dấu?",
      a: "Ứng dụng đó có thể còn giữ danh sách nguồn đầu vào cũ, từ trước khi cài Dấu. Bạn đăng xuất một lần bằng menu Apple › Đăng xuất (Apple menu › Log Out), rồi đăng nhập lại. Sau khi đăng nhập, các ứng dụng đọc lại danh sách này. Chỉ thoát rồi mở lại ứng dụng thì chưa đủ.",
    },
    uninstall: {
      q: "Gỡ Dấu thế nào?",
      a: "Mở Dấu, rồi bấm Gỡ cài đặt… ở mục Cập nhật & hỗ trợ. Dấu mở sẵn danh sách Nguồn đầu vào (Input Sources) trong Cài đặt hệ thống (System Settings). Bạn chọn “Dấu – Tiếng Việt” (Dấu – Vietnamese) rồi bấm “–”. Khi Dấu đã ra khỏi danh sách, Dấu tự chuyển bộ gõ và chính ứng dụng vào Thùng rác (Trash) rồi thoát. Nếu bạn không bấm “–”, Dấu không gỡ gì cả. Cài bằng Homebrew thì cũng gỡ theo cách này, vì lệnh brew uninstall chỉ xoá Dau.app.",
    },
  },
  download: {
    name: "Dấu {version}",
    versionPlaceholder: "[phiên bản]",
    datePlaceholder: "[ngày phát hành]",
    sizePlaceholder: "[dung lượng]",
    sizeValue: "{size} MB",
    requirements:
      "Dành cho macOS 14 trở lên. Đã gõ thử trên macOS 27 (Apple silicon) và macOS 15 (Intel).",
    betaFirst:
      "Đây là bản beta đầu tiên của Dấu {version}. Mỗi khi bạn mở Dấu, Dấu kiểm tra bản cập nhật, nhiều nhất mỗi ngày một lần, và hỏi ý bạn trước khi cài. Bản chính thức sẽ đến sau.",
    beta: "Đây là bản beta thứ {beta} của Dấu {version}. Mỗi khi bạn mở Dấu, Dấu kiểm tra bản cập nhật, nhiều nhất mỗi ngày một lần, và hỏi ý bạn trước khi cài. Bản chính thức sẽ đến sau.",
    dmg: "Tải về (.dmg)",
    history: "Lịch sử phiên bản",
    homebrewTitle: "Hoặc cài bằng Homebrew",
    homebrewCopy: "Sao chép",
    homebrewCopyLabel: "Sao chép lệnh Homebrew",
    homebrewCopied: "Đã sao chép lệnh Homebrew",
    checksumLabel: "SHA-256",
    checksumPlaceholder: "[mã kiểm tra]",
    fileNamePlaceholder: "[tên tệp]",
    checksumCopyLabel: "Sao chép lệnh kiểm tra SHA-256",
    checksumCopied: "Đã sao chép lệnh kiểm tra SHA-256",
    verifiableTitle: "Minh bạch từ mã nguồn tới bản cài",
    verifiableText:
      "Bản cài do GitHub Actions dựng tự động từ chính mã nguồn công khai. Mỗi bản cập nhật đều mang chữ ký số để Dấu kiểm trước khi cài. Muốn chắc tệp tải về còn nguyên vẹn, bạn dán lệnh dưới đây vào Terminal rồi so dãy ký tự nó in ra với mã SHA-256 ở trên. Lệnh tìm tệp trong thư mục Tải về (Downloads).",
    firstOpenTitle: "Mở Dấu lần đầu",
    firstOpenIntro:
      "Dấu đang dùng tài khoản Apple Developer miễn phí nên chưa được Apple xác nhận (notarize). Vì vậy, khi bạn mở Dấu lần đầu sau khi kéo vào thư mục Ứng dụng, macOS sẽ chặn lại. Bạn chỉ cần cho phép một lần, qua ba bước:",
    firstOpenPrepareLabel: "Chuẩn bị",
    firstOpenPrepare: "Mở tệp .dmg vừa tải rồi kéo **Dấu** vào thư mục Ứng dụng (Applications).",
    firstOpenSteps: [
      "Mở Dấu trong thư mục Ứng dụng (Applications). macOS báo “Dấu” chưa được mở (“Dấu” Not Opened): bấm **Xong** (Done).",
      "Mở **Cài đặt hệ thống › Quyền riêng tư & Bảo mật** (System Settings › Privacy & Security). Ở mục **Bảo mật** (Security), cạnh dòng “Dấu” đã bị chặn để bảo vệ máy Mac của bạn (“Dấu” was blocked to protect your Mac), bấm **Vẫn mở** (Open Anyway).",
      "Ở hộp thoại **Mở “Dấu”?** (Open “Dấu”?), bấm **Vẫn mở** (Open Anyway), rồi xác nhận bằng Touch ID hoặc tên và mật khẩu của quản trị viên.",
    ],
    firstOpenArt: {
      trash: "Chuyển vào Thùng rác",
      done: "Xong",
      openAnyway: "Vẫn mở",
      prepare: {
        label: "Minh hoạ: cửa sổ của tệp .dmg với biểu tượng Dấu, mũi tên và thư mục Applications",
        folder: "Applications",
      },
      notOpened: {
        label: "Minh hoạ: hộp thoại “Dấu” chưa được mở, nút Xong được tô sáng",
        title: "“Dấu” chưa được mở",
      },
      settings: {
        label:
          "Minh hoạ: trang Quyền riêng tư & Bảo mật trong Cài đặt hệ thống, mục Bảo mật, dòng “Dấu” đã bị chặn với nút Vẫn mở được tô sáng",
        windowTitle: "Quyền riêng tư & Bảo mật",
        security: "Bảo mật",
        blocked: "“Dấu” đã bị chặn để bảo vệ máy Mac của bạn.",
        allowFrom: "Cho phép các ứng dụng từ",
      },
      confirm: {
        label:
          "Minh hoạ: hộp thoại Mở “Dấu”? với nút Vẫn mở được tô sáng, và lời nhắc xác nhận bằng Touch ID hoặc mật khẩu",
        title: "Mở “Dấu”?",
        touchId: "Touch ID",
        or: "hoặc",
      },
    },
    firstOpenHomebrew:
      "Bản cài bằng Homebrew cũng là bản này, nên lần mở đầu cũng cần ba bước trên.",
    otherDeviceBefore: "Đang xem trên điện thoại hay máy Windows? Dấu chỉ chạy trên máy Mac. Hãy ",
    otherDeviceLink: "sao chép liên kết",
    otherDeviceAfter: " để mở lại trên máy Mac.",
  },
  contribute: {
    eyebrow: "Góp sức",
    title: "Cho Dấu thêm",
    titleTail: " tròn\u00a0vành\u00a0rõ\u00a0chữ",
    lead: "Dấu là dự án mã nguồn mở do một người làm. Nếu Dấu có ích cho bạn, xin góp một tay theo cách bạn thấy hợp.",
    handTitle: "Góp công",
    reportTitle: "Báo lỗi",
    reportText:
      "Gặp ứng dụng gõ sai chữ hay Dấu gõ sai một từ, bạn mở Dấu › Cập nhật & hỗ trợ › Báo lỗi… Mỗi lần báo lỗi là thêm một chữ đúng cho mọi người.",
    betaTitle: "Dùng thử bản beta",
    betaText:
      "Ở kênh Beta, bạn nhận bản mới sớm nhất. Gặp chỗ nào chưa ổn, bạn báo lại để bản chính thức tốt hơn.",
    codeTitle: "Góp mã nguồn",
    codeText:
      "Mã nguồn của Dấu nằm trên GitHub, theo giấy phép GPLv3. Bạn có thể đọc, góp ý và gửi thay đổi.",
    shareTitle: "Giới thiệu cho người quen",
    shareText: "Gửi trang này cho bạn bè và đồng nghiệp hoặc tặng Dấu một ngôi sao trên GitHub.",
    donateEyebrow: "Ủng hộ",
    donateTitle: "Của ít, lòng nhiều",
    donateText:
      "Dấu hoàn toàn miễn phí: không bản trả phí, không khoá tính năng, không quảng cáo. Nếu Dấu đã giúp bạn gõ tiếng Việt nhẹ nhàng hơn, bạn có thể gửi lời cảm ơn bằng một khoản ủng hộ. Khoản đó đến thẳng người làm Dấu, và một phần dùng cho chi phí của dự án.",
    goalLabel: "Mục tiêu đầu tiên",
    goalRaising: "Đang gây quỹ",
    goalFunded: "Đã đủ, đăng ký ngày ",
    goalTitle: "Tài khoản Apple Developer (99 USD/năm)",
    goalText:
      "Có tài khoản này, Dấu sẽ được Apple xác nhận (notarize). Ai tải Dấu về cũng mở được ngay, không phải qua ba bước ở mục Tải về.",
    abroadLabel: "Từ nước ngoài",
    sponsorsButton: "Ủng hộ người làm Dấu qua GitHub Sponsors",
    sponsorsNote: "GitHub Sponsors nhận thẻ quốc tế và PayPal.",
    vietQRTitle: "Chuyển khoản trong nước bằng VietQR",
    vietQRIntro:
      "Bạn chọn số tiền, mã QR sẽ mang sẵn số tiền đó. Sau đó bạn quét mã bằng ứng dụng ngân hàng.",
    amountLegend: "Số tiền",
    amountLabel: "Hoặc nhập số tiền khác (₫)",
    amountPlaceholder: "Ví dụ: 75.000",
    amountHint: "Chưa chọn số tiền thì bạn nhập trong ứng dụng ngân hàng.",
    nameLabel: "Tên muốn hiện trong lời cảm ơn (không bắt buộc)",
    namePlaceholder: "Ví dụ: Nguyễn An",
    nameHint:
      "Ngân hàng chỉ nhận chữ không dấu, nên tên sẽ được ghi không dấu trong nội dung chuyển khoản. Để trống thì Dấu không nêu tên bạn, kể cả tên chủ tài khoản.",
    vietQRAlt: "Mã VietQR để chuyển khoản",
    vietQRDownload: "Tải mã QR",
    vietQRSave: "Lưu mã QR thành ảnh",
    vietQRSaveHint: "Sau khi lưu: mở ứng dụng ngân hàng, chọn quét mã QR rồi chọn ảnh vừa lưu.",
    seasonChristmas: "Giáng sinh an lành. Cùng gõ tiếng Việt cho trọn từng dấu.",
    seasonNewYear: "Chúc mừng năm mới! Năm mới gõ tiếng Việt cho trọn từng dấu.",
    seasonTet: "Chúc mừng năm mới! Xuân này, mong tiếng Việt của bạn trọn từng dấu.",
    vietQRRecipient: "Người nhận",
    vietQRBank: "Ngân hàng",
    vietQRAmount: "Số tiền",
    vietQRAmountNone: "Bạn nhập trong ứng dụng ngân hàng",
    vietQRMemo: "Nội dung chuyển khoản",
    vietQRMemoNone: "Để trống",
    vietQRFoot:
      "Trình duyệt của bạn tạo mã ngay trên máy. Số tiền và tên bạn nhập không gửi đi đâu.",
    thanksTitle: "Ăn quả nhớ kẻ trồng cây",
    thanksText: "Xin cảm ơn những người đã ủng hộ Dấu.",
    supportersLabel: "Người ủng hộ",
    consent: "Dấu không ghi số tiền và không xếp hạng người ủng hộ.",
    expensesTitle: "Khoản đã chi",
    expensesDate: "Ngày",
    expensesItem: "Khoản chi",
    expensesAmount: "Số tiền",
  },
  footer: {
    tagline: "Bộ gõ tiếng Việt cho macOS. Mã nguồn mở theo giấy phép GPLv3.",
    label: "Liên kết cuối trang",
    source: "Mã nguồn",
    issues: "Báo lỗi",
    history: "Lịch sử phiên bản",
    uninstall: "Hướng dẫn gỡ cài đặt",
    donate: "Ủng hộ dự án",
  },
  motion: {
    pause: "Tạm dừng hình động",
    play: "Chạy hình động",
  },
  notFound: {
    title: "Không tìm thấy trang này",
    text: "Địa chỉ này không có trang nào.",
    home: "Về trang chủ Dấu",
  },
};

export type Messages = typeof vi;
