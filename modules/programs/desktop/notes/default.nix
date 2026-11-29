{ den, ... }:
{
  den.aspects = {
    desktop-notes.includes = [
      den.aspects.desktop-programs._.notes._.joplin
      den.aspects.desktop-programs._.notes._.obsidian
    ];
  };
}
