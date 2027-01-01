{ pkgs, ... }:
let
  greeter = pkgs.runCommandLocal "sddm-hu-tao" {} ''
    dir="$out/share/sddm/themes/sddm-hu-tao"
    mkdir -p "$dir"
    cp -r ${./theme}/. "$dir/"
    chmod -R u+w "$dir"
    cp ${./background.jpg} "$dir/lantern.jpg"
    substituteInPlace "$dir/Themes/hu-tao.conf" \
      --replace-fail 'Background="Backgrounds/hu-tao.png"' 'Background="lantern.jpg"' \
      --replace-fail 'HideLoginButton="true"' 'HideLoginButton="false"' \
      --replace-fail 'HideSystemButtons="true"' 'HideSystemButtons="false"'
  '';
in {
  services.displayManager.sddm = {
    theme = "sddm-hu-tao";
    settings.Theme = { CursorTheme = "breeze_cursors"; CursorSize = 24; };
    extraPackages = with pkgs.kdePackages; [ qtsvg qtmultimedia qtvirtualkeyboard ];
  };
  environment.systemPackages = [ greeter ];
}
