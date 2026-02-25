# OccupancyManager

A **.NET 8 MVC** unit occupancy management system replacing a legacy VB + Access MDB application with Visio-based diagrams. Built with SQLite (swappable to SQL Server), EF Core, and **QuestPDF** for programmatic PDF generation.

---

## Project Structure

```
OccupancyManager/
├── Controllers/
│   ├── HomeController.cs          # Redirects to Residents
│   ├── ResidentsController.cs     # CRUD operations
│   └── ReportsController.cs       # Report preview + PDF print
│
├── Services/
│   ├── UnitService.cs             # Business logic, orchestration
│   └── PdfReportService.cs        # QuestPDF occupancy diagram
│
├── Repositories/
│   ├── IUnitRepository.cs         # Contract
│   └── UnitRepository.cs          # EF Core data access
│
├── Models/
│   ├── DomainModels.cs            # Unit, PropertyGroup
│   └── ViewModels.cs              # UnitFilterVM, UnitEditVM, ReportOptionsVM
│
├── Data/
│   ├── AppDbContext.cs            # EF Core context
│   └── DbSeeder.cs                # 15 sample units across 3 property groups
│
├── Views/
│   ├── Residents/
│   │   ├── Index.cshtml           # Filter + CRUD table
│   │   └── Edit.cshtml            # Create/edit form
│   ├── Reports/
│   │   ├── Index.cshtml           # Report options
│   │   └── Preview.cshtml         # Visual preview before printing
│   └── Shared/
│       └── _Layout.cshtml
│
├── wwwroot/
│   ├── css/site.css
│   └── js/site.js
│
├── schema_sqlserver.sql           # SQL Server schema (optional)
├── appsettings.json
└── Program.cs
```

---

## Quick Start (SQLite — default)

### Prerequisites
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)

### Run

```bash
# 1. Restore packages
dotnet restore

# 2. Run — SQLite database auto-created on first launch
dotnet run

# 3. Open browser
# http://localhost:5000
```

The app will:
1. Create `occupancy.db` (SQLite) automatically
2. Seed 3 property groups and 15 units with resident data

---

## Optional: SQL Server

### 1. Run the schema script

Open SSMS or Azure Data Studio and run `schema_sqlserver.sql`.

### 2. Install the SQL Server EF package

```bash
dotnet add package Microsoft.EntityFrameworkCore.SqlServer --version 8.0.0
```

### 3. Swap the provider in `Program.cs`

```csharp
// Replace:
builder.Services.AddDbContext<AppDbContext>(opts =>
    opts.UseSqlite(...));

// With:
builder.Services.AddDbContext<AppDbContext>(opts =>
    opts.UseSqlServer(builder.Configuration.GetConnectionString("Default")));
```

### 4. Update `appsettings.json`

```json
{
  "ConnectionStrings": {
    "Default": "Server=localhost;Database=OccupancyManager;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

---

## Features

### Resident Management (`/Residents`)
- Filter by **property group**, **street name**, **unit number**
- Occupancy stats bar (total / occupied / vacant / %)
- Color-coded table rows (occupied vs. vacant)
- Inline Edit and Delete per unit
- Add new units

### Edit Form (`/Residents/Edit`)
- Property group selector
- Unit number + street name
- Resident name (blank = vacant)
- Certification date + Rent paid date
- Comments
- **Immediate commit** on Update (no draft/save-later pattern)

### Reports (`/Reports`)
- Filter by property group (or all)
- Toggle certification dates on/off
- Toggle rent paid dates on/off
- **Preview** — HTML visual diagram in browser
- **Print PDF** — downloads programmatic QuestPDF file

### PDF Report Features
- Groups units by property group
- Sub-groups by street name
- Color-coded unit cards (green = occupied, amber = vacant)
- Summary stats per property group
- Conditional cert/rent date display
- Comments truncated in card
- Page numbers in footer
- Replaces legacy Visio automation entirely

---

## Architecture

```
Request → Controller → Service → Repository → DbContext → SQLite/SQL Server
                    ↘ PdfReportService (QuestPDF)
```

| Layer       | Responsibility                          |
|-------------|-----------------------------------------|
| Controller  | HTTP, model binding, redirect/view      |
| Service     | Business rules, orchestration           |
| Repository  | EF Core queries, immediate SaveChanges  |
| PdfService  | QuestPDF document composition           |

---

## Business Rules

- **Immediate commit**: `SaveChanges()` is called synchronously within the Update action — no pending unit-of-work pattern
- **Vacant unit**: ResidentName is null/empty; dates optional
- **Occupied unit**: ResidentName populated
- **Reporting**: Always groups by PropertyGroup → Street → Unit

---

## Packages Used

| Package | Version | Purpose |
|---------|---------|---------|
| Microsoft.EntityFrameworkCore.Sqlite | 8.0.0 | Default DB |
| Microsoft.EntityFrameworkCore.Design | 8.0.0 | Tooling |
| QuestPDF | 2024.3.4 | PDF generation (Community License) |

> QuestPDF Community License is free for open-source / internal use.
> See https://www.questpdf.com/license.html

---

## Seed Data

| Group | Units | Streets |
|-------|-------|---------|
| Affordable | 5 | Oak Street, Maple Avenue |
| Linde Parkway | 5 | Linde Parkway, Parkway Court |
| The | 5 | Elm Drive, Cedar Lane |

3 units are vacant (shown in amber on reports).
