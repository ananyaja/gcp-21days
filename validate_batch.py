import argparse
import csv
from pathlib import Path
import sys


REQUIRED_COLUMNS = ["order_id", "amount", "quantity"]
MIN_AMOUNT = 0.0
MIN_QUANTITY = 1


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Explicitly validate batch CSV rows and quarantine invalid records."
    )
    parser.add_argument(
        "--input-csv",
        required=True,
        help="Path to raw input CSV file (e.g., data/raw/orders_2026-11-29.csv)",
    )
    parser.add_argument(
        "--valid-out",
        required=True,
        help="Path to write valid rows CSV (e.g., data/staged/valid_orders.csv)",
    )
    parser.add_argument(
        "--rejected-out",
        required=True,
        help="Path to write quarantined rows CSV (e.g., data/quarantine/rejected_rows.csv)",
    )
    return parser.parse_args()


def validate_row(row: dict[str, str]) -> list[str]:
    reasons: list[str] = []

    order_id = (row.get("order_id") or "").strip()
    if not order_id:
        reasons.append("missing_order_id")

    raw_amount = (row.get("amount") or "").strip()
    if not raw_amount:
        reasons.append("missing_amount")
    else:
        try:
            amount = float(raw_amount)
            if amount < MIN_AMOUNT:
                reasons.append("amount_below_min")
        except ValueError:
            reasons.append("invalid_amount_type")

    raw_qty = (row.get("quantity") or "").strip()
    if not raw_qty:
        reasons.append("missing_quantity")
    else:
        try:
            qty = int(raw_qty)
            if qty < MIN_QUANTITY:
                reasons.append("quantity_below_min")
        except ValueError:
            reasons.append("invalid_quantity_type")

    return reasons


def run_validation(input_path: Path, valid_path: Path, rejected_path: Path) -> None:
    if not input_path.exists():
        print(f"ERROR: Input file does not exist: {input_path}", file=sys.stderr)
        sys.exit(1)

    with input_path.open("r", newline="", encoding="utf-8") as infile:
        reader = csv.DictReader(infile)
        if not reader.fieldnames:
            print("ERROR: Input CSV has no header row.", file=sys.stderr)
            sys.exit(1)

        missing_cols = [col for col in REQUIRED_COLUMNS if col not in reader.fieldnames]
        if missing_cols:
            print(
                f"ERROR: Missing required columns: {', '.join(missing_cols)}",
                file=sys.stderr,
            )
            sys.exit(1)

        valid_path.parent.mkdir(parents=True, exist_ok=True)
        rejected_path.parent.mkdir(parents=True, exist_ok=True)

        fieldnames = list(reader.fieldnames)
        rejected_fieldnames = fieldnames + ["rejection_reason"]

        total_count = 0
        valid_count = 0
        rejected_count = 0

        with (
            valid_path.open("w", newline="", encoding="utf-8") as valid_file,
            rejected_path.open("w", newline="", encoding="utf-8") as rejected_file,
        ):
            valid_writer = csv.DictWriter(valid_file, fieldnames=fieldnames)
            rejected_writer = csv.DictWriter(rejected_file, fieldnames=rejected_fieldnames)

            valid_writer.writeheader()
            rejected_writer.writeheader()

            for row in reader:
                total_count += 1
                reasons = validate_row(row)
                if not reasons:
                    valid_writer.writerow(row)
                    valid_count += 1
                else:
                    quarantined = dict(row)
                    quarantined["rejection_reason"] = ";".join(reasons)
                    rejected_writer.writerow(quarantined)
                    rejected_count += 1

    print(f"Total rows read : {total_count}")
    print(f"Valid rows saved: {valid_count} -> {valid_path}")
    print(f"Rejected rows   : {rejected_count} -> {rejected_path}")


def main() -> None:
    args = parse_args()
    run_validation(
        input_path=Path(args.input_csv),
        valid_path=Path(args.valid_out),
        rejected_path=Path(args.rejected_out),
    )


if __name__ == "__main__":
    main()
