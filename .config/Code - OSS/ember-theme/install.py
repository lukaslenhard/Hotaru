#!/usr/bin/env python3
"""Package this folder as a .vsix and install it into VS Code (OSS).

Usage: python3 install.py   (re-run after editing themes/ember-color-theme.json)
"""
import json, os, subprocess, tempfile, zipfile

here = os.path.dirname(os.path.abspath(__file__))
pkg = json.load(open(os.path.join(here, "package.json")))
files = ["package.json", "themes/ember-color-theme.json"]

manifest = f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
 <Metadata><Identity Language="en-US" Id="{pkg['name']}" Version="{pkg['version']}" Publisher="{pkg['publisher']}"/>
 <DisplayName>{pkg['displayName']}</DisplayName><Description xml:space="preserve">{pkg['description']}</Description>
 <Categories>Themes</Categories>
 <Properties><Property Id="Microsoft.VisualStudio.Code.Engine" Value="{pkg['engines']['vscode']}"/></Properties></Metadata>
 <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation><Dependencies/>
 <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets>
</PackageManifest>"""
content_types = ('<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
                 '<Default Extension=".json" ContentType="application/json"/>'
                 '<Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>')

with tempfile.TemporaryDirectory() as tmp:
    vsix = os.path.join(tmp, f"{pkg['name']}-{pkg['version']}.vsix")
    with zipfile.ZipFile(vsix, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("extension.vsixmanifest", manifest)
        z.writestr("[Content_Types].xml", content_types)
        for f in files:
            z.write(os.path.join(here, f), "extension/" + f)
    code = next(c for c in ("code-oss", "code", "codium") if subprocess.run(["which", c], capture_output=True).returncode == 0)
    subprocess.run([code, "--install-extension", vsix, "--force"], check=True)
