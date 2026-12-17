# Signing N3XRA Support (when Quentin is ready)

Signing makes Windows and Mac trust the app, so there's no "unknown publisher" or "can't be opened" warning. It isn't needed to build or test. Builds stay **unsigned** until these steps are done.

The steps marked **Quentin** need his own sign-in, a verification code or ID. They can't be done for him.

## Windows: Microsoft Trusted Signing (about $10 a month)
1. **Quentin:** sign in at portal.azure.com, or create a free Azure account. Add the card ending 1919 as the payment method.
2. **Quentin:** create a **Trusted Signing account** (Basic plan, about $9.99 a month) in a resource group named `n3xra-signing`, region West US 2 or East US.
3. **Quentin:** in it, start **Identity validation** for an individual or the business, and complete Microsoft's identity check. It asks for a government ID and can take from a few hours to a few days.
4. Once it's approved, create a **Certificate profile** (Public Trust) named `n3xra-support`.
5. **Quentin:** create an app registration (service principal) for GitHub with the role "Trusted Signing Certificate Profile Signer". Add three GitHub secrets in `qjnbly-ui/rustdesk` → Settings → Secrets → Actions: `AZURE_TENANT_ID`, `AZURE_CLIENT_ID` and `AZURE_CLIENT_SECRET`. Add the account and profile names as variables: `AZURE_SIGNING_ACCOUNT` and `AZURE_CERT_PROFILE`.
6. Turn on the Windows signing step in `.github/workflows/n3xra-build.yml`. It's stubbed and off today. It uses Microsoft's `azure/trusted-signing-action`.

## Mac: the Apple Developer account N3XRA already pays for
1. **Quentin:** at developer.apple.com → Certificates, create a **Developer ID Application** certificate. It needs a certificate signing request made on his Mac in Keychain Access. Then export it from Keychain as a `.p12` with a password.
2. **Quentin:** create an **app-specific password** for notarization at appleid.apple.com.
3. **Quentin:** add GitHub secrets:
   - `MACOS_P12_BASE64` (the `.p12`, base64-encoded)
   - `MACOS_P12_PASSWORD`
   - `APPLE_ID`
   - `APPLE_APP_PASSWORD`
   - `APPLE_TEAM_ID`
4. Turn on the Mac signing and notarization steps in the workflow. They're stubbed and off today.

## After both
- Rebuild. The release page gets signed `.exe` and `.dmg` files.
- Host them in N3XRA's file storage and link them from n3xra.com/remote-support/.
- Record it in `HISTORY.md`.
