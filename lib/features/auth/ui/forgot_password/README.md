# Forgot Password (Flutter)

This folder contains Flutter implementations aligned with iOS:

- `ForgotPasswordPage`: mailbox message + auto-trigger reset email
- `ResetPasswordPage`: enter reset token + new password + submit

Entry points:

- `LoginLandingPage` (passwordRequired state) → `ForgotPasswordPage`
- `ResetPasswordPage` is currently intended for future deep-link wiring (email link)
