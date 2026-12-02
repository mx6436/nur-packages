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

  vendorHash = "sha256-WN/YvBhl8nWj4zYnI38SWHsi2SsvlPt2nGkq+11Ii7E=";

  __structuredAttrs = true;

  modRoot = "agent/go-service";
  subPackages = [ "." ];
})
