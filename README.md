# Somatix

## Gerar o APK
1. Crie um repositório **privado** no GitHub.
2. Envie o conteúdo desta pasta (com a pasta oculta `.github`) para a branch `main`:

       git init -b main
       git add .
       git commit -m "primeira versao"
       git remote add origin https://github.com/SEU_USUARIO/somatix.git
       git push -u origin main

3. Aba **Actions** → execução mais recente → **Artifacts**. Sem chave, sai um APK de teste.

## APK e AAB assinados
No seu computador:

    keytool -genkeypair -v -keystore upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
    base64 -w0 upload.jks

(No Windows PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload.jks"))`)

Em Settings → Secrets and variables → Actions, cadastre `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` e `KEY_PASSWORD`.
Guarde uma cópia do `upload.jks` e das senhas. Nunca envie esse arquivo ao repositório.
