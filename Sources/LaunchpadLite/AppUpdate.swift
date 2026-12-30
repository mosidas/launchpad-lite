import Foundation
import Sparkle

/// 配布した版(Info.plist の版が 0.0.0 でない .app)だけを更新の対象にする。
/// 手元でビルドした版と `swift run` は、作業中のコードを配布の版で置き換えないため対象から外す。
func canUpdate(version: String?) -> Bool {
  guard let version else { return false }
  return version != "0.0.0"
}

/// 新しい版の確認・ダウンロード・入れ替えをする Sparkle の窓口。更新の対象でない版では nil。
@MainActor
func makeUpdaterController() -> SPUStandardUpdaterController? {
  let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
  guard canUpdate(version: version) else { return nil }
  return SPUStandardUpdaterController(
    startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
}
