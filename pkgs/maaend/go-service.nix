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

  vendorHash = "sha256-ODXwFAkdfGiH3aNrKhk81rBCEWDGjzYfSo35Gcy5LdA=";

  __structuredAttrs = true;

  modRoot = "agent/go-service";
  subPackages = [ "." ];
})
