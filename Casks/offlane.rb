cask "offlane" do
  arch arm: "arm64", intel: "x64"

  version "1.0.0"
  sha256 arm:   "0000000000000000000000000000000000000000000000000000000000000000",
         intel: "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/vkhq/offlane-app/releases/download/v#{version}/Offlane-#{version}-mac-#{arch}.zip"
  name "Offlane"
  desc "Offline file tools: PDF, image, video, audio and more"
  homepage "https://github.com/vkhq/offlane-app"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :ventura"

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
