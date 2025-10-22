#!/usr/bin/env python3
"""
Retail Product Scraper - Main CLI Interface

A robust tool for scraping product information from retail websites.
"""

import argparse
import sys
from rich.console import Console
from rich.progress import Progress, SpinnerColumn, TextColumn
from scraper_factory import ScraperFactory
from output_formatter import OutputFormatter


console = Console()


def main():
    """Main CLI entry point."""

    parser = argparse.ArgumentParser(
        description='Scrape product information from retail websites',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Scrape Aloyoga products
  python main.py https://www.aloyoga.com --output aloyoga_products.json

  # Scrape Lululemon with custom delay and CSV output
  python main.py https://shop.lululemon.com --delay 2.0 --format csv

  # Scrape without fetching individual product details (faster)
  python main.py https://www.aloyoga.com --no-details

  # Save in all formats
  python main.py https://www.aloyoga.com --format all

Supported sites:
  - Aloyoga (aloyoga.com)
  - Lululemon (lululemon.com)
        """
    )

    parser.add_argument(
        'url',
        help='URL of the retail website to scrape'
    )

    parser.add_argument(
        '-o', '--output',
        default='products',
        help='Output filename (without extension for CSV/Excel, or with .json for JSON)'
    )

    parser.add_argument(
        '-f', '--format',
        choices=['json', 'csv', 'excel', 'all'],
        default='json',
        help='Output format (default: json)'
    )

    parser.add_argument(
        '-d', '--delay',
        type=float,
        default=1.0,
        help='Delay between requests in seconds (default: 1.0)'
    )

    parser.add_argument(
        '--no-details',
        action='store_true',
        help='Skip fetching individual product details (faster but less info)'
    )

    parser.add_argument(
        '--max-display',
        type=int,
        default=20,
        help='Maximum products to display in summary (default: 20)'
    )

    parser.add_argument(
        '--list-sites',
        action='store_true',
        help='List all supported sites and exit'
    )

    args = parser.parse_args()

    # List supported sites
    if args.list_sites:
        console.print("\n[bold green]Supported Retail Sites:[/bold green]")
        for site in ScraperFactory.get_supported_sites():
            console.print(f"  - {site}")
        console.print()
        return 0

    # Validate URL
    if not ScraperFactory.is_supported(args.url):
        console.print(f"[bold red]Error:[/bold red] URL not supported: {args.url}")
        console.print("\nSupported sites:")
        for site in ScraperFactory.get_supported_sites():
            console.print(f"  - {site}")
        return 1

    # Create scraper
    console.print(f"\n[bold cyan]Retail Product Scraper[/bold cyan]")
    console.print(f"Target: {args.url}")
    console.print(f"Delay: {args.delay}s between requests")
    console.print(f"Details: {'No' if args.no_details else 'Yes'}")
    console.print()

    try:
        scraper = ScraperFactory.create_scraper(args.url, delay=args.delay)

        if not scraper:
            console.print("[bold red]Error:[/bold red] Could not create scraper for this URL")
            return 1

        # Run scraper
        with Progress(
            SpinnerColumn(),
            TextColumn("[progress.description]{task.description}"),
            console=console
        ) as progress:
            task = progress.add_task("Scraping products...", total=None)

            products = scraper.scrape(include_details=not args.no_details)

            progress.update(task, completed=True, description="Scraping complete!")

        if not products:
            console.print("[yellow]Warning:[/yellow] No products found")
            return 0

        # Display summary
        OutputFormatter.print_summary(products, max_display=args.max_display)

        # Save results
        console.print("\n[bold]Saving results...[/bold]")

        if args.format == 'all':
            OutputFormatter.save_all_formats(products, args.output)
        elif args.format == 'json':
            filename = args.output if args.output.endswith('.json') else f"{args.output}.json"
            OutputFormatter.to_json(products, filename)
        elif args.format == 'csv':
            filename = args.output if args.output.endswith('.csv') else f"{args.output}.csv"
            OutputFormatter.to_csv(products, filename)
        elif args.format == 'excel':
            filename = args.output if args.output.endswith('.xlsx') else f"{args.output}.xlsx"
            OutputFormatter.to_excel(products, filename)

        console.print("\n[bold green]Done![/bold green]")
        return 0

    except KeyboardInterrupt:
        console.print("\n[yellow]Interrupted by user[/yellow]")
        return 130
    except Exception as e:
        console.print(f"\n[bold red]Error:[/bold red] {str(e)}")
        import traceback
        console.print(traceback.format_exc())
        return 1


if __name__ == '__main__':
    sys.exit(main())
