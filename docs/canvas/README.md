# Bản chụp canvas thiết kế

Ảnh chụp các artboard trên mọi trang của canvas mockup, để xem thiết kế đã duyệt mà không cần mở canvas trên claude.ai. Canvas vẫn là nơi sửa thiết kế (`Apps/Dau/CLAUDE.md`); thư mục này chỉ là bản chụp, sinh bằng `scripts/design/render-canvas.sh`, không sửa tay.

- `*.png`: ảnh chụp từng artboard.
- `src/*.dc.html`: nguồn của artboard (nội dung, câu chữ chính xác); đọc file này thay cho canvas.
- `canvas.json`: vị trí, kích thước và tiêu đề các artboard.

## Thiết lập Dấu

- [Thiết lập Dấu – bước 1: tắt bộ gõ cũ](OnboardingConflict.png) · [nguồn](src/OnboardingConflict.dc.html)
- [Thiết lập Dấu – trước bước 1: chuyển Dấu vào Applications (bản không phải bản chủ, bộ gõ chưa cài)](OnboardingMoveToApplications.png) · [nguồn](src/OnboardingMoveToApplications.dc.html)
- [Thiết lập Dấu – bước 2: bật Dấu](OnboardingEnable.png) · [nguồn](src/OnboardingEnable.dc.html)
- [Thiết lập Dấu – bước 2: không đọc được phím tắt, có nguồn tiếng Việt khác](OnboardingEnableNotes.png) · [nguồn](src/OnboardingEnableNotes.dc.html)
- [Thiết lập Dấu – bước 2: chưa cài được](OnboardingEnableError.png) · [nguồn](src/OnboardingEnableError.dc.html)
- [Thiết lập Dấu – bước 2: chờ bấm Allow](OnboardingEnableWaiting.png) · [nguồn](src/OnboardingEnableWaiting.dc.html)
- [Thiết lập Dấu – bước 2: chưa bật được](OnboardingEnableFailed.png) · [nguồn](src/OnboardingEnableFailed.dc.html)
- [Thiết lập Dấu – bước 2: đã bật](OnboardingEnableDone.png) · [nguồn](src/OnboardingEnableDone.dc.html)
- [Thiết lập Dấu – bước 2: đã bật, chưa có phím tắt](OnboardingEnableDoneNoShortcut.png) · [nguồn](src/OnboardingEnableDoneNoShortcut.dc.html)
- [Thiết lập Dấu – bước 3: chọn kiểu gõ](Onboarding.png) · [nguồn](src/Onboarding.dc.html)
- [Thiết lập Dấu – bước 3: Dấu chưa là nguồn đang dùng](OnboardingNotSelected.png) · [nguồn](src/OnboardingNotSelected.dc.html)

## Cài đặt

- [Cài đặt – Gõ phím](SettingsTyping.png) · [nguồn](src/SettingsTyping.dc.html)
- [Cài đặt – Thông minh](SettingsSmart.png) · [nguồn](src/SettingsSmart.dc.html)
- [Cài đặt – Ứng dụng](SettingsApps.png) · [nguồn](src/SettingsApps.dc.html)
- [Cài đặt – Cập nhật & hỗ trợ](SettingsAbout.png) · [nguồn](src/SettingsAbout.dc.html)
- [Cài đặt – Cập nhật & hỗ trợ (bản phát triển)](SettingsAboutDev.png) · [nguồn](src/SettingsAboutDev.dc.html)
- [Cài đặt – tìm không có kết quả](SettingsSearchEmpty.png) · [nguồn](src/SettingsSearchEmpty.dc.html)
- [Cài đặt – Gõ phím, chưa đặt phím tắt](SettingsTypingNoShortcut.png) · [nguồn](src/SettingsTypingNoShortcut.dc.html)
- [Cài đặt – Gõ phím, không đọc được phím tắt](SettingsTypingShortcutUnknown.png) · [nguồn](src/SettingsTypingShortcutUnknown.dc.html)

## Thông minh

- [Thông minh – mở “Nâng cao”](SettingsSmartAdvanced.png) · [nguồn](src/SettingsSmartAdvanced.dc.html)

## Ứng dụng

- [Ứng dụng – đang chọn một quy tắc](SettingsAppsSelected.png) · [nguồn](src/SettingsAppsSelected.dc.html)
- [Ứng dụng – chưa có quy tắc riêng](SettingsAppsEmpty.png) · [nguồn](src/SettingsAppsEmpty.dc.html)
- [Ứng dụng – thêm quy tắc](SettingsAppsAdd.png) · [nguồn](src/SettingsAppsAdd.dc.html)
- [Ứng dụng – thêm quy tắc, chưa chọn](SettingsAppsAddEmpty.png) · [nguồn](src/SettingsAppsAddEmpty.dc.html)

## Cập nhật & hỗ trợ

- [Cập nhật & hỗ trợ – cuộn xuống: Người ủng hộ](SettingsAboutSupporters.png) · [nguồn](src/SettingsAboutSupporters.dc.html)

## Trạng thái

- [Trạng thái – Dấu chưa được bật](SettingsNotEnabled.png) · [nguồn](src/SettingsNotEnabled.dc.html)
- [Trạng thái – bộ gõ trên máy đã bị thay](SettingsTampered.png) · [nguồn](src/SettingsTampered.dc.html)
- [Trạng thái – chế độ tối](SettingsDark.png) · [nguồn](src/SettingsDark.dc.html)

## Banner “Dấu chưa được bật”

- [Banner “Dấu chưa được bật” – sau khi bấm Bật lại](SettingsBannerStates.png) · [nguồn](src/SettingsBannerStates.dc.html)

## Khác

- [Xác nhận quay về / gỡ cài đặt](ConfirmDialogs.png) · [nguồn](src/ConfirmDialogs.dc.html)
- [Menu nguồn đầu vào (hệ thống vẽ)](Main.png) · [nguồn](src/Main.dc.html)
- [Khi gõ trong ứng dụng](TypingStates.png) · [nguồn](src/TypingStates.dc.html)
- [Ảnh chia sẻ Open Graph 1200×630](OgImage.png) · [nguồn](src/OgImage.dc.html)
- [Ảnh xem trước GitHub 1280×640](GithubPreview.png) · [nguồn](src/GithubPreview.dc.html)
- [Cửa sổ ảnh đĩa DMG (bản phát hành)](DmgWindow.png) · [nguồn](src/DmgWindow.dc.html)
- [Hero](WebsiteHero.png) · [nguồn](src/WebsiteHero.dc.html)
- [Cửa sổ MacBook 1440 × 800 · Hero](WebsiteFirstScreen.png) · [nguồn](src/WebsiteFirstScreen.dc.html)
- [Máy Windows · Hero](WebsiteHeroOther.png) · [nguồn](src/WebsiteHeroOther.dc.html)
- [Hình động đã tạm dừng · Hero](WebsiteHeroPaused.png) · [nguồn](src/WebsiteHeroPaused.dc.html)
- [Buổi trưa · Hero](WebsiteHeroNoon.png) · [nguồn](src/WebsiteHeroNoon.dc.html)
- [Buổi chiều · Hero](WebsiteHeroAfternoon.png) · [nguồn](src/WebsiteHeroAfternoon.dc.html)
- [Buổi tối · Hero](WebsiteHeroEvening.png) · [nguồn](src/WebsiteHeroEvening.dc.html)
- [Đêm khuya · Hero](WebsiteHeroLate.png) · [nguồn](src/WebsiteHeroLate.dc.html)
- [Giáng sinh · Hero](WebsiteHeroChristmas.png) · [nguồn](src/WebsiteHeroChristmas.dc.html)
- [Tết Dương lịch · Hero](WebsiteHeroNewYear.png) · [nguồn](src/WebsiteHeroNewYear.dc.html)
- [Tết Nguyên đán · Hero](WebsiteHeroTet.png) · [nguồn](src/WebsiteHeroTet.dc.html)
- [Không có JS · Hero](WebsiteHeroNoScript.png) · [nguồn](src/WebsiteHeroNoScript.dc.html)
- [Cách hoạt động](WebsiteWhy.png) · [nguồn](src/WebsiteWhy.dc.html)
- [Đang cuộn tới phím e thứ hai · Cách hoạt động](WebsiteWhyScrolling.png) · [nguồn](src/WebsiteWhyScrolling.dc.html)
- [Trình duyệt đời cũ, giảm chuyển động · Cách hoạt động](WebsiteWhyCards.png) · [nguồn](src/WebsiteWhyCards.dc.html)
- [Ứng dụng đã gõ thử](WebsiteMeasured.png) · [nguồn](src/WebsiteMeasured.dc.html)
- [Gõ thử](WebsiteTests.png) · [nguồn](src/WebsiteTests.dc.html)
- [Quyền riêng tư](WebsitePrivacy.png) · [nguồn](src/WebsitePrivacy.dc.html)
- [Bắt đầu](WebsiteStart.png) · [nguồn](src/WebsiteStart.dc.html)
- [Cách gõ dấu](WebsiteTypingTable.png) · [nguồn](src/WebsiteTypingTable.dc.html)
- [VNI · Cách gõ dấu](WebsiteTypingTableVni.png) · [nguồn](src/WebsiteTypingTableVni.dc.html)
- [Cài đặt](WebsiteApp.png) · [nguồn](src/WebsiteApp.dc.html)
- [Hỏi đáp](WebsiteFaq.png) · [nguồn](src/WebsiteFaq.dc.html)
- [Câu về quyền mở · Hỏi đáp](WebsiteFaqStates.png) · [nguồn](src/WebsiteFaqStates.dc.html)
- [Góp sức](WebsiteContribute.png) · [nguồn](src/WebsiteContribute.dc.html)
- [Giáng sinh · Góp sức](ContributeChristmas.png) · [nguồn](src/ContributeChristmas.dc.html)
- [Tết Dương lịch · Góp sức](ContributeNewYear.png) · [nguồn](src/ContributeNewYear.dc.html)
- [Tết Nguyên đán · Góp sức](ContributeTet.png) · [nguồn](src/ContributeTet.dc.html)
- [Chân trang](WebsiteFooter.png) · [nguồn](src/WebsiteFooter.dc.html)
- [Hero · điện thoại](WebsiteHeroMobile.png) · [nguồn](src/WebsiteHeroMobile.dc.html)
- [Cách hoạt động · điện thoại](WebsiteWhyMobile.png) · [nguồn](src/WebsiteWhyMobile.dc.html)
- [Ứng dụng đã gõ thử · điện thoại](WebsiteMeasuredMobile.png) · [nguồn](src/WebsiteMeasuredMobile.dc.html)
- [Gõ thử · điện thoại](WebsiteTestsMobile.png) · [nguồn](src/WebsiteTestsMobile.dc.html)
- [Quyền riêng tư · điện thoại](WebsitePrivacyMobile.png) · [nguồn](src/WebsitePrivacyMobile.dc.html)
- [Bắt đầu · điện thoại](WebsiteStartMobile.png) · [nguồn](src/WebsiteStartMobile.dc.html)
- [Cách gõ dấu · điện thoại](WebsiteTypingTableMobile.png) · [nguồn](src/WebsiteTypingTableMobile.dc.html)
- [Cài đặt · điện thoại](WebsiteAppMobile.png) · [nguồn](src/WebsiteAppMobile.dc.html)
- [Hỏi đáp · điện thoại](WebsiteFaqMobile.png) · [nguồn](src/WebsiteFaqMobile.dc.html)
- [Câu về quyền mở · Hỏi đáp · điện thoại](WebsiteFaqStatesMobile.png) · [nguồn](src/WebsiteFaqStatesMobile.dc.html)
- [Góp sức · điện thoại](WebsiteContributeMobile.png) · [nguồn](src/WebsiteContributeMobile.dc.html)
- [Tết Nguyên đán · Góp sức · điện thoại](ContributeTetMobile.png) · [nguồn](src/ContributeTetMobile.dc.html)
- [Chân trang · điện thoại](WebsiteFooterMobile.png) · [nguồn](src/WebsiteFooterMobile.dc.html)
- [Trang hiện sau khi bấm Tải về](WebsiteDownloading.png) · [nguồn](src/WebsiteDownloading.dc.html)
- [Đường đi của một phím (N3, N2)](ModelKeyFlow.png) · [nguồn](src/ModelKeyFlow.dc.html)
- [Trang chủ · máy tính](WebsiteHome.png) · [nguồn](src/WebsiteHome.dc.html)
- [Trang chủ · điện thoại](WebsiteHomeMobile.png) · [nguồn](src/WebsiteHomeMobile.dc.html)
- [Thanh điều hướng](WebsiteTopBar.png) · [nguồn](src/WebsiteTopBar.dc.html)
- [So với bộ gõ có sẵn](WebsiteCompare.png) · [nguồn](src/WebsiteCompare.dc.html)
- [Hai điều khác biệt](WebsiteFeatures.png) · [nguồn](src/WebsiteFeatures.dc.html)
- [Ứng dụng của bạn](WebsiteAppSearch.png) · [nguồn](src/WebsiteAppSearch.dc.html)
- [Tìm Zalo · Ứng dụng của bạn](WebsiteAppSearchRight.png) · [nguồn](src/WebsiteAppSearchRight.dc.html)
- [Tìm Word · Ứng dụng của bạn](WebsiteAppSearchMixed.png) · [nguồn](src/WebsiteAppSearchMixed.dc.html)
- [Tìm Google Docs · Ứng dụng của bạn](WebsiteAppSearchUnderline.png) · [nguồn](src/WebsiteAppSearchUnderline.dc.html)
- [Quyền riêng tư](WebsitePrivacyPromise.png) · [nguồn](src/WebsitePrivacyPromise.dc.html)
- [Tải về](WebsiteGetDau.png) · [nguồn](src/WebsiteGetDau.dc.html)
- [Cách cài khác đang mở · Tải về](WebsiteGetDauOpen.png) · [nguồn](src/WebsiteGetDauOpen.dc.html)
- [Máy Windows · Tải về](WebsiteGetDauOther.png) · [nguồn](src/WebsiteGetDauOther.dc.html)
- [Điện thoại · Tải về](WebsiteGetDauPhone.png) · [nguồn](src/WebsiteGetDauPhone.dc.html)
- [Góp sức](WebsiteGetInvolved.png) · [nguồn](src/WebsiteGetInvolved.dc.html)
- [Trang Cách hoạt động](WebsiteHowItWorks.png) · [nguồn](src/WebsiteHowItWorks.dc.html)
- [Trang Hướng dẫn](WebsiteGuide.png) · [nguồn](src/WebsiteGuide.dc.html)
- [Trang Quyền riêng tư](WebsitePrivacyPage.png) · [nguồn](src/WebsitePrivacyPage.dc.html)
- [Trang Góp sức](WebsiteSupport.png) · [nguồn](src/WebsiteSupport.dc.html)

## Gỡ cài đặt

- [Gỡ cài đặt – xác nhận khi Dấu không có trong nguồn đầu vào](UninstallConfirmNotListed.png) · [nguồn](src/UninstallConfirmNotListed.dc.html)
- [Gỡ cài đặt – bỏ Dấu khỏi nguồn đầu vào](UninstallRemoveSource.png) · [nguồn](src/UninstallRemoveSource.dc.html)
- [Gỡ cài đặt – xong (trái: gỡ trọn; phải: không chuyển được ứng dụng)](UninstallDone.png) · [nguồn](src/UninstallDone.dc.html)

## Nhận diện

- [Nhận diện – hướng dẫn thương hiệu](BrandGuide.png) · [nguồn](src/BrandGuide.dc.html)
- [Nhận diện – biểu tượng ứng dụng](AppIcon.png) · [nguồn](src/AppIcon.dc.html)
- [Nhận diện – nơi hình đại diện xuất hiện](BrandInUse.png) · [nguồn](src/BrandInUse.dc.html)
- [Nhận diện – biểu tượng trong hệ thống](MenuBarIcons.png) · [nguồn](src/MenuBarIcons.dc.html)
- [Nhận diện – biểu tượng bản phát triển](AppIconDev.png) · [nguồn](src/AppIconDev.dc.html)

## Báo ứng dụng gõ lỗi

- [Báo ứng dụng gõ lỗi – cửa sổ](ReportWindow.png) · [nguồn](src/ReportWindow.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, đang đọc lỗi](ReportWindowLoading.png) · [nguồn](src/ReportWindowLoading.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, đọc nhật ký quá lâu](ReportWindowTimeout.png) · [nguồn](src/ReportWindowTimeout.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, không có lỗi](ReportWindowEmpty.png) · [nguồn](src/ReportWindowEmpty.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, không đọc được nhật ký](ReportWindowUnreadable.png) · [nguồn](src/ReportWindowUnreadable.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, báo lỗi dài](ReportWindowLong.png) · [nguồn](src/ReportWindowLong.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, đã mở GitHub](ReportWindowOpened.png) · [nguồn](src/ReportWindowOpened.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, đóng khi chưa mở GitHub](ReportWindowDiscard.png) · [nguồn](src/ReportWindowDiscard.dc.html)
- [Báo ứng dụng gõ lỗi – cửa sổ, quá dài kể cả khi bỏ nhật ký](ReportWindowTooLong.png) · [nguồn](src/ReportWindowTooLong.dc.html)

## Thanh menu

- [Thanh menu – menu Dấu (bản phát hành)](AppMenu.png) · [nguồn](src/AppMenu.dc.html)
- [Thanh menu – menu Trợ giúp](AppMenuHelp.png) · [nguồn](src/AppMenuHelp.dc.html)

## Bảng About

- [Bảng About – bản phát hành](AboutPanel.png) · [nguồn](src/AboutPanel.dc.html)
- [Bảng About – bản phát triển](AboutPanelDev.png) · [nguồn](src/AboutPanelDev.dc.html)

## Trang 404

- [Trang 404 – hai ngôn ngữ cùng lúc (Website, quy tắc chung)](NotFound.png) · [nguồn](src/NotFound.dc.html)

