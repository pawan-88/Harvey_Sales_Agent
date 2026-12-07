"""Add a list of target companies (name, domain, industry, country) to Harvey.
Harvey's engine then looks for the right people at each one. Emails nobody."""
import asyncio, csv, sys
from sellbird.state import StateManager
from sellbird.models.company import Company

async def main(path):
    state = StateManager()
    await state.init_db()
    added = 0
    with open(path, encoding="utf-8-sig") as f:
        for r in csv.DictReader(f):
            domain = (r.get("domain") or "").strip().lower()
            if not domain:
                continue
            existed = await state.company_exists(domain)
            await state.add_company(Company(
                name=r["name"].strip(), domain=domain, website="https://" + domain,
                industry=(r.get("industry") or "").strip(), location=(r.get("country") or "").strip(),
                source="target_list", notes="Target account chosen with Pavan"))
            if not existed:
                added += 1
            print(("  already there  " if existed else "  added          ") + r["name"])
    print(f"\n  {added} new target companies added.")

asyncio.run(main(sys.argv[1]))
