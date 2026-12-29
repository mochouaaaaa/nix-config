{ den, lib, ... }:
let
  inherit (den.lib.aspects.fx.keyClassification) isStructuralKey;

  isNameList = names: builtins.isList names && lib.all builtins.isString names;
  isClass = key: (den.classes or { }) ? ${key};
  isAttribute = key: (den.attributes or { }) ? ${key};

  # Validate namespaces as well as selections. Never descend into a class or
  # attribute payload. Explicit choices may name a class only at the leaf (languages.nix).
  isAspectPath =
    scope: parts: explicit:
    let
      walk =
        node: remaining:
        let
          key = builtins.head remaining;
          tail = builtins.tail remaining;
        in
        key != ""
        && !lib.hasInfix "." key
        && key != "all"
        && key != "selected"
        && key != "settings"
        && !isStructuralKey key
        && !isAttribute key
        && (!isClass key || (explicit && tail == [ ]))
        && builtins.isAttrs node
        && node ? ${key}
        && (
          if tail == [ ] then
            builtins.isAttrs node.${key} || builtins.isFunction node.${key}
          else
            walk node.${key} tail
        );
    in
    parts != [ ] && walk scope parts;
in
{
  # Only simple, self-contained aspects are selectable by name. Groups with
  # helpers or parameterised aspects declare their public choices explicitly.
  den.lib.selectAspects =
    {
      path,
      enabled,
      choices ? null,
    }:
    let
      scope = lib.getAttrFromPath path den.aspects;
      label = lib.concatStringsSep "." path;
      available =
        if choices != null then
          choices
        else
          builtins.filter (key: isAspectPath scope [ key ] false) (builtins.attrNames scope);
      invalidChoices = builtins.filter (
        name: !isAspectPath scope (lib.splitString "." name) true
      ) choices;
      selected = lib.unique enabled;
      unknown = builtins.filter (
        name:
        if choices == null then
          !isAspectPath scope (lib.splitString "." name) false
        else
          !(builtins.elem name choices)
      ) selected;
    in
    assert lib.assertMsg (
      isNameList path && path != [ ]
    ) "selectAspects: path must be a non-empty list of aspect names.";
    assert lib.assertMsg (
      isAspectPath den.aspects path false && builtins.isAttrs scope
    ) "selectAspects: invalid aspect group '${label}'.";
    assert lib.assertMsg (isNameList enabled) "${label}: enabled must be a list of aspect names.";
    assert lib.assertMsg (
      choices == null || isNameList choices
    ) "${label}: choices must be a list of aspect names.";
    assert lib.assertMsg (
      choices == null || invalidChoices == [ ]
    ) "${label}: invalid aspect paths in choices: ${lib.concatStringsSep ", " invalidChoices}.";
    assert lib.assertMsg (unknown == [ ])
      "Unknown ${label} aspect '${builtins.head unknown}'. Available: ${lib.concatStringsSep ", " available}.";
    map (name: lib.getAttrFromPath (lib.splitString "." name) scope) selected;

  den.lib.mkSelector =
    {
      path,
      choices ? null,
    }:
    assert lib.assertMsg (builtins.isString path) "mkSelector: path must be a dotted string.";
    {
      enabled ? [ ],
    }:
    {
      includes = den.lib.selectAspects {
        path = lib.splitString "." path;
        inherit choices enabled;
      };
    };
}
