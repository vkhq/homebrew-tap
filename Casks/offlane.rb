cask "offlane" do
  version "1.2.1"
  sha256 "a686c6564108115feb4bd6843567935a8d090451c2c86622cc4dec5bb9f15c8d"

  url "https://github.com/vkhq/offlane-app/releases/download/v#{version}/Offlane-#{version}-mac-arm64.zip"
  name "Offlane"
  desc "Offline file tools: PDF, image, video, audio and more"
  homepage "https://github.com/vkhq/offlane-app"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Offlane.app"

  uninstall launchctl: "app.offlane.desktop.core",
            quit:      "app.offlane.desktop"

  zap trash: [
    "~/Library/Application Support/Offlane",
    "~/Library/Caches/app.offlane.desktop",
    "~/Library/Caches/app.offlane.desktop.ShipIt",
    "~/Library/Caches/offlane-helper",
    "~/Library/HTTPStorages/app.offlane.desktop",
    "~/Library/Logs/Offlane",
    "~/Library/Preferences/app.offlane.desktop.plist",
    "~/Library/Preferences/app.offlane.launcher.plist",
    "~/Library/Saved Application State/app.offlane.desktop.savedState",
  ]
end
