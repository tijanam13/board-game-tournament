# Board Game Tournament Management System

A full-stack information system for managing board game club tournaments, built with **Microsoft SQL Server** and **C# / Windows Forms (.NET 8)**. Developed as an academic project for the course *Data Repository Programming (Programiranje repozitorijuma podataka)*, 4th year, Faculty of Organizational Sciences, University of Belgrade.

---

## Table of Contents

- [About the Project](#about-the-project)
- [System Overview](#system-overview)
- [Database Architecture](#database-architecture)
- [Database Objects](#database-objects)
- [Application Architecture](#application-architecture)
- [User Roles & UI](#user-roles--ui)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Demo Data](#demo-data)
- [Acknowledgements](#acknowledgements)

---

## About the Project

The system supports the full lifecycle of a board game club: member registration and authentication, game catalog management, tournament organization, match recording, and player statistics. It implements a strict layered database architecture and exposes a role-based Windows Forms interface.

---

## System Overview

The domain covers the following entities:

- **Club Member (Član)** — base record for every person in the system; specialized into Player, Moderator, or Administrator
- **User (Korisnik)** — login credentials and role, linked 1:1 to a Club Member
- **Game (Igra)** — board game catalog with support for expansions (self-referencing relationship)
- **Tournament (Turnir)** — competitive event tied to one game and one responsible moderator
- **Match / Game session (Partija)** — a played match between two players, always part of a tournament
- **Participation (Učešće)** — records a player's placement and total points on a tournament

Key business rules enforced at the database level:
- A player cannot play against themselves (`Igrac1 ≠ Igrac2`)
- A tournament prize fund, if present, must be non-negative
- Player rank must be one of: `Bronza`, `Srebro`, `Zlato`, `Platina`, `Dijamant`
- Placement must be either `Pobednik` or `Gubitnik`
- All integrity violations are logged to `impl.tblErrorLog` via the `uprLogError` helper procedure (DRY principle)

---

## Database Architecture

The database `[turnir]` uses collation `Serbian_Latin_100_CS_AI` and is organized into three schemas following the **Abstract Data Type (ADT)** pattern:

```
impl  ←  Private implementation (tables, internal views, functions, triggers)
  │
spec  ←  Public DB ADT specification (WITH ENCRYPTION; views, procedures, functions)
  │
api_win  ←  Windows application API (WITH ENCRYPTION; wrappers over spec)
```

Higher layers consume lower layers; lower layers have no knowledge of higher layers.

**Users and roles:**
| Principal | Role | Access |
|-----------|------|--------|
| `Tijana` | DbDeveloper | Owner of `impl` and `spec` |
| `AppUser` | DbApiDeveloper | Owner of `api_win` |
| `DataProviderWin` | Application role | EXECUTE on `api_win` only; no access to `impl` or `spec` |

---

## Database Objects

### Tables (`impl` schema) — 10 tables

| Table | Description | Primary Key |
|-------|-------------|-------------|
| `tblClan` | Base club member record | `Id` (IDENTITY) |
| `tblKorisnik` | User account (1:1 with Clan) | `Id_clana` (FK) |
| `tblIgrac` | Specialization: player (rank, points) | `Id_clana` (FK, CASCADE) |
| `tblModerator` | Specialization: moderator (certificate number) | `Id_clana` (FK, CASCADE) |
| `tblAdministrator` | Specialization: administrator (contract number) | `Id_clana` (FK) |
| `tblIgra` | Game catalog with self-referencing expansion FK | `Id` (IDENTITY) |
| `tblTurnir` | Tournament (game + moderator) | `Id` (IDENTITY) |
| `tblPartija` | Match within a tournament (two players) | `Redni_broj` + `Id_turnira` |
| `tblUcesce` | Player participation in a tournament | `Id_turnira` + `Id_igraca` |
| `tblErrorLog` | Error log from stored procedures | `LogId` (IDENTITY) |

### Views & Functions

- **`impl`** — internal views (`vw*`), scalar functions (`fns*`), table-valued functions (`fnt*`), triggers (`trg*`)
- **`spec`** — encrypted public views (`vw_IGRACI`, `vw_MODERATORI`, `vw_TURNIRI`, `vw_IGRE`), scalar function `fns_ProcenatPobeda`, table-valued function `fnt_StatistikaIgraca`
- **`api_win`** — encrypted stored procedures and views consumed directly by the C# application

### SQL Scripts (execution order)

| File | Description |
|------|-------------|
| `01_KreiranjeBaze.sql` | Create database and collation |
| `02_KreiranjeSchemaIUloga.sql` | Create schemas, users, and roles |
| `03_KreiranjeTabela.sql` | Create all tables with constraints |
| `04_UnosDemoPodataka.sql` | Insert demo data |
| `05_impl_Pogledi.sql` | Internal views (`impl`) |
| `05b_impl_Trigeri.sql` | Triggers |
| `06_impl_Funkcije.sql` | Internal functions (`impl`) |
| `07_spec_Pogledi.sql` | Public specification views (`spec`) |
| `08_spec_Funkcije.sql` | Public specification functions (`spec`) |
| `09_spec_upr_Clan.sql` | Member management procedures (`spec`) |
| `09b_spec_upr_VratiPodatke.sql` | Data retrieval procedures (`spec`) |
| `10_spec_upr_Igra.sql` | Game management procedures (`spec`) |
| `11_spec_upr_TurnirPartija.sql` | Tournament and match procedures (`spec`) |
| `12_api_win.sql` | Full `api_win` API layer |
| `13a–13e_Testovi_*.sql` | Test scripts (registration, members, games, tournaments, statistics) |

---

## Application Architecture

The C# application is organized into three Visual Studio projects:

```
Domen                  ←  Domain classes and enums (no dependencies)
BrokerBazePodataka     ←  Database access via Broker (Singleton) + DbConnection
Forme                  ←  Windows Forms UI; calls only Broker.Instance
```

**Enums used in the application:**
- `Rang`: `Bronza | Srebro | Zlato | Platina | Dijamant`
- `Plasman`: `Pobednik | Gubitnik`
- `Uloga`: `Admin | Moderator | Igrac`

---

## User Roles & UI

The application dynamically adapts its menu based on the logged-in user's role.

| Form | Role | Description |
|------|------|-------------|
| `Prijava` | All | Login form; redirects to registration |
| `Registracija` | All | Dynamic field labels by role; calls `CLAN_REGISTRACIJA` |
| `GlavnaForma` | All | MDI container; role-based menu; status bar with name and role |
| `DodajIgru` | Admin | Add game with optional expansion selection |
| `UpravljajIgrom` | Admin | Edit / delete games with error handling |
| `PrikazIgara` | All | Read-only game list |
| `DodajTurnir` | Admin, Moderator | Add tournament + matches; validates `Igrac1 ≠ Igrac2` |
| `PrikazTurnira` | All | Tournament list with real-time search (LINQ) |
| `UpravljajTurnirom` | Admin, Moderator | Edit/delete tournaments; delete visible only to Admin |
| `PrikazDetaljaUcesca` | All | Read-only tournament detail with match list |
| `DodajClana` | Admin | Add member with optional user account |
| `PrikazClanova` | Admin, Moderator | Three grids: Admins, Moderators, Players |
| `UpravljajClanom` | Admin | Edit / delete; role locked if member has activity |
| `PrikazUcescaIgraca` | Player | Player profile + participation history; PDF export (iText 7) |
| `PrikazUcescaModeratora` | Moderator | Moderator profile + managed tournaments; PDF export |
| `StatistikaIgraca` | Player | Stats: tournaments, total points, wins, win rate (color-coded) |

---

## Project Structure

```
board-game-tournament/
├── database/                          # SQL Server Management Studio solution
│   ├── Turnir.slnx                    # SSMS solution file
│   └── Turnir/
│       ├── 01_KreiranjeBaze.sql
│       ├── 02_KreiranjeSchemaIUloga.sql
│       ├── 03_KreiranjeTabela.sql
│       ├── 04_UnosDemoPodataka.sql
│       ├── 05_impl_Pogledi.sql
│       ├── 05b_impl_Trigeri.sql
│       ├── 06_impl_Funkcije.sql
│       ├── 07_spec_Pogledi.sql
│       ├── 08_spec_Funkcije.sql
│       ├── 09_spec_upr_Clan.sql
│       ├── 09b_spec_upr_VratiPodatke.sql
│       ├── 10_spec_upr_Igra.sql
│       ├── 11_spec_upr_TurnirPartija.sql
│       ├── 12_api_win.sql
│       ├── 13a_Testovi_Prijava_Registracija.sql
│       ├── 13b_Testovi_Clanovi.sql
│       ├── 13c_Testovi_Igre.sql
│       ├── 13d_Testovi_Turniri.sql
│       ├── 13e_Testovi_Statistika_Ucesce_Triger.sql
│       └── Turnir.ssmssqlproj
├── app/
│   └── Projekat_Turnir/               # Visual Studio solution (C# / .NET 8 / WinForms)
│       ├── Projekat_Turnir.sln
│       ├── BrokerBazePodataka/        # Database access layer (Broker singleton)
│       │   ├── Broker.cs
│       │   ├── BrokerBazePodataka.csproj
│       │   └── DbConnection.cs
│       ├── Domen/                     # Domain classes and enums
│       │   ├── Administrator.cs
│       │   ├── Clan.cs
│       │   ├── Igra.cs
│       │   ├── Igrac.cs
│       │   ├── Korisnik.cs
│       │   ├── Moderator.cs
│       │   ├── Partija.cs
│       │   ├── Plasman.cs
│       │   ├── PrikazModeli.cs
│       │   ├── Rang.cs
│       │   ├── Turnir.cs
│       │   ├── Ucesce.cs
│       │   ├── Uloga.cs
│       │   └── Domen.csproj
│       └── Forme/                     # Windows Forms UI layer
│           ├── DodajClana.cs
│           ├── DodajIgru.cs
│           ├── DodajTurnir.cs
│           ├── GlavnaForma.cs
│           ├── Prijava.cs
│           ├── PrikazClanova.cs
│           ├── PrikazDetaljaUcesca.cs
│           ├── PrikazIgara.cs
│           ├── PrikazTurnira.cs
│           ├── PrikazUcescaIgraca.cs
│           ├── PrikazUcescaModeratora.cs
│           ├── Registracija.cs
│           ├── Sesija.cs
│           ├── StatistikaIgraca.cs
│           ├── UpravljajClanom.cs
│           ├── UpravljajIgrom.cs
│           ├── UpravljajTurnirom.cs
│           ├── Program.cs
│           └── Forme.csproj
└── README.md
```

---

## Getting Started

### Prerequisites

- Microsoft SQL Server 2019 or later
- SQL Server Management Studio (SSMS) 19 or later
- Visual Studio 2022 with .NET Desktop Development workload (.NET 8)

### Database Setup

1. Open SSMS and connect to your SQL Server instance.
2. Open the solution file `database/Turnir.slnx` in SSMS, or run the scripts manually from `database/Turnir/` **in order** (01 through 12):
   ```
   01_KreiranjeBaze.sql
   02_KreiranjeSchemaIUloga.sql
   03_KreiranjeTabela.sql
   04_UnosDemoPodataka.sql
   05_impl_Pogledi.sql
   05b_impl_Trigeri.sql
   06_impl_Funkcije.sql
   07_spec_Pogledi.sql
   08_spec_Funkcije.sql
   09_spec_upr_Clan.sql
   09b_spec_upr_VratiPodatke.sql
   10_spec_upr_Igra.sql
   11_spec_upr_TurnirPartija.sql
   12_api_win.sql
   ```
3. Optionally run the test scripts (`13a`–`13e`) to verify the setup.

### Application Setup

1. Open `app/Projekat_Turnir/Projekat_Turnir.sln` in Visual Studio 2022.
2. Update the connection string in `BrokerBazePodataka` to point to your SQL Server instance.
3. Build and run the solution (`F5`).

---

## Demo Data

The script `04_UnosDemoPodataka.sql` inserts a ready-made dataset including:
- 7 club members (3 players, 2 moderators, 2 administrators)
- 5 games (including expansions: *Blitz Šah* as expansion of *Šah*, *Monopoly Plus* as expansion of *Monopoly*)
- 3 tournaments with matches and participation records

Demo credentials (from demo data):
| Username | Password | Role |
|----------|----------|------|
| `marko.p` | `pass123` | Player |
| `jelena.i` | `pass123` | Moderator |
| `tamara.m` | `admin123` | Admin |

---

## Acknowledgements

- **Institution:** Faculty of Organizational Sciences, University of Belgrade
- **Course:** Programiranje repozitorijuma podataka (*Data Repository Programming*), 4th year
- **Mentor:** Dr Saša D. Lazarević, Full Professor
- **Assistants:** MSc Tatjana Stojanović, Kristina Jovanović
- **Database:** Microsoft SQL Server
- **Application:** C# / .NET 8 / Windows Forms
- **PDF Export:** iText 7
