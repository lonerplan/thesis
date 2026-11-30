# true_receipt

A new Flutter project.

## Supabase setup

The app uses Supabase Auth, the `profiles`, `receipts`, and
`detection_results` tables, and a private `receipts` Storage bucket. After
running the original table-creation SQL in your Supabase project, run
[`supabase/setup.sql`](./supabase/setup.sql) in the Supabase SQL Editor to add
user ownership, RLS policies, the profile trigger, and Storage policies.
This script also enables RLS and grants the anonymous app role read/write access
required by the dashboard. Re-run the script after changing Supabase tables or
policies, then restart the Flutter app.

The project URL and publishable client key are configured in
[`supabase_config.dart`](./lib/core/config/supabase_config.dart). A publishable
key is intended for client apps; never put a `service_role` key in the app.
If the dashboard shows `permission denied for table receipts`, run
[`supabase/permissions_fix.sql`](./supabase/permissions_fix.sql) in the
Supabase SQL Editor. This grants and enables the anonymous access used by the
current app, then restart it.
Users can sign in or register from **Settings**. If email confirmation is
enabled in Supabase, confirm the registration email before signing in.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
