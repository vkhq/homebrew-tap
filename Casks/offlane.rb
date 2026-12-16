cask "offlane" do
  version "1.12.0"
  sha256 "39daa8012fb9d4ce2ec383e5b32d49863d2fc2acc805399a5f7242d9b33e07bd"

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

  # brew updates or removes Offlane only once it is quit: while any part of
  # it runs, brew stops with the reason and nothing is touched. The person
  # opens the new copy, so macOS's first-open question, if it has one, comes
  # in front. The script is written beside the installed copy and run there.
  uninstall_preflight_steps do
    write_file "check-offlane-quit.sh", <<~'SH'
      # Argument: Offlane.app's path.
      app=$1
      home=$(eval echo "~$(id -un)")
      agent="gui/$(id -u)/app.offlane.desktop.core"

      # This user's processes whose program is inside Offlane.app. The core
      # started by its login job is named "Offlane" there, not by its path:
      # launchd says which it is.
      running() {
        ps -x -o pid=,comm= | while read -r pid exe; do
          case "$exe" in "$app/"*) echo "$pid" ;; esac
        done
        launchctl print "$agent" 2>/dev/null | sed -n 's/^[[:space:]]*pid = \([0-9][0-9]*\)$/\1/p' | head -n 1
      }

      pids=$(running)
      [ -z "$pids" ] && exit 0

      # While tool jobs are queued or running, the core keeps this file:
      # {"pid": <core>, "jobs": <count>}. A pid that isn't Offlane's any more
      # is a file left by a core that crashed.
      busy="$home/Library/Application Support/Offlane/core-busy.json"
      if [ -f "$busy" ]; then
        pid=$(sed -n 's/.*"pid": *\([0-9][0-9]*\).*/\1/p' "$busy")
        jobs=$(sed -n 's/.*"jobs": *\([0-9][0-9]*\).*/\1/p' "$busy")
        if [ -n "$pid" ] && [ "${jobs:-0}" -gt 0 ] && echo "$pids" | grep -qx "$pid"; then
          if [ "$jobs" -eq 1 ]; then work="1 job. Let it"; else work="$jobs jobs. Let them"; fi
          echo "Offlane is still working on $work finish, then choose Quit Offlane in its menu bar and run brew again." >&2
          exit 1
        fi
      fi

      echo "Offlane is running. Choose Quit Offlane in its menu bar, then run brew again." >&2
      exit 1
    SH
    run "/bin/sh", args: ["{{staged_path}}/check-offlane-quit.sh", "{{appdir}}/Offlane.app"]
  end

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

  caveats <<~EOS
    brew updates or removes Offlane only once it is quit: choose Quit Offlane
    in its menu bar first, then open Offlane again when brew has finished.
  EOS
end
