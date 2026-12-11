cask "offlane" do
  version "1.3.6"
  sha256 "516fda42e6531f5deb133072b7d3d2c2c1bfc33d5006cbba8a6e63316b3b81e3"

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

  # Before its files are replaced or removed: unless a tool is still at
  # work (then brew stops, and nothing is touched), the whole of Offlane is
  # ended, and once brew has finished its login job brings it back. The
  # script is written beside the installed copy and run from there.
  uninstall_preflight_steps do
    write_file "stop-offlane.sh", <<~'SH'
      # Arguments: Offlane.app's path, then the cask's install receipt.
      app=$1
      receipt=$2
      home=$(eval echo "~$(id -un)")
      agent="gui/$(id -u)/app.offlane.desktop.core"

      # This user's processes whose program is inside $1. The core started by
      # its login job is named "Offlane" there, not by its path: launchd says
      # which it is.
      running() {
        ps -x -o pid=,comm= | while read -r pid exe; do
          case "$exe" in "$1"*) echo "$pid" ;; esac
        done
        if [ "$1" = "$app/" ]; then
          launchctl print "$agent" 2>/dev/null | sed -n 's/^[[:space:]]*pid = \([0-9][0-9]*\)$/\1/p' | head -n 1
        fi
      }

      # While tool jobs are queued or running, the core keeps this file:
      # {"pid": <core>, "jobs": <count>}. A pid that isn't Offlane's any more
      # is a file left by a core that crashed: not busy.
      busy="$home/Library/Application Support/Offlane/core-busy.json"
      if [ -f "$busy" ]; then
        pid=$(sed -n 's/.*"pid": *\([0-9][0-9]*\).*/\1/p' "$busy")
        jobs=$(sed -n 's/.*"jobs": *\([0-9][0-9]*\).*/\1/p' "$busy")
        if [ -n "$pid" ] && [ "${jobs:-0}" -gt 0 ] && running "$app/" | grep -qx "$pid"; then
          if [ "$jobs" -eq 1 ]; then work="1 job. Let it"; else work="$jobs jobs. Let them"; fi
          echo "Offlane is still working on $work finish, or choose Quit Offlane in its menu bar, then run brew again." >&2
          exit 1
        fi
      fi

      # SIGTERM to every process inside $1, SIGKILL to any left after $2 seconds.
      stop() {
        pids=$(running "$1")
        [ -n "$pids" ] || return 0
        kill -TERM $pids 2>/dev/null
        i=0
        while [ "$i" -lt $(($2 * 10)) ]; do
          left=
          for pid in $pids; do kill -0 "$pid" 2>/dev/null && left=1; done
          [ -n "$left" ] || return 0
          sleep 0.1
          i=$((i + 1))
        done
        kill -KILL $pids 2>/dev/null
        return 0
      }

      # The launcher first, so it starts nothing from a bundle being replaced;
      # then the app, the core (it exits 0, so launchd leaves it stopped) and
      # their helpers. Again if anything was started meanwhile.
      for round in 1 2 3; do
        stop "$app/Contents/Library/LoginItems/" 3
        stop "$app/" 10
        sleep 1
        [ -z "$(running "$app/")" ] && break
      done

      # Once brew has ended (it rewrites the receipt last, or removes it), the
      # core's login job brings Offlane back as at login. Steps can't open an app
      # themselves: launchd can.
      before=$(stat -f %Fm "$receipt" 2>/dev/null || echo none)
      (
        trap '' HUP
        i=0
        while [ "$i" -lt 1200 ]; do
          [ "$(stat -f %Fm "$receipt" 2>/dev/null || echo none)" != "$before" ] && break
          sleep 0.5
          i=$((i + 1))
        done
        sleep 1
        if [ ! -d "$app" ]; then
          # Uninstalled: its login job goes too.
          launchctl bootout "$agent" 2>/dev/null
          exit 0
        fi
        flags=$(xattr -p com.apple.quarantine "$app" 2>/dev/null | cut -d';' -f1)
        if [ -n "$flags" ] && [ $((0x$flags & 0x40)) -eq 0 ]; then
          # macOS asks before a new download's first start, and would refuse or
          # hide a start from launchd, so the person is asked to open it.
          osascript -e 'display notification "Open Offlane once from Applications to finish the update." with title "Offlane was updated"' 2>/dev/null
          exit 0
        fi
        launchctl print "$agent" >/dev/null 2>&1 && launchctl kickstart "$agent" 2>/dev/null
        exit 0
      ) </dev/null >/dev/null 2>&1 &
      exit 0
    SH
    run "/bin/sh",
        args: ["{{staged_path}}/stop-offlane.sh", "{{appdir}}/Offlane.app",
               "{{caskroom_path}}/.metadata/INSTALL_RECEIPT.json"]
  end

  # The core's login job stays through an update (see above); `zap` and the
  # script above remove it when Offlane goes.
  uninstall quit: [
    "app.offlane.desktop",
    "app.offlane.launcher",
  ]

  zap launchctl: "app.offlane.desktop.core",
      trash:     [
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
    brew won't update or remove Offlane while one of its tools is at work:
    let it finish, or choose Quit Offlane in its menu bar, then run brew again.
  EOS
end
