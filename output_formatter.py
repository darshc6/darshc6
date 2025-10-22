"""
Output formatters for scraped product data.
"""

import json
import csv
from typing import List
from datetime import datetime
from scraper_base import Product
import pandas as pd
from rich.console import Console
from rich.table import Table
from rich import box


class OutputFormatter:
    """Handles various output formats for scraped products."""

    @staticmethod
    def to_json(products: List[Product], filename: str = None, pretty: bool = True) -> str:
        """
        Convert products to JSON format.

        Args:
            products: List of Product objects
            filename: Optional filename to save to
            pretty: Whether to pretty-print JSON

        Returns:
            JSON string
        """
        data = {
            'scrape_date': datetime.now().isoformat(),
            'total_products': len(products),
            'products': [p.to_dict() for p in products]
        }

        json_str = json.dumps(data, indent=2 if pretty else None, ensure_ascii=False)

        if filename:
            with open(filename, 'w', encoding='utf-8') as f:
                f.write(json_str)
            print(f"Saved {len(products)} products to {filename}")

        return json_str

    @staticmethod
    def to_csv(products: List[Product], filename: str = 'products.csv'):
        """
        Convert products to CSV format.

        Args:
            products: List of Product objects
            filename: CSV filename
        """
        if not products:
            print("No products to save")
            return

        # Convert to list of dicts
        data = [p.to_dict() for p in products]

        # Flatten nested fields
        for item in data:
            item['all_images'] = '|'.join(item.get('all_images', []))
            item['sizes'] = '|'.join(item.get('sizes', []))
            item['colors'] = '|'.join(item.get('colors', []))

        # Write to CSV
        with open(filename, 'w', newline='', encoding='utf-8') as f:
            if data:
                writer = csv.DictWriter(f, fieldnames=data[0].keys())
                writer.writeheader()
                writer.writerows(data)

        print(f"Saved {len(products)} products to {filename}")

    @staticmethod
    def to_excel(products: List[Product], filename: str = 'products.xlsx'):
        """
        Convert products to Excel format.

        Args:
            products: List of Product objects
            filename: Excel filename
        """
        if not products:
            print("No products to save")
            return

        # Convert to DataFrame
        data = [p.to_dict() for p in products]
        df = pd.DataFrame(data)

        # Convert list columns to strings
        for col in ['all_images', 'sizes', 'colors']:
            if col in df.columns:
                df[col] = df[col].apply(lambda x: '|'.join(x) if isinstance(x, list) else x)

        # Save to Excel
        df.to_excel(filename, index=False, engine='openpyxl')
        print(f"Saved {len(products)} products to {filename}")

    @staticmethod
    def print_summary(products: List[Product], max_display: int = 20):
        """
        Print a beautiful summary table of products using Rich.

        Args:
            products: List of Product objects
            max_display: Maximum number of products to display
        """
        console = Console()

        # Create summary stats
        console.print(f"\n[bold green]Scraping Results[/bold green]")
        console.print(f"Total products found: [bold]{len(products)}[/bold]")

        if not products:
            return

        # Calculate stats
        in_stock = sum(1 for p in products if p.in_stock)
        on_sale = sum(1 for p in products if p.sale_price)

        console.print(f"In stock: [bold]{in_stock}[/bold]")
        console.print(f"On sale: [bold]{on_sale}[/bold]")

        # Create table
        table = Table(
            title=f"\nProduct Details (showing {min(max_display, len(products))} of {len(products)})",
            box=box.ROUNDED,
            show_lines=True
        )

        table.add_column("Name", style="cyan", no_wrap=False, max_width=40)
        table.add_column("Price", style="green", justify="right")
        table.add_column("Stock", justify="center")
        table.add_column("Colors", justify="center")
        table.add_column("Sizes", justify="center")

        # Add rows
        for product in products[:max_display]:
            stock_emoji = "✅" if product.in_stock else "❌"
            price_display = f"{product.price}"
            if product.sale_price:
                price_display = f"[red]{product.sale_price}[/red] [dim strikethrough]{product.price}[/dim strikethrough]"

            color_count = len(product.colors) if product.colors else 0
            size_count = len(product.sizes) if product.sizes else 0

            table.add_row(
                product.name[:40] + "..." if len(product.name) > 40 else product.name,
                price_display,
                stock_emoji,
                str(color_count) if color_count > 0 else "-",
                str(size_count) if size_count > 0 else "-"
            )

        console.print(table)

        if len(products) > max_display:
            console.print(f"\n[dim]... and {len(products) - max_display} more products[/dim]")

    @staticmethod
    def save_all_formats(products: List[Product], base_filename: str = 'products'):
        """
        Save products in all available formats.

        Args:
            products: List of Product objects
            base_filename: Base filename (without extension)
        """
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')

        # JSON
        json_file = f"{base_filename}_{timestamp}.json"
        OutputFormatter.to_json(products, json_file)

        # CSV
        csv_file = f"{base_filename}_{timestamp}.csv"
        OutputFormatter.to_csv(products, csv_file)

        # Excel
        try:
            excel_file = f"{base_filename}_{timestamp}.xlsx"
            OutputFormatter.to_excel(products, excel_file)
        except ImportError:
            print("openpyxl not installed, skipping Excel export")

        print(f"\nAll formats saved with timestamp: {timestamp}")
