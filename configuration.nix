{ ... }:

{
  nix.enable = false;

  # Homebrew's OpenSSL has no CA bundle of its own here, and it ignores
  # NIX_SSL_CERT_FILE. Set in extraInit because environment.variables can't
  # reference itself without infinite recursion.
  environment.extraInit = ''
    export SSL_CERT_FILE="$NIX_SSL_CERT_FILE"
  '';

  nixpkgs.config.allowUnfree = true;
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = "kai";
  users.users.kai = {
    home = "/Users/kai";
  };

  # pyzbar (used by the edrolo project) locates libzbar via
  # ctypes.util.find_library("zbar"), which searches /usr/local/lib but NOT
  # Homebrew's /opt/homebrew/lib on Apple Silicon.
  system.activationScripts.postActivation.text = ''
    mkdir -p /usr/local/lib
    ln -sf /opt/homebrew/lib/libzbar.dylib /usr/local/lib/libzbar.dylib
  '';

  system.stateVersion = 6;
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      KeyRepeat= 2;  # Fast key repeat
      InitialKeyRepeat = 15;  # Short delay before repeat
      # _HIHideMenuBar = false;  # Auto-hide menu bar
      AppleShowAllExtensions = true;
    };
    dock.autohide = true; 
    dock.autohide-delay = 0.00;
    dock.show-recents = false;
    dock.persistent-apps = [
      { app = "/Applications/WezTerm.app"; }
      { app = "/Applications/Orion.app"; }
      { app = "/Applications/Google Chrome.app"; }
      { app = "/Applications/Obsidian.app"; }
      { app = "/Applications/Figma.app"; }
      { app = "/Applications/Slack.app"; }
      { app = "/Applications/Steam.app"; }
      { app = "/Applications/Utilities"; }
    ];
    dock.persistent-others = [];
    finder.FXPreferredViewStyle = "Nlsv";  # List view by default
    finder.CreateDesktop = false;  # Keep desktop clean
    trackpad.Clicking = true;  # Tap to click
  };
  
  nix-homebrew = {
    enable = true;
    user = "kai";
    autoMigrate = true;  # Clean any existing installation
    trust = {
      taps = [
        "atlassian/homebrew-acli"
      ];
    };
  };
  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";  # enforce installation via this config
    onActivation.autoUpdate = true;
    onActivation.extraFlags = [ "--force" ];
    taps = [
      "atlassian/homebrew-acli"
    ];
    brews = [
      "acli"
      "awscli"
      "buildkite/buildkite/bk@3"
      "gh"
      "gnu-getopt"
      "go-parquet-tools"
      "gum"
      "herdr"
      "lazydocker"
      "luarocks"
      "mise"
      "node"
      "pi-coding-agent"
      "pnpm"
      "tuicr"
      "uv"
      "wget"
      "yarn"
      "zbar"
    ];
    casks = [
      "claude-code"
      "coderabbit"
      "docker-desktop"
      "figma"
      "google-chrome"
      "karabiner-elements"
      "obsidian"
      "orion"
      "slack"
      "steam"
      "wezterm"
    ];
  };
}
