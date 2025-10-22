#!/usr/bin/env python3
"""
Example script showing how to use the scraper programmatically.
"""

from scraper_factory import ScraperFactory
from output_formatter import OutputFormatter


def main():
    """Example usage of the retail scraper."""

    # Example 1: Scrape Aloyoga
    print("Example 1: Scraping Aloyoga")
    print("-" * 50)

    aloyoga_scraper = ScraperFactory.create_scraper('https://www.aloyoga.com', delay=1.0)

    if aloyoga_scraper:
        # Scrape without detailed product pages (faster)
        products = aloyoga_scraper.scrape(include_details=False)

        # Display summary
        OutputFormatter.print_summary(products, max_display=10)

        # Save to JSON
        OutputFormatter.to_json(products, 'aloyoga_example.json')

        print(f"\nScraped {len(products)} Aloyoga products")
    else:
        print("Failed to create Aloyoga scraper")

    print("\n" + "=" * 50 + "\n")

    # Example 2: Scrape Lululemon
    print("Example 2: Scraping Lululemon")
    print("-" * 50)

    lululemon_scraper = ScraperFactory.create_scraper('https://shop.lululemon.com', delay=1.5)

    if lululemon_scraper:
        # Scrape with detailed product pages
        products = lululemon_scraper.scrape(include_details=True)

        # Display summary
        OutputFormatter.print_summary(products, max_display=10)

        # Save in multiple formats
        OutputFormatter.save_all_formats(products, 'lululemon_example')

        print(f"\nScraped {len(products)} Lululemon products")
    else:
        print("Failed to create Lululemon scraper")

    print("\n" + "=" * 50 + "\n")

    # Example 3: Check supported sites
    print("Example 3: Supported Sites")
    print("-" * 50)

    supported = ScraperFactory.get_supported_sites()
    print("Currently supported retail sites:")
    for site in supported:
        print(f"  - {site}")


if __name__ == '__main__':
    main()
