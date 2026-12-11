# Webovat

Web pro webovat.cz: tvorba webových stránek na míru (služby a ceník, postup spolupráce, kontaktní formulář).

## Lokální vývoj

```sh
bin/setup
bin/dev          # http://localhost:3000
bin/rails test
```

E-maily se v developmentu neodesílají, ukládají se do `tmp/mails/`.

## Nasazení

Kamal na VPS: `bin/kamal setup` (poprvé), pak `bin/kamal deploy`.
Klíč a odesílatel pro Resend jsou v `bin/rails credentials:edit` pod `resend:`.
