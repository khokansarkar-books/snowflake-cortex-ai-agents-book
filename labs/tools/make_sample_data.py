"""Generate the Meridian Retail Group sample data used by the labs.

The output is committed to the repository, so you only need this script if you
want to change the data. It is deterministic: the same seed gives the same files.

    python labs/tools/make_sample_data.py

Writes CSV files to labs/data/ and sample PDFs to labs/data/docs/.
Every person, store, order, GSTIN and bank detail is invented.
"""
from __future__ import annotations

import csv
import datetime as dt
import random
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / "data"
DOCS = DATA / "docs"
SEED = 2027


def write_csv(name: str, header: list[str], rows: list[list]) -> None:
    DATA.mkdir(parents=True, exist_ok=True)
    with open(DATA / name, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)


# --------------------------------------------------------------------------
# Stores and products
# --------------------------------------------------------------------------
STORES = [
    # store_id, store_name, region, city, country
    (0, "Meridian Online", "Online", "Bengaluru", "IN"),
    (101, "Connaught Place", "North", "New Delhi", "IN"),
    (108, "Sector 29", "North", "Gurugram", "IN"),
    (118, "Andheri West", "West", "Mumbai", "IN"),
    (126, "Koregaon Park", "West", "Pune", "IN"),
    (131, "SG Highway", "West", "Ahmedabad", "IN"),
    (204, "Indiranagar", "South", "Bengaluru", "IN"),
    (212, "T Nagar", "South", "Chennai", "IN"),
    (219, "Banjara Hills", "South", "Hyderabad", "IN"),
    (305, "Park Street", "East", "Kolkata", "IN"),
    (311, "Salt Lake", "East", "Kolkata", "IN"),
    (322, "Saheed Nagar", "East", "Bhubaneswar", "IN"),
]

PRODUCTS = [
    # product_id, product_name, category, unit_price_inr, unit_cost_inr
    (5001, "Aurora 43-inch 4K Smart TV", "Electronics", 27990, 21500),
    (5002, "Aurora 55-inch 4K Smart TV", "Electronics", 41990, 33200),
    (5003, "PulseBeat Wireless Earbuds", "Electronics", 2499, 1350),
    (5004, "PulseBeat Bluetooth Speaker", "Electronics", 3499, 2100),
    (5005, "Nimbus 10000 mAh Power Bank", "Electronics", 1299, 720),
    (5101, "FrostLine 260 L Refrigerator", "Home Appliances", 26490, 20800),
    (5102, "FrostLine 340 L Refrigerator", "Home Appliances", 36990, 29400),
    (5103, "AquaPure RO Water Purifier", "Home Appliances", 13990, 9900),
    (5104, "BreezeMax 1.5 Ton Split AC", "Home Appliances", 38990, 31000),
    (5105, "SpinWell 7 kg Washing Machine", "Home Appliances", 21990, 16900),
    (5201, "Cotton Kurta, Indigo", "Apparel", 1299, 520),
    (5202, "Linen Shirt, White", "Apparel", 1799, 760),
    (5203, "Denim Jeans, Slim Fit", "Apparel", 2199, 980),
    (5204, "Silk Saree, Banarasi", "Apparel", 6999, 3600),
    (5205, "Winter Jacket, Quilted", "Apparel", 3499, 1650),
    (5301, "TrailRun Sports Shoes", "Footwear", 3299, 1700),
    (5302, "Leather Formal Shoes", "Footwear", 3999, 2050),
    (5303, "Comfort Slip-on Sandals", "Footwear", 899, 380),
    (5401, "Basmati Rice 5 kg", "Grocery", 749, 590),
    (5402, "Cold-Pressed Groundnut Oil 1 L", "Grocery", 289, 215),
    (5403, "Assam Tea 500 g", "Grocery", 349, 240),
    (5404, "Diwali Dry Fruit Gift Box", "Grocery", 1499, 980),
    (5501, "Non-stick Cookware Set, 5 piece", "Home & Kitchen", 3999, 2300),
    (5502, "Steel Pressure Cooker 5 L", "Home & Kitchen", 2499, 1520),
    (5503, "Mixer Grinder 750 W", "Home & Kitchen", 4299, 2950),
    (5504, "Cotton Bedsheet Set, Double", "Home & Kitchen", 1599, 760),
]


def make_dimensions() -> None:
    write_csv("dim_store.csv", ["store_id", "store_name", "region", "city", "country"],
              [list(s) for s in STORES])
    write_csv("dim_product.csv",
              ["product_id", "product_name", "category", "list_price_inr", "unit_cost_inr"],
              [list(p) for p in PRODUCTS])


# --------------------------------------------------------------------------
# Sales lines (1 April 2026 to 20 December 2026) and daily stock (October 2026)
# --------------------------------------------------------------------------
def make_sales(rng: random.Random) -> None:
    rows = []
    line_id = 1
    start = dt.date(2026, 4, 1)
    end = dt.date(2026, 12, 20)
    day = start
    while day <= end:
        festive = 1.8 if dt.date(2026, 10, 10) <= day <= dt.date(2026, 11, 10) else 1.0
        for store_id, *_ in STORES:
            n_lines = int(rng.randint(2, 6) * festive)
            for _ in range(n_lines):
                pid, _, category, price, cost = rng.choice(PRODUCTS)
                qty = rng.randint(1, 4) if category in ("Grocery", "Apparel") else 1
                gross = price * qty
                discount = round(gross * rng.choice([0, 0, 0.05, 0.10, 0.15]), 2)
                tax = round((gross - discount) * 0.18 / 1.18, 2)  # GST included in price
                rows.append([line_id, day.isoformat(), store_id, pid, qty,
                             f"{gross:.2f}", f"{discount:.2f}", f"{tax:.2f}", f"{cost:.2f}"])
                line_id += 1
        day += dt.timedelta(days=1)
    write_csv("fact_sales_line.csv",
              ["sale_line_id", "sale_date", "store_id", "product_id", "quantity",
               "line_amount_inr", "discount_inr", "tax_inr", "unit_cost_inr"], rows)


def make_stock(rng: random.Random) -> None:
    rows = []
    day = dt.date(2026, 10, 1)
    levels = {}
    for store_id, *_ in STORES:
        if store_id == 0:
            continue
        for pid, *_ in PRODUCTS:
            levels[(store_id, pid)] = rng.randint(10, 60)
    while day <= dt.date(2026, 10, 31):
        for (store_id, pid), qty in sorted(levels.items()):
            rows.append([day.isoformat(), store_id, pid, qty])
            change = rng.randint(-3, 3)
            if qty + change < 3:
                change = rng.randint(15, 30)  # restock
            levels[(store_id, pid)] = qty + change
        day += dt.timedelta(days=1)
    write_csv("fact_stock_daily.csv",
              ["snapshot_date", "store_id", "product_id", "quantity_on_hand"], rows)


# --------------------------------------------------------------------------
# Customer reviews. days_ago is turned into a real date when the data is loaded,
# so "last 7 days" filters in the book always find rows.
# --------------------------------------------------------------------------
REVIEWS = [
    # store_id, product_id, days_ago, text
    (118, 5001, 1, "The TV arrived with a cracked screen. The box looked fine, so it must have happened before packing. I want a replacement."),
    (118, 5003, 2, "Earbuds sound great and the battery lasts all day. Good value for the price."),
    (204, 5101, 3, "Delivery was four days late and nobody called to explain. The fridge itself works well."),
    (204, 5204, 1, "Beautiful saree, exactly like the photo. The staff at Indiranagar helped me choose the colour."),
    (101, 5104, 4, "AC was installed on time but it makes a rattling noise at night. Possible loose part in the outdoor unit."),
    (101, 5203, 5, "Jeans are too tight at the waist even though I ordered my usual size."),
    (305, 5502, 2, "प्रेशर कुकर की सीटी दूसरे दिन ही टूट गई। सेफ्टी वाल्व से भाप लीक हो रही है, यह खतरनाक लगता है।"),
    (305, 5404, 3, "Gift box was missing two of the dry fruit packets listed on the label."),
    (212, 5302, 6, "Leather shoes look smart but the sole started peeling after two weeks."),
    (212, 5401, 1, "Rice quality is good, but the price went up again this month."),
    (219, 5105, 2, "Washing machine stopped mid-cycle twice in the first week and showed error E4."),
    (219, 5001, 6, "Very happy with the TV picture quality. Setup was easy."),
    (126, 5103, 3, "Water purifier was delivered without the wall mounting kit."),
    (126, 5201, 4, "Received a red kurta instead of the indigo one I ordered."),
    (131, 5503, 1, "Mixer grinder jar lid does not lock properly and powder leaks out while grinding. The motor gets very hot."),
    (131, 5301, 7, "Comfortable running shoes, good grip. Would buy again."),
    (108, 5002, 2, "I returned the 55-inch TV two weeks ago and the refund still has not reached my account."),
    (108, 5205, 5, "Jacket is warm but the zip broke on the third day."),
    (0, 5003, 1, "Ordered online, package arrived open and one earbud was missing."),
    (0, 5501, 2, "Cookware coating started coming off after a few uses. Not as described."),
    (0, 5005, 3, "Power bank swelled up after charging overnight. I stopped using it immediately."),
    (0, 5202, 4, "Shirt fits well and the linen feels premium. Fast delivery."),
    (311, 5102, 2, "Fridge door seal is loose and the cooling is weak in the bottom section."),
    (311, 5403, 3, "Tea is fresh and strong. Good price during the offer."),
    (322, 5303, 1, "Sandals are comfortable but the size chart is wrong; I had to exchange for one size up."),
    (322, 5504, 5, "Bedsheet colour faded after the first wash."),
    (118, 5104, 8, "Installation team came on time and was very professional."),
    (204, 5003, 9, "La entrega fue rápida pero los auriculares no se conectan al teléfono."),
    (101, 5101, 10, "Store staff were rude when I asked about the exchange policy."),
    (212, 5004, 11, "Speaker volume is low compared to the old model. Expected more for the price."),
    (219, 5203, 12, "Jeans length is perfect and the fabric is soft."),
    (305, 5001, 13, "Remote control was missing from the TV box."),
    (126, 5502, 14, "Cooker lid gasket is too loose and steam escapes from the side."),
    (131, 5101, 15, "Fridge was delivered on the promised date and the delivery staff installed it."),
    (0, 5204, 16, "Saree is lovely but delivery took ten days instead of three."),
    (108, 5301, 18, "Shoes are fine but the store had no other colours in stock."),
    (311, 5105, 20, "Washing machine drum makes a loud banging noise during spin."),
    (322, 5401, 22, "Rice bag was torn at the bottom when I opened the delivery box."),
    (118, 5202, 25, "Billing counter queue was very long on Saturday evening."),
    (204, 5503, 27, "Mixer works well, strong motor, good for idli batter."),
]


def make_reviews() -> None:
    rows = [[i + 1, s, p, d, t] for i, (s, p, d, t) in enumerate(REVIEWS)]
    write_csv("reviews_raw.csv", ["review_id", "store_id", "product_id", "days_ago", "review_text"], rows)


# Labelled sample for Example 2.3 and the evaluation chapters.
TOPIC_SAMPLE = [
    ("The TV arrived with a cracked screen and I want a replacement.", "product quality"),
    ("Delivery was four days late and nobody called.", "delivery"),
    ("My refund for the returned TV has not arrived after two weeks.", "returns and refunds"),
    ("Rice is good but the price keeps going up.", "price"),
    ("Staff were rude when I asked about exchanges.", "store experience"),
    ("Zip on the jacket broke on the third day.", "product quality"),
    ("The parcel arrived open and an earbud was missing.", "delivery"),
    ("Queue at the billing counter was very long.", "store experience"),
    ("I want to send back the shoes, how do I get my money back?", "returns and refunds"),
    ("Great discount during the Diwali sale.", "price"),
    ("Washing machine stops mid-cycle with error E4.", "product quality"),
    ("Saree took ten days to arrive instead of three.", "delivery"),
    ("The store was clean and the staff were helpful.", "store experience"),
    ("The speaker is too expensive for what it does.", "price"),
    ("Exchange for a bigger size took one visit, easy.", "returns and refunds"),
    ("I like the colour of the bedsheet.", "other"),
    ("Do you sell gift cards?", "other"),
    ("Cookware coating peeled after a few uses.", "product quality"),
    ("Fridge delivered on the promised date.", "delivery"),
    ("Refund was credited within three days, thank you.", "returns and refunds"),
]

ISSUE_LABELS = [
    ("The TV arrived with a cracked screen.", "DEF", "meera.iyer"),
    ("Received a red kurta instead of the indigo one I ordered.", "WRG", "meera.iyer"),
    ("Water purifier came without the wall mounting kit.", "MSP", "meera.iyer"),
    ("Jeans are too tight even in my usual size.", "FIT", "arjun.mehta"),
    ("Delivery was four days late.", "LTD", "arjun.mehta"),
    ("Very happy with the picture quality.", "NONE", "arjun.mehta"),
    ("Sole started peeling after two weeks.", "DEF", "meera.iyer"),
    ("Gift box was missing two packets.", "MSP", "meera.iyer"),
    ("Sandals size chart is wrong, needed one size up.", "FIT", "arjun.mehta"),
    ("Saree took ten days instead of three.", "LTD", "arjun.mehta"),
    ("Remote control missing from the TV box.", "MSP", "meera.iyer"),
    ("Got the 43-inch model but I ordered the 55-inch.", "WRG", "meera.iyer"),
    ("Zip broke on the third day.", "DEF", "arjun.mehta"),
    ("Good grip and comfortable.", "NONE", "arjun.mehta"),
    ("Washing machine drum bangs during spin.", "DEF", "meera.iyer"),
    ("Shirt sleeves are too short for the size.", "FIT", "meera.iyer"),
    ("Parcel came a week after the promised date.", "LTD", "arjun.mehta"),
    ("Tea is fresh and strong.", "NONE", "arjun.mehta"),
    ("Mixer jar lid does not lock.", "DEF", None),   # not yet reviewed by an expert
    ("Bedsheet colour faded after one wash.", "DEF", None),
]


def make_labels() -> None:
    write_csv("review_topic_sample.csv", ["review_id", "review_text", "true_topic"],
              [[i + 1, t, lab] for i, (t, lab) in enumerate(TOPIC_SAMPLE)])
    write_csv("review_issues_labels_raw.csv", ["label_id", "review_text", "expected_code", "reviewed_by"],
              [[i + 1, t, c, r or ""] for i, (t, c, r) in enumerate(ISSUE_LABELS)])


# --------------------------------------------------------------------------
# Orders, customers, defects, promotions, evaluation questions
# --------------------------------------------------------------------------
FIRST = ["Aarav", "Diya", "Kabir", "Ananya", "Rohan", "Ishita", "Vikram", "Sneha", "Arjun", "Priya",
         "Rahul", "Neha", "Karan", "Pooja", "Aditya", "Meera", "Sanjay", "Kavya", "Nikhil", "Riya"]
LAST = ["Sharma", "Iyer", "Banerjee", "Reddy", "Patel", "Nair", "Gupta", "Das", "Menon", "Joshi"]


def make_orders(rng: random.Random) -> None:
    customers, orders = [], []
    for i in range(20):
        cid = 9001 + i
        first, last = FIRST[i], rng.choice(LAST)
        customers.append([cid, f"{first} {last}", f"+91-90000-{10000 + i * 37:05d}",
                          f"{first.lower()}.{last.lower()}@example.com", rng.choice(STORES[1:])[0]])
    statuses = ["DELIVERED", "DELIVERED", "DELIVERED", "SHIPPED", "PROCESSING", "RETURNED"]
    for i in range(20):
        oid = f"MR-2026-{12340 + i:07d}"
        delivered = dt.date(2026, 12, 1) + dt.timedelta(days=rng.randint(0, 20))
        status = statuses[i % len(statuses)]
        eligible = (delivered + dt.timedelta(days=10)).isoformat() if status == "DELIVERED" else ""
        orders.append([oid, customers[i][0], status, delivered.isoformat(), rng.randint(1, 4), eligible])
    # The order used in the book's examples
    orders[5] = ["MR-2026-0012345", 9006, "DELIVERED", "2026-12-18", 2, "2026-12-28"]
    write_csv("customers.csv", ["customer_id", "customer_name", "phone", "email", "home_store_id"], customers)
    write_csv("orders.csv", ["order_id", "customer_id", "status", "delivery_date", "item_count",
                             "return_eligible_until"], orders)


def make_misc() -> None:
    write_csv("open_defects.csv", ["defect_id", "product_id", "defect_description", "opened_on"], [
        ["DF-2026-041", 5502, "Pressure cooker safety valve or whistle fails and steam leaks", "2026-11-28"],
        ["DF-2026-043", 5503, "Mixer grinder jar lid does not lock; motor overheats", "2026-12-02"],
        ["DF-2026-047", 5005, "Power bank battery swells after overnight charging", "2026-12-09"],
    ])
    write_csv("promo_briefs.csv", ["promo_id", "promo_name", "brief_text"], [
        ["P-DIW-26", "Diwali Dhamaka 2026",
         "Diwali Dhamaka runs from 10 October to 10 November 2026 in all stores and online. "
         "Electronics and Home Appliances get 10% off, up to INR 5,000 per bill. Dry fruit gift boxes "
         "are buy two get one free. Not valid with staff discount. Stores must show the Diwali "
         "promotion display at the entrance and near the billing counter."],
        ["P-WIN-26", "Winter Wardrobe 2026",
         "Winter Wardrobe runs from 1 December 2026 to 15 January 2027 in North and East stores only. "
         "Jackets and knitwear get 15% off. Online orders are excluded. Exchanges allowed within 15 days."],
        ["P-KIT-26", "Kitchen Upgrade",
         "Kitchen Upgrade runs all year in stores with a demo counter. Customers who exchange an old "
         "pressure cooker or mixer get INR 500 off a new one. The old item must be handed in at the store."],
    ])
    write_csv("policy_questions.csv", ["question_id", "question_text", "expected_file", "expected_chunk_no"], [
        [1, "Can a customer return a TV that arrived with a cracked screen?", "returns/returns-policy-2026.pdf", 0],
        [2, "How many days does a customer have to return apparel?", "returns/returns-policy-2026.pdf", 0],
        [3, "Is the refrigerator compressor covered by warranty?", "warranty/warranty-appliances-2026.pdf", 0],
        [4, "What happens if delivery is late?", "delivery/delivery-policy-2026.pdf", 0],
    ])
    write_csv("sales_agent_results.csv", ["run_id", "question_id", "question_type", "answer_correct"], [
        ["run-2026-12-20", i + 1, qt, ok] for i, (qt, ok) in enumerate(
            # simple metric 19/20 and ranking 10/10 meet the 0.95 bar; comparison 9/10
            # meets 0.85; trend 7/10 fails, so Example 10.2 shows one failing type.
            [("simple metric", True)] * 19 + [("simple metric", False)]
            + [("ranking", True)] * 10
            + [("comparison", True)] * 9 + [("comparison", False)]
            + [("trend", True)] * 7 + [("trend", False)] * 3)
    ])
    write_csv("question_type_bars.csv", ["question_type", "bar"], [
        ["simple metric", 0.95], ["ranking", 0.95], ["comparison", 0.85], ["trend", 0.85]])
    write_csv("wave1_users.csv", ["user_name", "role_name"],
              [[f"REGIONAL_MANAGER_{i:02d}", "REGIONAL_MANAGER"] for i in range(1, 31)])


# --------------------------------------------------------------------------
# PDFs: three policies and three supplier invoices
# --------------------------------------------------------------------------
POLICIES = {
    "returns/returns-policy-2026.pdf": ("Meridian Retail Group: Returns and Refunds Policy (2026)", [
        ("1. Who this applies to", "This policy applies to purchases made in Meridian stores in India and on the Meridian website."),
        ("2. Return windows", "Apparel and footwear can be returned within 15 days of delivery if unused and with tags. "
         "Electronics and home appliances can be returned within 10 days of delivery. Grocery items cannot be returned once opened."),
        ("3. Damaged on arrival", "If a product such as a television arrives damaged, for example with a cracked screen, the "
         "customer must report it within 48 hours of delivery with photos. Meridian replaces the product or gives a full refund. "
         "The customer does not pay for the return pickup."),
        ("4. Electronics returns", "Returned electronics must include all accessories, including the remote control, cables and manuals. "
         "Opened electronics without a fault are not eligible for return, only for exchange within 7 days."),
        ("5. Refund timing", "Refunds go back to the original payment method within 7 working days after the returned item passes inspection."),
    ]),
    "warranty/warranty-appliances-2026.pdf": ("Meridian Retail Group: Warranty for Home Appliances (2026)", [
        ("1. Standard warranty", "All FrostLine refrigerators, SpinWell washing machines and BreezeMax air conditioners carry a one-year comprehensive warranty from the date of invoice."),
        ("2. Compressor and motor", "The refrigerator compressor is covered for ten years and the washing machine motor for five years. "
         "Gas refilling is covered only in the first year."),
        ("3. Exclusions", "Damage from voltage fluctuation without a stabiliser, physical damage and installation by a third party are not covered."),
        ("4. How to claim", "Customers call the service line or visit any store with the invoice. A technician visits within 72 hours in metro cities."),
    ]),
    "delivery/delivery-policy-2026.pdf": ("Meridian Retail Group: Delivery Policy (2026)", [
        ("1. Delivery times", "Metro cities: 2 to 3 days. Other cities: 4 to 7 days. Large appliances include free installation on delivery."),
        ("2. Late delivery", "If delivery is more than 2 days later than the promised date, the customer gets a INR 250 voucher automatically. "
         "Customers can cancel a late order for a full refund."),
        ("3. Damaged or open packages", "Customers should refuse a package that arrives open or damaged, or report it within 48 hours with photos."),
    ]),
}

INVOICES = [
    # path, number, supplier, gstin, date, lines[(desc, qty, unit)], declared_subtotal
    ("invoices/acme/INV-2026-0912.pdf", "INV-2026-0912", "Acme Electronics Distributors Pvt Ltd", "27AABCA1234C1Z5",
     "2026-11-14", [("Aurora 43-inch 4K Smart TV", 10, 21500), ("PulseBeat Wireless Earbuds", 50, 1350)], None),
    ("invoices/coolair/CA-77812.pdf", "CA-77812", "CoolAir Appliances LLP", "29AAFFC9876K1Z2",
     "2026-11-20", [("BreezeMax 1.5 Ton Split AC", 6, 31000), ("Installation kit", 6, 1200)], None),
    # This invoice has a subtotal that does not match its lines, and an invalid GSTIN,
    # so Example 5.4 sends it to the review queue.
    ("invoices/kitchenpro/KP-2026-118.pdf", "KP-2026-118", "KitchenPro Wholesale", "33ABCDE1234F1",
     "2026-12-03", [("Steel Pressure Cooker 5 L", 40, 1520), ("Mixer Grinder 750 W", 20, 2950)], 120000),
]


def make_pdfs() -> None:
    from reportlab.lib.pagesizes import A4
    from reportlab.lib.styles import getSampleStyleSheet
    from reportlab.lib.units import mm
    from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle, PageBreak
    from reportlab.lib import colors

    styles = getSampleStyleSheet()
    for path, (title, sections) in POLICIES.items():
        out = DOCS / "policies" / path
        out.parent.mkdir(parents=True, exist_ok=True)
        doc = SimpleDocTemplate(str(out), pagesize=A4, title=title, author="Meridian Retail Group (fictional)",
                                invariant=1)
        story = [Paragraph(title, styles["Title"]),
                 Paragraph("Sample document for the Snowflake Cortex AI &amp; Agents labs. Fictional company.", styles["Italic"]),
                 Spacer(1, 6 * mm)]
        for head, body in sections:
            story += [Paragraph(head, styles["Heading2"]), Paragraph(body, styles["BodyText"])]
        doc.build(story)

    for path, number, supplier, gstin, date, lines, declared in INVOICES:
        out = DOCS / "supplier" / path
        out.parent.mkdir(parents=True, exist_ok=True)
        doc = SimpleDocTemplate(str(out), pagesize=A4, title=f"Tax invoice {number}", invariant=1)
        subtotal = sum(q * u for _, q, u in lines)
        printed_subtotal = declared if declared is not None else subtotal
        tax = round(printed_subtotal * 0.18, 2)
        data = [["Description", "Quantity", "Unit price (INR)", "Amount (INR)"]]
        data += [[d, str(q), f"{u:,.2f}", f"{q * u:,.2f}"] for d, q, u in lines]
        data += [["", "", "Subtotal", f"{printed_subtotal:,.2f}"],
                 ["", "", "GST 18%", f"{tax:,.2f}"],
                 ["", "", "Grand total", f"{printed_subtotal + tax:,.2f}"]]
        t = Table(data, colWidths=[75 * mm, 25 * mm, 35 * mm, 35 * mm])
        t.setStyle(TableStyle([("GRID", (0, 0), (-1, -4), 0.4, colors.grey),
                               ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#E3F4FB")),
                               ("ALIGN", (1, 1), (-1, -1), "RIGHT")]))
        story = [Paragraph("TAX INVOICE", styles["Title"]),
                 Paragraph(f"<b>Supplier:</b> {supplier}", styles["BodyText"]),
                 Paragraph(f"<b>Supplier GSTIN:</b> {gstin}", styles["BodyText"]),
                 Paragraph(f"<b>Invoice number:</b> {number}", styles["BodyText"]),
                 Paragraph(f"<b>Invoice date:</b> {date}", styles["BodyText"]),
                 Paragraph("<b>Bill to:</b> Meridian Retail Group (fictional), Central Warehouse, Bhiwandi, Maharashtra", styles["BodyText"]),
                 Spacer(1, 6 * mm), t, PageBreak(),
                 Paragraph("Payment details", styles["Heading2"]),
                 Paragraph(f"Account name: {supplier}", styles["BodyText"]),
                 Paragraph("Bank: Example Bank (fictional), Fort Branch, Mumbai", styles["BodyText"]),
                 Paragraph("IFSC code: EXMP0001234", styles["BodyText"]),
                 Paragraph("Payment terms: 30 days from invoice date.", styles["BodyText"])]
        doc.build(story)


def main() -> None:
    rng = random.Random(SEED)
    make_dimensions()
    make_sales(rng)
    make_stock(rng)
    make_reviews()
    make_labels()
    make_orders(rng)
    make_misc()
    make_pdfs()
    print(f"Sample data written to {DATA}")


if __name__ == "__main__":
    main()
