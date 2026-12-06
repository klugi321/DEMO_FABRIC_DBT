# dbt Core + Microsoft Fabric Warehouse: local setup

This sets up dbt Core on a Windows PC and runs it against a Fabric Warehouse. You sign in with your own work account through the Azure CLI. It needs no admin rights, no service principal and no dbt platform account.

The setup in this folder was checked on 2026-12-04: `dbt debug` passed and `dbt run` built both example models.

## Current configuration

| Item | Value |
|---|---|
| Project folder | `C:\Users\kluge\OneDrive\Desktop\DEMO_FABRIC` |
| Python env | `DEMO_FABRIC\.venv` (Python 3.12, created with `uv`) |
| dbt | dbt Core 1.12.x + `dbt-fabric-samdebruyn` (fabric plugin 1.12.x) |
| dbt project | `DEMO_FABRIC` (project root; `dbt_project.yml` is at the repo root so the Fabric dbt job can import it) |
| Profile file | `C:\Users\kluge\.dbt\profiles.yml` |
| SQL endpoint | `isdvuorvlh4ulfbdwmwduxpaqi-xxarfsqruubelnayovursctsxa.datawarehouse.fabric.microsoft.com` |
| Warehouse (dbt target) | `Warehouse_demo` |
| Lakehouse (read-only from dbt) | `Lakehouse_demo` |
| Schema dbt writes to | `dbt_kluge` |
| Azure tenant | `a5264962-b6be-4fe2-a976-7875cb70dcf1` |

---

## Daily use

Run these in a VS Code terminal (PowerShell):

```powershell
cd C:\Users\kluge\OneDrive\Desktop\DEMO_FABRIC
.venv\Scripts\Activate.ps1
dbt debug     # check the connection
dbt run       # build the models
```

> **Important: always activate the venv first.** There's also a dbt 2.0 binary in `C:\Users\kluge\.local\bin`. Without the venv, `dbt` runs that one, and it isn't set up for Fabric. Run `dbt --version`: it must show **Core 1.x** and the **fabric** plugin.

If you get an authentication or token error, your Azure login has expired. Your organization's policy ends sessions after about 5 days. Sign in again:

```powershell
az logout
az login --tenant "a5264962-b6be-4fe2-a976-7875cb70dcf1"
```

---

## Full setup from scratch

Use this on a new PC or to rebuild the environment.

### Prerequisites in Fabric
- A workspace where you have the **Contributor** role or higher.
- A **Warehouse** in that workspace.
- The workspace's SQL connection string. Find it in the Warehouse settings; it ends in `.datawarehouse.fabric.microsoft.com`. The Warehouse and the Lakehouse share this one endpoint.

### 1. Tools
- **VS Code**, with the Python extension and optionally the *dbt Power User* extension.
- **uv** (Python manager, no admin needed). It's already installed in `C:\Users\kluge\.local\bin`. To install it on another PC:
  ```powershell
  powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
  ```
  uv downloads its own Python, so you don't need to install Python from python.org or the Microsoft Store.
- **Azure CLI**. It's already installed system-wide here (`az version`). If you don't have it and can't get admin rights, install it into the venv instead with `uv pip install azure-cli`.

### 2. Create the Python environment and install dbt
```powershell
cd C:\Users\kluge\OneDrive\Desktop\DEMO_FABRIC
uv venv .venv --python 3.12
uv pip install --python .venv\Scripts\python.exe dbt-core dbt-fabric-samdebruyn
.venv\Scripts\dbt.exe --version     # expect Core 1.x + plugin "fabric"
```

**Why `dbt-fabric-samdebruyn`?** The official `dbt-fabric` adapter needs **Microsoft ODBC Driver 18 for SQL Server**, and installing that needs admin rights. It isn't on this PC (check under *ODBC Data Sources (64-bit) → Drivers*). The samdebruyn fork does the same job without ODBC, because it uses the `mssql-python` driver.

If ODBC Driver 18 is installed, you can use the official adapter instead. Swap it in with `uv pip install dbt-fabric` and add `driver: "ODBC Driver 18 for SQL Server"` to the profile.

### 3. Sign in to Azure
```powershell
az login --tenant "a5264962-b6be-4fe2-a976-7875cb70dcf1"
```
A browser opens. Sign in with the work account that has access to the Fabric workspace.

### 4. Create the dbt project
Already done in this repo. The project lives at the repo root, not in a subfolder. If you ever start over, run `dbt init` inside an empty folder and move its contents to the root, so `dbt_project.yml` sits at the root:
```powershell
.venv\Scripts\dbt.exe init my_fabric_test --skip-profile-setup
```

### 5. Write the profile
Create or edit `C:\Users\kluge\.dbt\profiles.yml`:

```yaml
my_fabric_test:
  target: dev
  outputs:
    dev:
      type: fabric
      server: isdvuorvlh4ulfbdwmwduxpaqi-xxarfsqruubelnayovursctsxa.datawarehouse.fabric.microsoft.com
      port: 1433
      database: Warehouse_demo
      schema: dbt_kluge
      authentication: CLI
      threads: 4
```

Notes:
- With the samdebruyn fork, leave out the `driver:` line.
- `authentication: CLI` reuses your `az login` session.
- `database` must be the **Warehouse**, not the Lakehouse. The Lakehouse SQL endpoint is read-only, so `dbt run` can't create tables there.
- The top-level key (`my_fabric_test`) must match `profile:` in `DEMO_FABRIC\dbt_project.yml`.

### 6. Test
```powershell
.venv\Scripts\Activate.ps1
dbt debug     # must end with "All checks passed!"
dbt run       # builds my_first_dbt_model (table) and my_second_dbt_model (view)
```
Refresh `Warehouse_demo` in Fabric. Both models appear under the `dbt_kluge` schema.

---

## Read Lakehouse data from dbt

Lakehouse tables can't be written by dbt, but the Warehouse can read them because both are in the same workspace. Declare them as a source, for example in `models/sources.yml`:

```yaml
version: 2
sources:
  - name: lakehouse
    database: Lakehouse_demo
    schema: dbo
    tables:
      - name: my_table        # replace with a real Lakehouse table
```

Then use the source in a model:

```sql
select * from {{ source('lakehouse', 'my_table') }}
```

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `dbt --version` shows 2.0.x | The venv isn't active. Run `.venv\Scripts\Activate.ps1`, or call `.venv\Scripts\dbt.exe` directly. |
| `AADSTS70043` / token expired / authentication error | Run `az logout`, then `az login --tenant "a5264962-b6be-4fe2-a976-7875cb70dcf1"`. |
| `python` opens the Microsoft Store | That's only the Store shortcut, not a real Python. Use the venv's Python, or `uv`. |
| ODBC driver not found | You're on the official adapter without ODBC 18. Switch to `dbt-fabric-samdebruyn` and remove `driver:` from the profile. |
| Permission denied creating tables | You need the Contributor role or higher on the workspace, and `database` must be the Warehouse, not the Lakehouse. |

## Alternative with nothing to install
Fabric also has a built-in **dbt job** item. You write and run dbt inside the workspace, with the Warehouse as the target. It's fine for quick tests, but the local setup above is better for real development with Git.
