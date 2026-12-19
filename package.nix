{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
}:
let
  sources = {
    x86_64-linux = {
      platform = "linux_amd64";
      hash = "sha256-6wKL6RdBM/41SnAihX9eduUt5witoz+/lpHgRFc32DM=";
    };
    aarch64-linux = {
      platform = "linux_arm64";
      hash = "sha256-MXNPmwNlK/DQ42Wl5Rnr5SQydAz/2D86Ov9dBxOTLnE=";
    };
    aarch64-darwin = {
      platform = "darwin_arm64";
      hash = "sha256-CjPMl4v3G/tOKczKyf/vCm7alu0mriupEmbf7warJ6c=";
    };
  };
  source = sources.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "inngest";
  version = "1.58.0";

  strictDeps = true;
  src = fetchurl {
    url = "https://github.com/inngest/inngest/releases/download/v${finalAttrs.version}/inngest_${finalAttrs.version}_${source.platform}.tar.gz";
    inherit (source) hash;
  };
  sourceRoot = ".";
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 inngest $out/bin/inngest
    runHook postInstall
  '';

  doInstallCheck = stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "CLI and dev server for Inngest durable workflows";
    homepage = "https://github.com/inngest/inngest";
    changelog = "https://github.com/inngest/inngest/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.sspl;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "inngest";
    platforms = builtins.attrNames sources;
  };
})
