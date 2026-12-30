# Green Bay Open Budget

A searchable, plain-English view of the City of Green Bay's money, built from the city's own records.

- **The budget:** about 2,100 line items from the 2025 and 2026 adopted budgets and the 2027 proposed budget (Oct. 29, 2026). Every number cites the page of the city's budget book it came from.
- **Who the city pays:** every payment in the city's monthly check registers, January 2016 through November 2026, about 57,000 payments. Each month is matched to the cent against the total printed on the city's report.
- **Worth a closer look:** budget lines that ran well over their revised budget, and payments that match simple patterns (the same amount twice within two weeks, a sudden big jump, a large round amount). A flag is a question, not an accusation.

## Source files

Every source file is in [`raw_data/`](raw_data), unchanged. [SOURCES.md](SOURCES.md) lists the SHA-256 fingerprint of each one, so anyone can download the same files from the city and confirm they match.

The check registers were provided by the city in answer to a public records request (City of Green Bay Law Department, Dec. 30, 2026), which pointed to the Archive Center. The city has not posted a July 2026 register.

## Data files

| File | What it is | SHA-256 |
|---|---|---|
| data.json | Budget lines | `39aa5be1524d96ac4c7b2781e5007c9a06ebd118e7ec43812deefa17a1edc718` |
| payments.json | Check register payments | `eec87ab4374325f75cdfa964772e3703e071a409078148de77a08d9481b26d27` |

Every change to the data is recorded in this repository's commit history and in CHANGELOG.md.

## What this is not

- The check registers show who was paid and how much. They don't say what a payment was for or which department made it.
- Payroll checks to employees aren't in the register. Payroll taxes, retirement deposits and benefit payments are, and they're labeled.
- Payments to individual people (refunds, reimbursements and the like) are counted, but their names are left out of the site. They're in the original PDFs.

## Who built it

Built by Alan Greenberg on his own time, as a volunteer for his campaign. No company built it or was paid for it.

Paid for by Alan Greenberg for Mayor.
