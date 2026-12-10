cask "offlane" do
  version "1.3.3"
  sha256 "3dd76e208b0b23d3fe1b3110aef2a47ac3ead96e41bfaf138ee24f76acc248a3"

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
