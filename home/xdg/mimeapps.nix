let
  audioPlayer = [ "mpv" ];
  imageViewer = [ "loupe" ];
  videoPlayer = [ "mpv Media Player" ];

  xdgAssociations =
    type: program: list:
    builtins.listToAttrs (
      map (e: {
        name = "${type}/${e}";
        value = program;
      }) list
    );

  audio = xdgAssociations "audio" audioPlayer [
    "mp3"
    "flac"
    "wav"
    "aac"
  ];

  image = xdgAssociations "image" imageViewer [
    "gif"
    "jpeg"
    "png"
    "svg"
    "webp"
  ];

  video = xdgAssociations "video" videoPlayer [
    "mp4"
    "mpeg"
    "x-flv"
    "x-matroska"
    "x-ms-wmv"
    "x-msvideo"
  ];

  # XDG MIME types
  associations = builtins.mapAttrs (_: v: (map (e: "${e}.desktop") v)) (
    {
      # "text/plain" = [ "nvim" ];
      "application/pdf" = [ "org.pwmt.zathura" ];
      "text/plain" = [ "nvim.desktop" ];
      "inode/directory" = [ "yazi" ];
    }
    // audio
    // image
    // video
  );
in
{
  xdg = {
    configFile."mimeapps.list".force = true;

    mimeApps = {
      enable = true;
      defaultApplications = associations;
    };
  };
}
