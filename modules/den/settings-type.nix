{ den, lib, ... }:
let
  inherit (lib) mkOption types;
  inherit (den.lib.aspects.fx.keyClassification) isStructuralKey;

  # Inside an aspect, keys named after a registered class or attribute are that
  # class's or attribute's data, never child aspects. This doesn't apply at the
  # root: the keys of den.aspects are always aspect names.
  reserved = k: (den.classes or { }) ? ${k} || (den.attributes or { }) ? ${k};

  # A reserved key whose `settings` holds real option declarations is an aspect
  # named like a class or attribute: its settings would otherwise vanish, with only a "does not exist" error at the definition.
  hasOptions =
    v:
    builtins.isAttrs v && (v._type or null == "option" || lib.any hasOptions (builtins.attrValues v));

  # An opaque module import can declare options. Never call it in the aspect tree.
  declaresOptions =
    module:
    builtins.isFunction module
    || builtins.isPath module
    || (
      builtins.isAttrs module
      && (
        hasOptions (module.options or { })
        || (builtins.isList (module.imports or null) && lib.any declaresOptions module.imports)
      )
    );

  # `settings` is either a bare attrset of options, or a module with
  # options / config / imports.
  reshape = raw: if raw ? options || raw ? config || raw ? imports then raw else { options = raw; };

  # Return null for empty branches so discovery and option generation share one traversal.
  nodeModule =
    path: node:
    let
      isRoot = path == [ ];
      raw = node.settings or { };
      own =
        assert lib.assertMsg (builtins.isAttrs raw)
          "den settings: `${lib.concatStringsSep "." path}.settings` must be an attribute set.";
        reshape raw;
      childOption =
        name: value:
        let
          childPath = path ++ [ name ];
          child = nodeModule childPath value;
          kind = if (den.attributes or { }) ? ${name} then "attribute" else "class";
        in
        if !isRoot && reserved name then
          if
            builtins.isAttrs value
            && builtins.isAttrs (value.settings or null)
            && declaresOptions (reshape value.settings)
          then
            throw "den settings: aspect `${lib.concatStringsSep "." childPath}` conflicts with registered ${kind} `${name}`. Rename the aspect or the ${kind} to keep its settings."
          else
            null
        else if isStructuralKey name || !builtins.isAttrs value || child == null then
          null
        else
          mkOption {
            type = types.submodule child;
            default = { };
            description = "Settings under ${name}";
          };
      childOptions = lib.filterAttrs (_: option: option != null) (lib.mapAttrs childOption node);
      ownOptions = own.options or { };
      conflicts = builtins.attrNames (builtins.intersectAttrs ownOptions childOptions);
    in
    if !isRoot && !(node ? settings) && childOptions == { } then
      null
    else
      {
        imports = own.imports or [ ];
        config = own.config or { };
        options =
          assert lib.assertMsg (conflicts == [ ])
            "Conflicting settings and nested aspects at '${lib.concatStringsSep "." path}': ${lib.concatStringsSep ", " conflicts}.";
          ownOptions // childOptions;
      };

  settingsModule = aspects: {
    options.settings = lib.mkOption {
      type = types.submodule (nodeModule [ ] aspects);
      default = { };
      description = "Per-aspect typed settings";
    };
  };
in
{
  den.reservedKeys = [ "settings" ];

  den.schema.host.imports = [ (settingsModule den.aspects) ];

  den.aspects.host-infrastructure.tests =
    let
      inherit (den.lib.test) rejects;
      settings = aspects: (lib.evalModules { modules = [ (settingsModule aspects) ]; }).config.settings;
      flag = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };

    in
    {
      test-rootNames = {
        expr = settings {
          nixos.settings.ok = flag;
          persist.settings.ok = flag;
        };
        expected = {
          nixos.ok = true;
          persist.ok = true;
        };
      };
      test-nested = {
        expr =
          (settings {
            group.app.settings = {
              options.ok = flag;
              config.ok = false;
            };
          }).group.app.ok;
        expected = false;
      };
      test-payloads = {
        expr = settings {
          group = {
            nixos.settings.cores = 2;
            persist.settings.label = "data";
          };
        };
        expected = { };
      };
      test-classConflict = {
        expr = rejects (settings {
          group.nixos.settings.ok = flag;
        });
        expected = true;
      };
      test-attributeConflict = {
        expr = rejects (settings {
          group.persist.settings.options.ok = flag;
        });
        expected = true;
      };
      test-importConflict = {
        expr = rejects (settings {
          group.persist.settings.imports = [ { options.ok = flag; } ];
        });
        expected = true;
      };
      test-functionImportConflict = {
        expr = rejects (settings {
          group.persist.settings.imports = [ (_: { options.ok = flag; }) ];
        });
        expected = true;
      };
      test-functionImportOutsideReservedKey = {
        expr = (settings { group.app.settings.imports = [ (_: { options.ok = flag; }) ]; }).group.app.ok;
        expected = true;
      };
      test-childConflict = {
        expr = rejects (settings {
          group.settings.app = flag;
          group.app.settings.ok = flag;
        });
        expected = true;
      };
      test-invalidSettings = {
        expr = rejects (settings {
          group.settings = false;
        });
        expected = true;
      };
    };
}
