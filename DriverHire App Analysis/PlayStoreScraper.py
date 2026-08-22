import argparse
import csv
import json
import os
import time
from datetime import datetime, timezone

from google_play_scraper import Sort, reviews

# ---------------------------------------------------------------------------
# App registry — package IDs confirmed live on Play Store (India) as of Aug 2026.
# Add/remove entries here to change scrape scope.
# ---------------------------------------------------------------------------

APPS = {
    "driveu": {
        "package": "com.humblemobile.consumer",
        "display_name": "DriveU",
    },
    "drivers4me": {
        "package": "com.drivers4me",
        "display_name": "Drivers4Me",
    },
    "carchalak": {
        "package": "com.blazonlabs.carchalak.user",
        "display_name": "CarChalak",
    },
}

DATA_DIR = os.path.join(os.path.dirname(__file__), "data")
RAW_CSV = os.path.join(DATA_DIR, "raw_reviews.csv")
CHECKPOINT_FILE = os.path.join(DATA_DIR, "checkpoint.json")

FIELDNAMES = [
    "review_id",
    "app_key",
    "app_name",
    "package_id",
    "rating",
    "review_date",
    "review_text",
    "thumbs_up_count",
    "reply_content",
    "app_version",
]


def load_checkpoint():
    if os.path.exists(CHECKPOINT_FILE):
        with open(CHECKPOINT_FILE, "r") as f:
            return json.load(f)
    return {}


def save_checkpoint(state):
    with open(CHECKPOINT_FILE, "w") as f:
        json.dump(state, f, indent=2)


def scrape_app(app_key, package_id, display_name, target_count, resume_token=None):
    """Pull reviews for one app, paginating in batches of 200 (Play Store API max per call)."""
    all_reviews = []
    continuation_token = resume_token
    batch_size = 200

    while len(all_reviews) < target_count:
        remaining = target_count - len(all_reviews)
        count_this_batch = min(batch_size, remaining)

        result, continuation_token = reviews(
            package_id,
            lang="en",
            country="in",
            sort=Sort.NEWEST,
            count=count_this_batch,
            continuation_token=continuation_token,
        )

        if not result:
            print(f"  [{display_name}] no more reviews returned, stopping early.")
            break

        for r in result:
            all_reviews.append(
                {
                    "review_id": r.get("reviewId"),
                    "app_key": app_key,
                    "app_name": display_name,
                    "package_id": package_id,
                    "rating": r.get("score"),
                    "review_date": r.get("at").isoformat() if r.get("at") else None,
                    "review_text": (r.get("content") or "").replace("\n", " ").strip(),
                    "thumbs_up_count": r.get("thumbsUpCount", 0),
                    "reply_content": (r.get("replyContent") or "")
                    .replace("\n", " ")
                    .strip(),
                    "app_version": r.get("reviewCreatedVersion"),
                }
            )

        print(f"  [{display_name}] pulled {len(all_reviews)}/{target_count}")

        if continuation_token is None or continuation_token.token is None:
            print(f"  [{display_name}] reached end of available reviews.")
            break

        time.sleep(1)
    return all_reviews, continuation_token


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--count", type=int, default=20000, help="target reviews per app"
    )
    parser.add_argument("--resume", action="store_true", help="resume from checkpoint")
    args = parser.parse_args()

    os.makedirs(DATA_DIR, exist_ok=True)
    checkpoint = load_checkpoint() if args.resume else {}

    write_header = not (args.resume and os.path.exists(RAW_CSV))
    mode = "a" if (args.resume and os.path.exists(RAW_CSV)) else "w"

    with open(RAW_CSV, mode, newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=FIELDNAMES)
        if write_header:
            writer.writeheader()

        for app_key, meta in APPS.items():
            if checkpoint.get(app_key, {}).get("done"):
                print(f"[{meta['display_name']}] already completed, skipping.")
                continue

            print(f"Scraping {meta['display_name']} ({meta['package']})...")
            resume_token = checkpoint.get(app_key, {}).get("token")

            app_reviews, _ = scrape_app(
                app_key, meta["package"], meta["display_name"], args.count, resume_token
            )

            for row in app_reviews:
                writer.writerow(row)
            f.flush()

            checkpoint[app_key] = {
                "done": True,
                "count": len(app_reviews),
                "scraped_at": datetime.now(timezone.utc).isoformat(),
            }
            save_checkpoint(checkpoint)

    print(f"\nDone. Raw reviews written to {RAW_CSV}")


if __name__ == "__main__":
    main()
