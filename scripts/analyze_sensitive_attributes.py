import os
from collections import Counter, defaultdict
from pathlib import Path

path = os.environ.get(
    "CORRECTMATCH_CENSUS_PATH",
    str(Path(__file__).resolve().parents[1] / "data" / "Amostra_Pessoas_43.txt"),
)
attributes = ["race", "religion", "vision", "hearing", "walking", "intellectual", "same_sex"]
valid = {
    "race": set("12345"),
    "religion": None,
    "vision": set("1234"),
    "hearing": set("1234"),
    "walking": set("1234"),
    "intellectual": set("12"),
    "same_sex": set("01"),
}
profiles = {n: {name: defaultdict(Counter) for name in attributes} for n in (4, 5)}
valid_totals = Counter()
same_sex_count = 0
n_rows = 0


def field(row, start, end):
    return row[start - 1 : end].strip()


def number(row, start, end):
    value = field(row, start, end)
    return int(value) if value else 0


for row in open(path, encoding="ascii"):
    n_rows += 1
    q4 = (number(row, 62, 64), number(row, 58, 58), number(row, 158, 158), number(row, 3, 7))
    q5 = q4 + (number(row, 200, 203),)
    values = {
        "race": field(row, 68, 68),
        "religion": field(row, 396, 398),
        "vision": field(row, 70, 70),
        "hearing": field(row, 71, 71),
        "walking": field(row, 72, 72),
        "intellectual": field(row, 73, 73),
    }
    relationship = field(row, 54, 55)
    if relationship.isdigit() and 1 <= int(relationship) <= 20:
        same_sex = "1" if relationship == "03" else "0"
        same_sex_count += relationship == "03"
        valid_totals["same_sex"] += 1
        values["same_sex"] = same_sex
    for name, value in values.items():
        is_valid = value.isdigit() and value != "999" if name == "religion" else value in valid[name]
        if not is_valid:
            continue
        valid_totals[name] += 1
        for qn, profile in ((4, q4), (5, q5)):
            profiles[qn][name][profile][value] += 1

print(f"N={n_rows}; explicit_same_sex_relationship={same_sex_count}; relationship_valid={valid_totals['same_sex']}; prevalence={same_sex_count/n_rows:.8%}")
for qn in (4, 5):
    print(f"QI{qn}")
    for name in attributes + ["same_sex"]:
        groups = profiles[qn][name]
        if not groups:
            continue
        known = sum(sum(c.values()) for c in groups.values())
        homogeneous = sum(sum(c.values()) for c in groups.values() if len(c) == 1)
        homogeneous_groups = sum(len(c) == 1 for c in groups.values())
        print(
            name,
            f"known={known}",
            f"homogeneous={homogeneous}",
            f"homogeneous_pct_all={homogeneous/n_rows:.8%}",
            f"homogeneous_pct_valid={homogeneous/known:.8%}",
            f"profiles={len(groups)}",
            f"homogeneous_profiles={homogeneous_groups}",
        )
