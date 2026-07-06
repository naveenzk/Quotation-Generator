# Quotation Generator

Professional quotation generator for furniture businesses, built with Flutter
Desktop (Windows). Created for Workplace Inspirations' KARWI-series quotation
workflow.

## Features

- **Furniture catalog** — full CRUD, multiple images per product, duplicate,
  search / sort / filter. Ships pre-seeded with the company's 32-chair catalog
  (extracted from the original Excel sheet, photos included).
- **Categories** — CRUD with delete protection while products exist.
- **Customers** — directory with NTN/GST fields and per-customer quotation
  history.
- **Quotation builder** — split screen: searchable catalog on the left
  (double-click to add), editable line items on the right (qty, unit price,
  discount), live totals (Subtotal → GST → Delivery → Grand Total).
- **PDF export** — replicates the company's reference format: logo header,
  Quotation Ref. No. / Project Serial No. / NTN / STRN block, item table with
  photos and specification lines, totals, disclaimer terms, signature blocks,
  Karachi + Lahore office footer. Preview, save to file, or print.
- **Numbering** — auto-incrementing `KARWI###` numbers and `0965-UJ`-style
  project serials derived from customer initials.
- **Dashboard** — customers / products / quotations / revenue stats, monthly
  quotation & sales charts, top-selling furniture, recent activity.
- **Global search** — across customers, products and quotations.
- **Settings** — company profile, logo, offices, currency, default GST %,
  quotation prefix, default terms.
- **Backup & restore** — folder backups (database + images), plus raw
  database export / import.

## Architecture

```
lib/
  core/            config (DI providers, router), theme, utils (result,
                   validators, formatters)
  data/
    database/      Drift schema (Categories, Products, ProductImages,
                   Customers, Quotations, QuotationItems, Settings,
                   CompanyInfos) + generated code
    repositories/  category / product / customer / quotation / settings
    services/      images, seeding, PDF, backup
  features/        one folder per screen (dashboard, customers, products,
                   categories, quotations, settings, search, about, shell)
  shared/widgets/  reusable UI (PageScaffold, StoredImage, EmptyState, …)
```

- **State**: Riverpod (repositories injected via providers; streams drive UI)
- **Navigation**: GoRouter with a shell route for the nav rail
- **Database**: Drift + SQLite (`Documents/quotation_generator.sqlite`),
  foreign keys and indexes enabled
- **Images**: copied into `Documents/Quotation Generator/images/` with UUID
  names — never referenced from temporary paths
- **Errors**: repository operations return a `Result<T>`; failures surface as
  snackbars, never crashes

## Development

```
flutter pub get
dart run build_runner build   # regenerate Drift code after schema changes
flutter analyze
flutter test
flutter run -d windows
flutter build windows --release
```

Release binary: `build/windows/x64/runner/Release/QuotationGenerator.exe`
(distribute the whole `Release` folder).
