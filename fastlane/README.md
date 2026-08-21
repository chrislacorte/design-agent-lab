# fastlane

iOS Release-Automatisierung. Erfordert Apple Developer Account.

## Setup

```bash
cd fastlane
bundle install
```

## Unsigned Build (Dev)

```bash
bundle exec fastlane build_unsigned
```

## TestFlight (mit Secrets)

GitHub Secrets konfigurieren → siehe `spec/BUILD-SURFACE.md`, dann:

```bash
bundle exec fastlane beta
```
