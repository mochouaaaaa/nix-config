{ lib, session }:
settings:
let
  idKeys = {
    hyprland = "class";
    niri = "app-id";
    umbriel = "app_id";
  };
  idKey = idKeys.${session};
  matchAndSessionKeys = [
    "id"
    "title"
  ]
  ++ builtins.attrNames idKeys;

  nonEmpty = value: builtins.isString value && value != "";
  dimension =
    value: (builtins.isInt value && value > 0) || (builtins.isFloat value && value > 0 && value <= 1);
  validSize = { width, height }: dimension width && dimension height;
  exact = text: "^${lib.escapeRegex text}$";

  # A missing field is a wildcard. Supplied IDs and titles are literal alternatives.
  alternatives =
    field: value:
    let
      values = lib.toList value;
    in
    if value == null then
      [ null ]
    else
      assert lib.assertMsg (
        values != [ ] && lib.all nonEmpty values
      ) "desktop-window-settings: invalid ${field}.";
      values;

  # Validate actions separately so session overrides cannot change the match.
  actions =
    {
      floating ? null,
      size ? null,
      workspace ? null,
    }:
    assert lib.assertMsg (
      floating == null || builtins.isBool floating
    ) "desktop-window-settings: invalid floating.";
    assert lib.assertMsg (
      size == null || validSize size
    ) "desktop-window-settings: expected positive pixels or proportions in (0, 1].";
    assert lib.assertMsg (
      workspace == null || nonEmpty workspace || (builtins.isInt workspace && workspace > 0)
    ) "desktop-window-settings: invalid workspace.";
    lib.filterAttrs (_: value: value != null) { inherit floating size workspace; };

  expand =
    rule:
    let
      id = rule.id or null;
      title = rule.title or null;
      ids = alternatives "id" id;
      titles = alternatives "title" title;
      defaults = actions (removeAttrs rule matchAndSessionKeys);
      overrides = lib.mapAttrs (
        _: value:
        actions (removeAttrs value [ "effects" ])
        // lib.optionalAttrs (value ? effects) { inherit (value) effects; }
      ) (builtins.intersectAttrs idKeys rule);
      selected = defaults // (overrides.${session} or { });
    in
    assert lib.assertMsg (id != null || title != null) "desktop-window-settings: expected id or title.";
    assert lib.assertMsg (
      defaults != { } || lib.any (value: value != { }) (builtins.attrValues overrides)
    ) "desktop-window-settings: expected at least one action.";
    # A rule with only another session's actions must not produce an empty match.
    if selected == { } then
      [ ]
    else
      lib.concatMap (
        id:
        map (title: {
          inherit id title;
          actions = selected;
        }) titles
      ) ids;

  merge =
    key: rules:
    let
      inherit (builtins.head rules) id title;
      match =
        lib.optionalAttrs (id != null) { ${idKey} = exact id; }
        // lib.optionalAttrs (title != null) { title = exact title; };
      unique =
        name: values:
        assert lib.assertMsg (
          builtins.length (lib.unique values) == 1
        ) "desktop-window-settings: conflicting ${name} for ${key}.";
        builtins.head values;
    in
    { inherit match; } // lib.zipAttrsWith unique (map (rule: rule.actions) rules);

  # A session-only entry carries a native rule or event, not a portable window match.
  entries = lib.partition (
    entry: entry != { } && removeAttrs entry (builtins.attrNames idKeys) == { }
  ) (lib.flatten settings);
  native = lib.catAttrs session entries.right;
  rules = lib.concatMap expand entries.wrong;
  groups = lib.groupBy (
    rule:
    builtins.toJSON [
      rule.id
      rule.title
    ]
  ) rules;
  merged = lib.mapAttrsToList merge groups;
  # Specific title + id matches follow general rules, independent of include order.
  ordered = lib.partition (rule: builtins.length (builtins.attrNames rule.match) == 1) merged;
in
{
  inherit native;
  rules = ordered.right ++ ordered.wrong;
}
