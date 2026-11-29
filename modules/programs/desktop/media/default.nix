{ den, ... }:
{
  den.aspects = {
    desktop-media.includes = [
      den.aspects.media._.live
      den.aspects.media._.mpv
      den.aspects.media._.splayer
    ];
  };
}
