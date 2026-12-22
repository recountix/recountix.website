# Krishna Computer Billing CRM

A lightweight, single-page, non-GST billing CRM for Krishna Computer. The application uses plain HTML, CSS and JavaScript, with Supabase Authentication and PostgreSQL for account-based cloud data.

## Features
- Non-GST Cash Memo / Estimate billing
- Manual item entry with quantity, rate, serial number and warranty
- Percentage/amount discount and automatic amount-in-words calculation
- Invoice numbering with manual entry and duplicate checks within a financial year
- Invoice history with April–March financial-year filters, date range and customer/mobile search
- Customer profiles and customer-wise purchase totals
- A5/A4 PDF and print support, plus WhatsApp sharing
- Per-user shop profile and logo
- User permissions for bill creation, invoice editing/deletion, customer management, reports, shop settings and user management
- Soft-deleted invoices with administrator-only recycle bin and restore
- JSON backup export/import

## Cloud and account security
- Sign in through Supabase Authentication using the configured username/password workflow.
- Invoice records are protected by PostgreSQL Row Level Security and belong to the signed-in user.
- The browser keeps a local working copy and JSON backups should be exported regularly.
- Saving an invoice syncs that invoice only; it does not bulk-reassign every locally cached invoice to the currently signed-in account.
- Deleted invoices are soft-deleted in the cloud. Only the main administrator can view the global recycle bin and restore invoices.

## Run and deploy
GitHub Pages serves `index.html` directly from the repository root. The production URL is:

https://recountix.github.io/recountix.website/

For local testing, open `index.html` in a modern browser with an internet connection so the Supabase and PDF libraries can load.

## Backup reminder
Use **Invoice History → Export JSON backup** regularly. Importing a backup restores it into the current browser's local working copy; review the account and invoice data before using it in production.
