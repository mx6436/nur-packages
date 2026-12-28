{
  pname,
  version,
  src,
  meta,

  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "${pname}-go-service";
  inherit
    version
    src
    meta
    ;

  vendorHash = "sha256-/4R0WysPb4CGTo6XLnK0KMrqIjWhPM6+FwnvkqTu1ss=";

  __structuredAttrs = true;

  modRoot = "agent/go-service";
  subPackages = [ "." ];
})
